import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/session/user_session.dart';
import '../home/home_factory.dart';

/// Navigation out of the login scene.
abstract interface class LoginCoordinator {
  void showHome(BuildContext context, UserSession session);

  void showForgotPassword(BuildContext context);
}

class DefaultLoginCoordinator implements LoginCoordinator {
  const DefaultLoginCoordinator(this._services);

  final AppServices _services;

  @override
  void showHome(BuildContext context, UserSession session) {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) =>
            HomeFactory.make(session: session, services: _services),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (_) => false,
    );
  }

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
