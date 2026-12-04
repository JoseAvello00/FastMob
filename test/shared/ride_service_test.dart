import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/rides/ride.dart';
import 'package:fastmob/shared/rides/ride_estimate.dart';
import 'package:fastmob/shared/rides/ride_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  group('DefaultRideService', () {
    test('a driver accepts after the configured polls', () async {
      final service = DefaultRideService(
        delay: Duration.zero,
        assignAfterPolls: 2,
      );
      final draft = await draftTo(Palmas.places.first);
      final created = await service.requestRide(draft, PaymentMethod.pix);
      final ride = (created as RideSuccess).ride;
      expect(ride.status, RideStatus.searching);

      final first = await service.fetchRide(ride.id) as RideSuccess;
      expect(first.ride.driver, isNull);

      final second = await service.fetchRide(ride.id) as RideSuccess;
      expect(second.ride.status, RideStatus.driverArriving);
      expect(second.ride.driver?.batteryPercent, inInclusiveRange(0, 100));
    });

    test('refuses a second ride while one is active', () async {
      final service = DefaultRideService(delay: Duration.zero);
      final draft = await draftTo(Palmas.places.first);
      await service.requestRide(draft, PaymentMethod.pix);
      final again = await service.requestRide(draft, PaymentMethod.card);
      expect(again, isA<RideFailure>());
    });

    test('cancelling frees the passenger to ride again', () async {
      final service = DefaultRideService(delay: Duration.zero);
      final draft = await draftTo(Palmas.places.first);
      final ride = (await service.requestRide(
        draft,
        PaymentMethod.pix,
      ) as RideSuccess).ride;

      final cancelled = await service.cancelRide(ride.id) as RideSuccess;
      expect(cancelled.ride.status, RideStatus.cancelled);
      expect(
        await service.requestRide(draft, PaymentMethod.pix),
        isA<RideSuccess>(),
      );
    });

    test('unknown ride ids fail politely', () async {
      final service = DefaultRideService(delay: Duration.zero);
      expect(await service.fetchRide('nope'), isA<RideFailure>());
    });
  });

  group('DefaultRideService trip', () {
    Future<(DefaultRideService, Ride, RideDraft)> started() async {
      final service = DefaultRideService(
        delay: Duration.zero,
        assignAfterPolls: 1,
        arriveAfterPolls: 2,
        tripPolls: 2,
      );
      final draft = await draftTo(Palmas.places.first);
      final ride = (await service.requestRide(
        draft,
        PaymentMethod.pix,
      ) as RideSuccess).ride;
      return (service, ride, draft);
    }

    Future<Ride> poll(DefaultRideService service, String id) async =>
        (await service.fetchRide(id) as RideSuccess).ride;

    test('goes from driver arriving to in progress to completed', () async {
      final (service, ride, draft) = await started();

      final arriving = await poll(service, ride.id);
      expect(arriving.status, RideStatus.driverArriving);
      expect(arriving.etaSeconds, ride.category.etaSeconds);

      final closer = await poll(service, ride.id);
      expect(closer.status, RideStatus.driverArriving);
      expect(closer.etaSeconds, lessThan(arriving.etaSeconds!));

      final boarded = await poll(service, ride.id);
      expect(boarded.status, RideStatus.inProgress);
      expect(boarded.driver, isNotNull);
      expect(boarded.etaSeconds, draft.estimate.durationSeconds);

      final halfway = await poll(service, ride.id);
      expect(halfway.status, RideStatus.inProgress);
      expect(halfway.etaSeconds, lessThan(boarded.etaSeconds!));

      final done = await poll(service, ride.id);
      expect(done.status, RideStatus.completed);
      expect(done.etaSeconds, 0);

      // A finished ride stays finished.
      expect((await poll(service, ride.id)).status, RideStatus.completed);
    });

    test('a trip in progress cannot be cancelled', () async {
      final (service, ride, _) = await started();
      for (var i = 0; i < 3; i++) {
        await poll(service, ride.id);
      }
      expect(await service.cancelRide(ride.id), isA<RideFailure>());
    });

    test('after completing, the passenger can ride again', () async {
      final (service, ride, draft) = await started();
      for (var i = 0; i < 5; i++) {
        await poll(service, ride.id);
      }
      expect(
        await service.requestRide(draft, PaymentMethod.pix),
        isA<RideSuccess>(),
      );
    });

    test('only a completed ride can be rated, and only once', () async {
      final (service, ride, _) = await started();
      final rating = RideRating(stars: 5, comment: '  Ótima viagem  ');

      expect(await service.rateRide('nope', rating), isA<RatingFailure>());
      final early = await service.rateRide(ride.id, rating);
      expect((early as RatingFailure).message, 'A corrida ainda não terminou.');

      for (var i = 0; i < 5; i++) {
        await poll(service, ride.id);
      }
      expect(await service.rateRide(ride.id, rating), isA<RatingSent>());
      expect(service.ratingOf(ride.id)?.comment, 'Ótima viagem');

      final again = await service.rateRide(ride.id, rating);
      expect((again as RatingFailure).message, 'Você já avaliou esta corrida.');
    });
  });

  group('RideRating', () {
    test('blank comments are dropped and long ones cut', () {
      expect(RideRating(stars: 3, comment: '   ').comment, isNull);
      expect(RideRating(stars: 3).toJson(), {'stars': 3});
      final long = RideRating(stars: 4, comment: 'a' * 300);
      expect(long.comment!.length, RideRating.maxCommentLength);
      expect(long.toJson()['comment'], long.comment);
    });
  });
}
