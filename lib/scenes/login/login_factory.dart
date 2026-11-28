import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import 'login_coordinator.dart';
import 'login_view.dart';
import 'login_view_model.dart';

/// Assembles the login scene, injecting its dependencies (ServerLogin and
/// Coordinator) into the ViewModel.
abstract final class LoginFactory {
  static Widget make(AppServices services) {
    final viewModel = LoginViewModel(
      serverLogin: services.serverLogin,
      coordinator: DefaultLoginCoordinator(services),
    );
    return LoginView(viewModel: viewModel);
  }
}
