import 'dart:async';

import 'package:fastmob/scenes/rate_ride/rate_ride_coordinator.dart';
import 'package:fastmob/scenes/rate_ride/rate_ride_factory.dart';
import 'package:fastmob/scenes/rate_ride/rate_ride_view.dart';
import 'package:fastmob/scenes/rate_ride/rate_ride_view_model.dart';
import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/rides/ride.dart';
import 'package:fastmob/shared/rides/ride_category.dart';
import 'package:fastmob/shared/rides/ride_service.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

class _FakeRateCoordinator implements RateRideCoordinator {
  final List<Ride> wentHome = [];

  @override
  void backToHome(BuildContext context, Ride ride) => wentHome.add(ride);
}

final _ride = Ride(
  id: 'ride_1',
  status: RideStatus.completed,
  category: RideCategory.eco,
  origin: Palmas.myLocation,
  destination: Palmas.places.first,
  priceCents: 1240,
  paymentMethod: PaymentMethod.card,
  co2AvoidedGrams: 1200,
  driver: DefaultRideService.driverFor(RideCategory.eco),
  etaSeconds: 0,
);

void main() {
  late ScriptedRideService service;
  late _FakeRateCoordinator coordinator;

  setUp(() {
    service = ScriptedRideService();
    coordinator = _FakeRateCoordinator();
  });

  RateRideViewModel viewModel() => RateRideViewModel(
    ride: _ride,
    rideService: service,
    coordinator: coordinator,
  );

  AppButton submitButton(WidgetTester tester) =>
      tester.widget<AppButton>(find.byKey(const Key('rate_submit')));

  group('RateRideViewModel', () {
    test('cannot submit before choosing stars', () async {
      final vm = viewModel();
      expect(vm.canSubmit, isFalse);
      expect(await vm.submit(), isFalse);
      expect(service.ratings, isEmpty);

      vm.setStars(9);
      expect(vm.stars, 5);
      expect(vm.canSubmit, isTrue);
      vm.dispose();
    });

    test('sends stars and the trimmed comment', () async {
      service.rateAnswer = const RatingSent();
      final vm = viewModel()
        ..setStars(4)
        ..setComment('  Silencioso  ');

      expect(await vm.submit(), isTrue);
      expect(service.ratings.single.stars, 4);
      expect(service.ratings.single.comment, 'Silencioso');
      expect(vm.canSubmit, isFalse); // never twice
      vm.dispose();
    });

    test('a failure keeps the rating and shows the message', () async {
      service.rateAnswer = const RatingFailure('Sem conexão. Tente de novo.');
      final vm = viewModel()
        ..setStars(2)
        ..setComment('Atrasou');

      expect(await vm.submit(), isFalse);
      expect(vm.errorMessage, 'Sem conexão. Tente de novo.');
      expect(vm.stars, 2);
      expect(vm.comment, 'Atrasou');
      expect(vm.canSubmit, isTrue);
      vm.dispose();
    });

    test('the notice names the CO₂ of the ride', () {
      expect(
        DefaultRateRideCoordinator.completedNotice(_ride),
        'Corrida concluída · 1,2 kg de CO₂ evitados',
      );
    });
  });

  group('RateRideView', () {
    testWidgets('shows the summary and enables send after a star', (
      tester,
    ) async {
      useScreenSize(tester);
      await tester.pumpWidget(app(RateRideView(viewModel: viewModel())));

      expect(find.textContaining(_ride.driver!.name), findsOneWidget);
      expect(find.text('Pago com Cartão'), findsOneWidget);
      expect(find.text('R\$ 12,40'), findsOneWidget);
      expect(find.text('1,2 kg de CO₂ evitados'), findsOneWidget);
      expect(submitButton(tester).onPressed, isNull);

      await tester.tap(find.byKey(const Key('star_4')));
      await tester.pump();
      expect(submitButton(tester).onPressed, isNotNull);
    });

    testWidgets('sending goes back to the Home once', (tester) async {
      useScreenSize(tester);
      service
        ..rateAnswer = const RatingSent()
        ..rateGate = Completer<void>();
      await tester.pumpWidget(app(RateRideView(viewModel: viewModel())));

      await tester.tap(find.byKey(const Key('star_5')));
      await tester.enterText(find.byKey(const Key('rate_comment')), 'Ótimo');
      await tester.pump();
      expect(find.text('5/280'), findsOneWidget);

      await tester.tap(find.byKey(const Key('rate_submit')));
      await tester.pump();
      // While sending, a second tap does nothing.
      await tester.tap(find.byKey(const Key('rate_submit')));
      await tester.pump();

      service.rateGate!.complete();
      await tester.pump();

      expect(service.ratings, hasLength(1));
      expect(service.ratings.single.comment, 'Ótimo');
      expect(coordinator.wentHome, [_ride]);
    });

    testWidgets('a failed send shows the error and stays', (tester) async {
      useScreenSize(tester);
      service.rateAnswer = const RatingFailure('A corrida ainda não terminou.');
      await tester.pumpWidget(app(RateRideView(viewModel: viewModel())));

      await tester.tap(find.byKey(const Key('star_3')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rate_submit')));
      await tester.pump();

      expect(find.byKey(const Key('rate_error')), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsWidgets);
      expect(coordinator.wentHome, isEmpty);
    });

    testWidgets('skipping goes back to the Home without rating', (
      tester,
    ) async {
      useScreenSize(tester);
      await tester.pumpWidget(app(RateRideView(viewModel: viewModel())));

      await tester.tap(find.byKey(const Key('rate_skip')));
      await tester.pump();

      expect(service.ratings, isEmpty);
      expect(coordinator.wentHome, [_ride]);
    });

    testWidgets('the factory wires the real coordinator to the Home', (
      tester,
    ) async {
      useScreenSize(tester);
      disableMapTiles();
      await tester.pumpWidget(
        app(
          RateRideFactory.make(
            ride: _ride,
            session: testSession,
            services: testServices(),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('rate_skip')));
      await tester.pump(); // route push
      await tester.pump(const Duration(milliseconds: 500)); // transition
      await tester.pump(); // post-frame notice

      expect(find.byType(RateRideView), findsNothing);
      expect(
        find.text('Corrida concluída · 1,2 kg de CO₂ evitados'),
        findsOneWidget,
      );
    });
  });
}
