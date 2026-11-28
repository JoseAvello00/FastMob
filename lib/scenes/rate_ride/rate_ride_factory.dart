import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import '../../shared/rides/ride.dart';
import '../../shared/session/user_session.dart';
import 'rate_ride_coordinator.dart';
import 'rate_ride_view.dart';
import 'rate_ride_view_model.dart';

abstract final class RateRideFactory {
  static Widget make({
    required Ride ride,
    required UserSession session,
    required AppServices services,
  }) {
    final viewModel = RateRideViewModel(
      ride: ride,
      rideService: services.rideService,
      coordinator: DefaultRateRideCoordinator(
        services: services,
        session: session,
      ),
    );
    return RateRideView(viewModel: viewModel);
  }
}
