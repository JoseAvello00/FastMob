import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/session/user_session.dart';
import '../role_home.dart';

/// Navigation out of the sign-up scene.
abstract interface class SignUpCoordinator {
  void showHome(BuildContext context, UserSession session);

  void showTerms(BuildContext context);
}

class DefaultSignUpCoordinator implements SignUpCoordinator {
  const DefaultSignUpCoordinator(this._services);

  final AppServices _services;

  /// Opens the area of the account: Home (passenger) or driver area.
  @override
  void showHome(BuildContext context, UserSession session) =>
      RoleHome.open(context, session: session, services: _services);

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
