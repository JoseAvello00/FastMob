import 'package:fastmob/scenes/driver_home/driver_home_coordinator.dart';
import 'package:fastmob/scenes/driver_home/driver_home_view.dart';
import 'package:fastmob/scenes/driver_home/driver_home_view_model.dart';
import 'package:fastmob/shared/driver/charging_station.dart';
import 'package:fastmob/shared/driver/driver_profile.dart';
import 'package:fastmob/shared/driver/driver_service.dart';
import 'package:fastmob/shared/driver/ev_models.dart';
import 'package:fastmob/shared/driver/vehicle.dart';
import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/session/user_session.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

class _FakeCoordinator implements DriverHomeCoordinator {
  _FakeCoordinator(this.service);

  final DriverService service;
  int vehicleForms = 0;
  final List<String> stations = [];
  int logouts = 0;

  @override
  Future<void> showVehicleForm(BuildContext context, Vehicle? current) async {
    vehicleForms++;
    // Simulates the form saving a car.
    await service.saveVehicle(_car);
  }

  @override
  Future<void> showStation(
    BuildContext context,
    ChargingStation station,
  ) async {
    stations.add(station.id);
  }

  @override
  void logout(BuildContext context) => logouts++;
}

final _car = Vehicle(
  model: EvModels.byId('byd_dolphin_mini')!,
  plate: 'RKT2E31',
  color: 'Branco',
  year: 2024,
);

const _driver = UserSession(
  token: 't',
  name: 'Carlos Souza',
  role: UserRole.driver,
);

void main() {
  late DefaultDriverService service;
  late _FakeCoordinator coordinator;

  setUp(() {
    disableMapTiles();
    service = DefaultDriverService(
      delay: Duration.zero,
      offerEveryPolls: 1,
      initial: DriverProfile(location: Palmas.myLocation.location, points: 480),
    );
    coordinator = _FakeCoordinator(service);
  });

  DriverHomeViewModel viewModel() => DriverHomeViewModel(
    session: _driver,
    driverService: service,
    coordinator: coordinator,
    offerPollInterval: const Duration(seconds: 4),
  );

  group('DriverHomeViewModel', () {
    test('cannot go online without a car; can after registering', () async {
      final vm = viewModel();
      await vm.load();
      await vm.toggleOnline();
      expect(vm.isOnline, isFalse);
      expect(vm.errorMessage, contains('Cadastre'));

      await service.saveVehicle(_car);
      await vm.toggleOnline();
      expect(vm.isOnline, isTrue);
      vm.dispose();
    });

    test('poll, accept, and the level-up notice', () async {
      await service.saveVehicle(_car);
      final vm = viewModel();
      await vm.load();
      await vm.toggleOnline();
      await vm.poll();
      expect(vm.offer, isNotNull);

      await vm.accept();
      expect(vm.offer, isNull);
      expect(vm.profile!.ridesToday, 1);
      final notice = vm.takeNotice()!;
      expect(notice, contains('Corrida concluída'));
      expect(notice, contains('nível Prata')); // 480 + ride points ≥ 500
      expect(vm.takeNotice(), isNull);
      vm.dispose();
    });

    test('stations are sorted by distance', () async {
      final vm = viewModel();
      await vm.load();
      final meters = vm.stationsByDistance.map((s) => s.meters).toList();
      expect(meters, orderedEquals([...meters]..sort()));
      expect(vm.stationsByDistance, hasLength(ChargingStations.all.length));
      vm.dispose();
    });
  });

  group('DriverHomeView', () {
    testWidgets('shows the four tabs and switches between them', (
      tester,
    ) async {
      useScreenSize(tester);
      await tester.pumpWidget(app(DriverHomeView(viewModel: viewModel())));
      await tester.pump();

      expect(find.byKey(const Key('drive_panel')), findsOneWidget);
      expect(find.byKey(const Key('driver_register_vehicle')), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);

      await tester.tap(find.byKey(const Key('driver_tab_stations')));
      await tester.pump();
      expect(find.byType(ChargingStationTile), findsWidgets);

      await tester.tap(find.byKey(const Key('driver_tab_achievements')));
      await tester.pump();
      expect(find.byType(LevelProgressCard), findsOneWidget);
      expect(find.byKey(const Key('mission_rides_3')), findsOneWidget);
      expect(find.byKey(const Key('badge_first_ride')), findsOneWidget);

      await tester.tap(find.byKey(const Key('driver_tab_vehicle')));
      await tester.pump();
      expect(find.text('Nenhum carro cadastrado'), findsOneWidget);
    });

    testWidgets('register a car, go online, receive and accept a ride', (
      tester,
    ) async {
      useScreenSize(tester);
      await tester.pumpWidget(app(DriverHomeView(viewModel: viewModel())));
      await tester.pump();

      await tester.tap(find.byKey(const Key('driver_register_vehicle')));
      await tester.pump();
      expect(coordinator.vehicleForms, 1);
      expect(find.byKey(const Key('driver_register_vehicle')), findsNothing);

      await tester.tap(find.byKey(const Key('driver_toggle_online')));
      await tester.pump();
      expect(find.text('Online'), findsOneWidget);
      expect(find.byKey(const Key('driver_searching')), findsOneWidget);

      await tester.pump(const Duration(seconds: 4)); // offer poll
      await tester.pump();
      expect(find.byKey(const Key('driver_offer')), findsOneWidget);

      await tester.tap(find.byKey(const Key('driver_accept')));
      await tester.pump();
      await tester.pump(); // snackbar
      expect(find.byKey(const Key('driver_offer')), findsNothing);
      expect(find.byKey(const Key('driver_notice')), findsOneWidget);
      expect(find.text('1'), findsWidgets); // rides today

      // Going offline stops the polling timer.
      await tester.tap(find.byKey(const Key('driver_toggle_online')));
      await tester.pump();
      expect(find.text('Offline'), findsOneWidget);
    });

    testWidgets('tapping a station opens it; logout leaves', (tester) async {
      useScreenSize(tester);
      await tester.pumpWidget(app(DriverHomeView(viewModel: viewModel())));
      await tester.pump();

      await tester.tap(find.byKey(const Key('driver_tab_stations')));
      await tester.pump();
      await tester.tap(find.byType(ChargingStationTile).first);
      await tester.pump();
      expect(coordinator.stations, hasLength(1));

      await tester.tap(find.byKey(const Key('driver_tab_vehicle')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('driver_logout')));
      await tester.tap(find.byKey(const Key('driver_logout')));
      expect(coordinator.logouts, 1);
    });
  });
}
