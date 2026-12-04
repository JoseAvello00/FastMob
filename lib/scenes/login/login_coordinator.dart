import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/session/user_session.dart';
import '../role_home.dart';

/// Navigation out of the login scene.
abstract interface class LoginCoordinator {
  void showHome(BuildContext context, UserSession session);

  void showForgotPassword(BuildContext context);
}

class DefaultLoginCoordinator implements LoginCoordinator {
  const DefaultLoginCoordinator(this._services);

  final AppServices _services;

  /// Opens the area of the account: Home (passenger) or driver area.
  @override
  void showHome(BuildContext context, UserSession session) =>
      RoleHome.open(context, session: session, services: _services);

  @override
  void showForgotPassword(BuildContext context) {
    // Password recovery is planned for a later sprint (POST /auth/forgot).
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
      const SnackBar(
        content: Text('Recuperação de senha chega na próxima versão.'),
      ),
    );
  }
}
