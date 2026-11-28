import 'package:flutter/widgets.dart';

import '../../shared/app_services.dart';
import '../login/login_factory.dart';
import '../sign_up/sign_up_factory.dart';
import 'auth_view.dart';

/// Assembles the entry screen: one tab per scene, each built by its own
/// factory (so each keeps its own ViewModel and Coordinator).
abstract final class AuthFactory {
  static Widget make(
    AppServices services, {
    AuthTab initialTab = AuthTab.login,
  }) {
    return AuthView(
      initialTab: initialTab,
      login: LoginFactory.make(services),
      signUp: SignUpFactory.make(services),
    );
  }
}
