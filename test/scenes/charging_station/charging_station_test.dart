import 'package:fastmob/scenes/charging_station/charging_station_coordinator.dart';
import 'package:fastmob/scenes/charging_station/charging_station_view.dart';
import 'package:fastmob/scenes/charging_station/charging_station_view_model.dart';
import 'package:fastmob/shared/driver/charging_station.dart';
import 'package:fastmob/shared/driver/driver_profile.dart';
import 'package:fastmob/shared/driver/driver_service.dart';
import 'package:fastmob/shared/driver/ev_models.dart';
import 'package:fastmob/shared/driver/vehicle.dart';
import 'package:fastmob/shared/places/place.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

class _FakeCoordinator implements ChargingStationCoordinator {
  int closes = 0;

  @override
  void close(BuildContext context) => closes++;
}

final _car = Vehicle(
  model: EvModels.byId('byd_dolphin_mini')!,
  plate: 'RKT2E31',
  color: 'Branco',
  year: 2024,
);

void main() {
  late DefaultDriverService service;
  late _FakeCoordinator coordinator;
  final station = ChargingStations.byId('girassois')!; // partner +10%

  setUp(() {
    disableMapTiles();
    service = DefaultDriverService(
      delay: Duration.zero,
      initial: DriverProfile(
        location: Palmas.myLocation.location,
        vehicle: _car,
        batteryPercent: 40,
        points: 600, // Prata: 10%
      ),
    );
    coordinator = _FakeCoordinator();
  });

  ChargingStationViewModel viewModel() => ChargingStationViewModel(
    station: station,
    driverService: service,
    coordinator: coordinator,
  );

  test('discount is level + partner and the price follows', () async {
    final vm = viewModel();
    await vm.load();
    expect(vm.discountPercent, 20);
    expect(vm.discountedPricePerKwhCents, 175); // 219 × 0.8
    expect(vm.kwh, ChargingStationViewModel.suggestedKwh);
    expect(vm.canRecharge, isFalse); // no check-in yet
    vm.dispose();
  });

  testWidgets('check in, recharge and see the receipt', (tester) async {
    useScreenSize(tester);
    await tester.pumpWidget(app(ChargingStationView(viewModel: viewModel())));
    await tester.pump();

    expect(find.text('Eletroposto Girassóis'), findsOneWidget);
    expect(find.byKey(const Key('station_discount_total')), findsOneWidget);
    expect(find.text('-20%'), findsOneWidget);
    expect(find.byKey(const Key('station_recharge')), findsNothing);

    await tester.tap(find.byKey(const Key('station_checkin')));
    await tester.pump();
    expect(find.byKey(const Key('station_here')), findsOneWidget);
    expect(find.text('20 kWh'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('station_recharge')));
    await tester.tap(find.byKey(const Key('station_recharge')));
    await tester.pump();

    expect(find.byKey(const Key('station_receipt')), findsOneWidget);
    expect(find.text('Recarga concluída'), findsOneWidget);
    expect(find.textContaining('economizou'), findsOneWidget);
    final profile = (await service.fetchProfile() as DriverSuccess).profile;
    expect(profile.recharges, 1);
    expect(profile.batteryPercent, greaterThan(40));

    await tester.ensureVisible(find.byKey(const Key('station_done')));
    await tester.tap(find.byKey(const Key('station_done')));
    expect(coordinator.closes, 1);
  });

  testWidgets('a full battery cannot recharge', (tester) async {
    useScreenSize(tester);
    service = DefaultDriverService(
      delay: Duration.zero,
      initial: DriverProfile(
        location: station.location,
        vehicle: _car,
        batteryPercent: 100,
        checkedInStationId: station.id,
      ),
    );
    await tester.pumpWidget(app(ChargingStationView(viewModel: viewModel())));
    await tester.pump();
    expect(find.byKey(const Key('station_full')), findsOneWidget);
    expect(find.byKey(const Key('station_recharge')), findsNothing);
  });
}
