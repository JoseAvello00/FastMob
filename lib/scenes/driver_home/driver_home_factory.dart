import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import '../../shared/session/user_session.dart';
import 'driver_home_coordinator.dart';
import 'driver_home_view.dart';
import 'driver_home_view_model.dart';

/// Assembles the driver area, injecting the driver service and coordinator.
abstract final class DriverHomeFactory {
  static Widget make({
    required UserSession session,
    required AppServices services,
    Duration offerPollInterval = const Duration(seconds: 4),
  }) {
    final viewModel = DriverHomeViewModel(
      session: session,
      driverService: services.driverService,
      coordinator: DefaultDriverHomeCoordinator(services),
      offerPollInterval: offerPollInterval,
    );
    return DriverHomeView(viewModel: viewModel);
  }
}
