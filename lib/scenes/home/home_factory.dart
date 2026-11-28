import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import '../../shared/session/user_session.dart';
import 'home_coordinator.dart';
import 'home_view.dart';
import 'home_view_model.dart';

/// Assembles the Home, injecting search, estimator and coordinator.
/// [notice] is shown once on arrival (e.g. the CO₂ of a finished ride).
abstract final class HomeFactory {
  static Widget make({
    required UserSession session,
    required AppServices services,
    String? notice,
  }) {
    final viewModel = HomeViewModel(
      session: session,
      placeSearch: services.placeSearch,
      estimator: services.rideEstimator,
      coordinator: DefaultHomeCoordinator(services: services, session: session),
      notice: notice,
    );
    return HomeView(viewModel: viewModel);
  }
}
