import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import 'sign_up_coordinator.dart';
import 'sign_up_view.dart';
import 'sign_up_view_model.dart';

/// Assembles the sign-up scene, injecting ServerSignUp and Coordinator.
abstract final class SignUpFactory {
  static Widget make(AppServices services) {
    final viewModel = SignUpViewModel(
      serverSignUp: services.serverSignUp,
      coordinator: DefaultSignUpCoordinator(services),
    );
    return SignUpView(viewModel: viewModel);
  }
}
