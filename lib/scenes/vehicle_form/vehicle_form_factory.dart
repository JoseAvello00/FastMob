import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import '../../shared/driver/vehicle.dart';
import 'vehicle_form_coordinator.dart';
import 'vehicle_form_view.dart';
import 'vehicle_form_view_model.dart';

abstract final class VehicleFormFactory {
  /// [current] fills the form for editing; null registers a new vehicle.
  static Widget make({required AppServices services, Vehicle? current}) {
    final viewModel = VehicleFormViewModel(
      driverService: services.driverService,
      coordinator: const DefaultVehicleFormCoordinator(),
      current: current,
    );
    return VehicleFormView(viewModel: viewModel);
  }
}
