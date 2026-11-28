import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/rides/ride.dart';
import 'package:fastmob/shared/rides/ride_category.dart';
import 'package:fastmob/shared/rides/ride_service.dart';
import 'package:fastmob/scenes/searching_driver/searching_driver_coordinator.dart';
import 'package:fastmob/scenes/searching_driver/searching_driver_view.dart';
import 'package:fastmob/scenes/searching_driver/searching_driver_view_model.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

class _FakeSearchingCoordinator implements SearchingDriverCoordinator {
  int backToHomeCalls = 0;
  final List<Ride> ratingsShown = [];

  @override
  void backToHome(BuildContext context) => backToHomeCalls++;

  @override
  void showRating(BuildContext context, Ride ride) => ratingsShown.add(ride);
}

Ride _ride({RideStatus status = RideStatus.searching, Driver? driver}) => Ride(
  id: 'ride_1',
  status: status,
  category: RideCategory.eco,
  origin: Palmas.myLocation,
  destination: Palmas.places.first,
  priceCents: 1240,
  paymentMethod: PaymentMethod.pix,
  co2AvoidedGrams: 850,
  driver: driver,
  etaSeconds: driver == null ? null : 240,
);

final _driver = DefaultRideService.driverFor(RideCategory.eco);

void main() {
  setUp(disableMapTiles);

  group('SearchingDriver', () {
    late ScriptedRideService service;
    late _FakeSearchingCoordinator coordinator;

    setUp(() {
      service = ScriptedRideService();
      coordinator = _FakeSearchingCoordinator();
    });

    SearchingDriverViewModel viewModel() => SearchingDriverViewModel(
      ride: _ride(),
      rideService: service,
      coordinator: coordinator,
      pollInterval: const Duration(seconds: 2),
    );

    test('poll follows the ride until it is completed', () async {
      service.fetchAnswers.addAll([
        RideSuccess(_ride()),
        RideSuccess(_ride(status: RideStatus.driverArriving, driver: _driver)),
        RideSuccess(_ride(status: RideStatus.inProgress, driver: _driver)),
        RideSuccess(_ride(status: RideStatus.completed, driver: _driver)),
      ]);
      final vm = viewModel();

      await vm.poll();
      expect(vm.isSearching, isTrue);
      expect(vm.canCancel, isTrue);

      await vm.poll();
      expect(vm.hasDriver, isTrue);
      expect(vm.ride.driver?.name, _driver.name);
      expect(vm.canCancel, isTrue);

      await vm.poll();
      expect(vm.isInProgress, isTrue);
      expect(vm.canCancel, isFalse);

      await vm.poll();
      expect(vm.isCompleted, isTrue);

      // No more polling once the ride is over.
      await vm.poll();
      expect(service.fetchCalls, 4);
      vm.dispose();
    });

    test('a failed poll keeps the last ride and the error', () async {
      service.fetchAnswers.addAll([
        RideSuccess(_ride(status: RideStatus.inProgress, driver: _driver)),
        const RideFailure('Sem conexão.'),
      ]);
      final vm = viewModel();
      await vm.poll();
      await vm.poll();
      expect(vm.isInProgress, isTrue);
      expect(vm.errorMessage, 'Sem conexão.');
      vm.dispose();
    });

    testWidgets('in progress shows the trip without cancel, then rates', (
      tester,
    ) async {
      useScreenSize(tester);
      service.fetchAnswers.addAll([
        RideSuccess(_ride(status: RideStatus.inProgress, driver: _driver)),
        RideSuccess(_ride(status: RideStatus.completed, driver: _driver)),
      ]);

      await tester.pumpWidget(app(SearchingDriverView(viewModel: viewModel())));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(find.byKey(const Key('in_trip_panel')), findsOneWidget);
      expect(find.text('A caminho do destino'), findsOneWidget);
      expect(find.textContaining('Em viagem'), findsOneWidget);
      expect(find.byKey(const Key('searching_cancel')), findsNothing);
      expect(find.byType(ImpactCard), findsOneWidget);
      expect(coordinator.ratingsShown, isEmpty);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(coordinator.ratingsShown, hasLength(1));
      expect(coordinator.ratingsShown.single.status, RideStatus.completed);

      // More rebuilds never open the rating twice.
      await tester.pump(const Duration(seconds: 2));
      expect(coordinator.ratingsShown, hasLength(1));
    });

    testWidgets('a ride that ends while arriving still opens the rating', (
      tester,
    ) async {
      useScreenSize(tester);
      service.fetchAnswers.addAll([
        RideSuccess(_ride(status: RideStatus.driverArriving, driver: _driver)),
        RideSuccess(_ride(status: RideStatus.completed, driver: _driver)),
      ]);

      await tester.pumpWidget(app(SearchingDriverView(viewModel: viewModel())));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.byKey(const Key('searching_cancel')), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(coordinator.ratingsShown, hasLength(1));
    });

    testWidgets('back does not leave the trip', (tester) async {
      useScreenSize(tester);
      service.fetchAnswers.add(
        RideSuccess(_ride(status: RideStatus.inProgress, driver: _driver)),
      );
      await tester.pumpWidget(app(SearchingDriverView(viewModel: viewModel())));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byKey(const Key('in_trip_panel')), findsOneWidget);
    });

    testWidgets('pulses while searching, then shows the driver', (
      tester,
    ) async {
      useScreenSize(tester);
      service.fetchAnswers.add(
        RideSuccess(_ride(status: RideStatus.driverArriving, driver: _driver)),
      );

      await tester.pumpWidget(app(SearchingDriverView(viewModel: viewModel())));
      expect(find.byKey(const Key('searching_panel')), findsOneWidget);
      expect(find.text('Procurando motorista'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2)); // timer fires
      await tester.pump(); // answer arrives

      expect(find.byKey(const Key('driver_found_panel')), findsOneWidget);
      expect(find.byType(DriverCard), findsOneWidget);
      expect(find.byKey(const Key('driver_battery')), findsOneWidget);
      expect(find.text(_driver.plate), findsOneWidget);
    });

    testWidgets('cancelling returns to the Home', (tester) async {
      useScreenSize(tester);
      service.cancelAnswer = RideSuccess(_ride(status: RideStatus.cancelled));

      await tester.pumpWidget(app(SearchingDriverView(viewModel: viewModel())));
      await tester.tap(find.byKey(const Key('searching_cancel')));
      await tester.pump();

      expect(coordinator.backToHomeCalls, 1);
    });

    testWidgets('a failed cancel shows the message', (tester) async {
      useScreenSize(tester);
      service.cancelAnswer = const RideFailure('Não foi possível cancelar.');

      await tester.pumpWidget(app(SearchingDriverView(viewModel: viewModel())));
      await tester.tap(find.byKey(const Key('searching_cancel')));
      await tester.pump();

      expect(find.text('Não foi possível cancelar.'), findsOneWidget);
      expect(coordinator.backToHomeCalls, 0);
    });
  });
}
