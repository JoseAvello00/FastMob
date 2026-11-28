import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import '../../shared/rides/ride_estimate.dart';
import '../../shared/session/user_session.dart';
import 'confirm_ride_coordinator.dart';
import 'confirm_ride_view.dart';
import 'confirm_ride_view_model.dart';

abstract final class ConfirmRideFactory {
  static Widget make({
    required RideDraft draft,
    required UserSession session,
    required AppServices services,
  }) {
    final viewModel = ConfirmRideViewModel(
      draft: draft,
      rideService: services.rideService,
      coordinator: DefaultConfirmRideCoordinator(
        services: services,
        session: session,
      ),
    );
    return ConfirmRideView(viewModel: viewModel);
  }
}
