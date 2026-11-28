import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/session/user_session.dart';
import '../home/home_factory.dart';

/// Navigation out of the sign-up scene.
abstract interface class SignUpCoordinator {
  void showHome(BuildContext context, UserSession session);

  void showTerms(BuildContext context);
}

class DefaultSignUpCoordinator implements SignUpCoordinator {
  const DefaultSignUpCoordinator(this._services);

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
  void showTerms(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Text(
          'Termos de uso (resumo do protótipo): a FastMob opera apenas com '
          'veículos 100% elétricos, compartilha seu nome e local de embarque '
          'com o motorista da corrida e não vende seus dados.',
        ),
      ),
    );
  }
}
