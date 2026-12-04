import 'package:fastmob/shared/driver/charging_station.dart';
import 'package:fastmob/shared/driver/driver_profile.dart';
import 'package:fastmob/shared/driver/driver_service.dart';
import 'package:fastmob/shared/driver/ev_models.dart';
import 'package:fastmob/shared/driver/vehicle.dart';
import 'package:fastmob/shared/places/place.dart';
import 'package:flutter_test/flutter_test.dart';

final car = Vehicle(
  model: EvModels.byId('byd_dolphin_mini')!,
  plate: 'RKT2E31',
  color: 'Branco',
  year: 2024,
);

DefaultDriverService service({
  int battery = 64,
  bool withCar = true,
  int points = 0,
}) => DefaultDriverService(
  delay: Duration.zero,
  offerEveryPolls: 1,
  initial: DriverProfile(
    location: Palmas.myLocation.location,
    vehicle: withCar ? car : null,
    batteryPercent: battery,
    points: points,
  ),
);

Future<DriverProfile> profileOf(DriverService s) async =>
    (await s.fetchProfile() as DriverSuccess).profile;

Future<RideOffer> offerFrom(DriverService s) async =>
    (await s.nextOffer() as OfferReceived).offer;

void main() {
  group('going online', () {
    test('needs a vehicle', () async {
      final s = service(withCar: false);
      final result = await s.setOnline(true);
      expect(result, isA<DriverFailure>());
      expect((result as DriverFailure).message, contains('Cadastre'));

      await s.saveVehicle(car);
      expect(await s.setOnline(true), isA<DriverSuccess>());
      expect((await profileOf(s)).isOnline, isTrue);
    });

    test('needs at least 15% of battery', () async {
      final s = service(battery: 10);
      final result = await s.setOnline(true);
      expect((result as DriverFailure).message, contains('Bateria baixa'));
    });

    test('offline drivers get no offers', () async {
      final s = service();
      expect(await s.nextOffer(), isA<NoOfferYet>());
    });
  });

  group('rides', () {
    test('an offer arrives after the configured polls', () async {
      final s = DefaultDriverService(
        delay: Duration.zero,
        offerEveryPolls: 2,
        initial: DriverProfile(location: Palmas.center, vehicle: car),
      );
      await s.setOnline(true);
      expect(await s.nextOffer(), isA<NoOfferYet>());
      final offer = await offerFrom(s);
      expect(offer.driverEarningsCents, greaterThan(0));
      expect(offer.batteryCostPercent, inInclusiveRange(2, 6));
      // The same offer stays until answered.
      expect((await offerFrom(s)).id, offer.id);
    });

    test('accepting pays earnings, points and CO₂ and uses battery', () async {
      final s = service(battery: 64);
      await s.setOnline(true);
      final offer = await offerFrom(s);

      final result = await s.acceptOffer(offer.id) as TripCompleted;
      final p = result.profile;
      expect(p.ridesToday, 1);
      expect(p.totalRides, 1);
      expect(p.earningsTodayCents, offer.driverEarningsCents);
      expect(p.co2AvoidedGrams, offer.co2AvoidedGrams);
      expect(p.points, result.summary.points + result.summary.bonusPoints);
      expect(p.batteryPercent, 64 - offer.batteryCostPercent);
      expect(p.location, offer.destination.location);

      expect(await s.acceptOffer(offer.id), isA<TripFailure>());
    });

    test('the 3-rides mission bonus is paid once', () async {
      final s = service(battery: 100);
      await s.setOnline(true);
      var bonuses = 0;
      for (var i = 0; i < 4; i++) {
        final offer = await offerFrom(s);
        final trip = await s.acceptOffer(offer.id) as TripCompleted;
        bonuses += trip.summary.bonusPoints;
      }
      final p = await profileOf(s);
      expect(p.claimedMissions, contains('rides_3'));
      expect(bonuses, greaterThanOrEqualTo(100));
      expect(bonuses, lessThan(100 + 120 + 1)); // rides_3 (+ maybe co2_2kg)
    });

    test(
      'a ride that drops the battery below 15% sends the driver offline',
      () async {
        final s = service(battery: 16);
        await s.setOnline(true);
        final offer = await offerFrom(s); // uses at least 2%
        final trip = await s.acceptOffer(offer.id) as TripCompleted;
        expect(trip.summary.wentOffline, isTrue);
        expect(trip.profile.isOnline, isFalse);
        // Must recharge before going online again.
        expect(await s.setOnline(true), isA<DriverFailure>());
      },
    );

    test('declining drops the offer', () async {
      final s = service();
      await s.setOnline(true);
      final offer = await offerFrom(s);
      await s.declineOffer(offer.id);
      expect(await s.acceptOffer(offer.id), isA<TripFailure>());
    });
  });

  group('recharge', () {
    const stationId = 'cesamar'; // partner +10%, R$ 1,89/kWh

    test('needs a check-in at the station', () async {
      final s = service(battery: 40);
      final result = await s.recharge(stationId: stationId, kwh: 10);
      expect((result as RechargeFailure).message, contains('check-in'));
    });

    test('charges with the discount, raises battery and pays points', () async {
      final s = service(battery: 40);
      final checked = await s.checkIn(stationId) as DriverSuccess;
      expect(checked.profile.checkedInStationId, stationId);
      expect(
        checked.profile.location,
        ChargingStations.byId(stationId)!.location,
      );

      final done =
          await s.recharge(stationId: stationId, kwh: 10) as RechargeDone;
      final quote = done.receipt.quote;
      expect(quote.discountPercent, 15); // bronze 5% + partner 10%
      expect(quote.fullCents, 1890);
      expect(quote.finalCents, 1607);
      expect(done.receipt.batteryBefore, 40);
      expect(done.receipt.batteryAfter, 66); // 10 of 38 kWh ≈ 26%
      expect(done.receipt.bonusPoints, 80); // "recharge once" mission
      expect(done.profile.recharges, 1);
    });

    test('never charges beyond the free room', () async {
      final s = service(battery: 90);
      await s.checkIn(stationId);
      final done =
          await s.recharge(stationId: stationId, kwh: 50) as RechargeDone;
      expect(done.receipt.quote.kwh, 4); // 10% of 38 kWh, rounded up
      expect(done.profile.batteryPercent, 100);
      final full = await s.recharge(stationId: stationId, kwh: 5);
      expect((full as RechargeFailure).message, contains('cheia'));
    });

    test('unknown station fails politely', () async {
      final s = service();
      expect(await s.checkIn('nope'), isA<DriverFailure>());
    });
  });
}
