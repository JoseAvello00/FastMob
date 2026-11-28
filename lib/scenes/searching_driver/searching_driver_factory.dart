import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import '../../shared/rides/ride.dart';
import '../../shared/session/user_session.dart';
import 'searching_driver_coordinator.dart';
import 'searching_driver_view.dart';
import 'searching_driver_view_model.dart';

abstract final class SearchingDriverFactory {
  static Widget make({
    required Ride ride,
    required UserSession session,
    required AppServices services,
    Duration pollInterval = const Duration(seconds: 2),
  }) {
    final viewModel = SearchingDriverViewModel(
      ride: ride,
      rideService: services.rideService,
      coordinator: DefaultSearchingDriverCoordinator(
        services: services,
        session: session,
      ),
      pollInterval: pollInterval,
    );
    return SearchingDriverView(viewModel: viewModel);
  }
}
