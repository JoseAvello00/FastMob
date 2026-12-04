import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import '../../shared/driver/charging_station.dart';
import 'charging_station_coordinator.dart';
import 'charging_station_view.dart';
import 'charging_station_view_model.dart';

abstract final class ChargingStationFactory {
  static Widget make({
    required ChargingStation station,
    required AppServices services,
  }) {
    final viewModel = ChargingStationViewModel(
      station: station,
      driverService: services.driverService,
      coordinator: const DefaultChargingStationCoordinator(),
    );
    return ChargingStationView(viewModel: viewModel);
  }
}
