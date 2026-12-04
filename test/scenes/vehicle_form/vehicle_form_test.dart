import 'package:fastmob/scenes/vehicle_form/vehicle_form_coordinator.dart';
import 'package:fastmob/scenes/vehicle_form/vehicle_form_view.dart';
import 'package:fastmob/scenes/vehicle_form/vehicle_form_view_model.dart';
import 'package:fastmob/shared/driver/driver_profile.dart';
import 'package:fastmob/shared/driver/driver_service.dart';
import 'package:fastmob/shared/driver/ev_models.dart';
import 'package:fastmob/shared/driver/vehicle.dart';
import 'package:fastmob/shared/places/place.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

class _FakeCoordinator implements VehicleFormCoordinator {
  int closes = 0;

  @override
  void close(BuildContext context) => closes++;
}

void main() {
  late DefaultDriverService service;
  late _FakeCoordinator coordinator;

  setUp(() {
    service = DefaultDriverService(
      delay: Duration.zero,
      initial: DriverProfile(location: Palmas.center),
    );
    coordinator = _FakeCoordinator();
  });

  VehicleFormViewModel viewModel({Vehicle? current}) => VehicleFormViewModel(
    driverService: service,
    coordinator: coordinator,
    current: current,
    currentYear: 2026,
  );

  group('VehicleFormViewModel', () {
    test('shows errors only after the first save', () async {
      final vm = viewModel();
      expect(vm.errorFor(VehicleField.plate), isNull);
      expect(await vm.submit(), isFalse);
      expect(vm.errorFor(VehicleField.model), isNotNull);
      expect(vm.errorFor(VehicleField.plate), isNotNull);
      vm.dispose();
    });

    test('saves a normalized vehicle', () async {
      final vm = viewModel()
        ..onModelChanged(EvModels.byId('byd_seal'))
        ..onPlateChanged('qxe-7b09')
        ..onColorChanged(' Azul ')
        ..onYearChanged('2025');
      expect(await vm.submit(), isTrue);
      final saved =
          (await service.fetchProfile() as DriverSuccess).profile.vehicle!;
      expect(saved.plate, 'QXE7B09');
      expect(saved.color, 'Azul');
      expect(saved.year, 2025);
      expect(saved.model.name, 'BYD Seal');
      vm.dispose();
    });

    test('editing starts with the current vehicle', () {
      final vm = viewModel(
        current: Vehicle(
          model: EvModels.all.first,
          plate: 'RKT2E31',
          color: 'Branco',
          year: 2024,
        ),
      );
      expect(vm.isEditing, isTrue);
      expect(vm.plate, 'RKT-2E31');
      expect(vm.year, '2024');
      vm.dispose();
    });
  });

  group('VehicleFormView', () {
    testWidgets(
      'invalid plate shows the message; valid data saves and closes',
      (tester) async {
        useScreenSize(tester);
        await tester.pumpWidget(app(VehicleFormView(viewModel: viewModel())));

        await tester.tap(find.byKey(const Key('vehicle_model')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('BYD Dolphin Mini').last);
        await tester.pumpAndSettle();
        expect(find.text('Bateria 38 kWh'), findsOneWidget);

        await tester.enterText(find.byKey(const Key('vehicle_plate')), 'xx');
        await tester.enterText(
          find.byKey(const Key('vehicle_color')),
          'Branco',
        );
        await tester.enterText(find.byKey(const Key('vehicle_year')), '2024');
        await tester.tap(find.byKey(const Key('vehicle_save')));
        await tester.pump();
        expect(find.textContaining('Placa inválida'), findsOneWidget);
        expect(coordinator.closes, 0);

        await tester.enterText(
          find.byKey(const Key('vehicle_plate')),
          'rkt2e31',
        );
        await tester.pump();
        expect(find.text('RKT2E31'), findsOneWidget); // typed in uppercase
        await tester.tap(find.byKey(const Key('vehicle_save')));
        await tester.pump();
        expect(coordinator.closes, 1);
      },
    );
  });
}
