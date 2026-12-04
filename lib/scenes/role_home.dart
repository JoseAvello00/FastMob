import 'package:flutter/material.dart';

import '../shared/app_services.dart';
import '../shared/session/user_session.dart';
import 'driver_home/driver_home_factory.dart';
import 'home/home_factory.dart';

/// The first screen of a logged-in account: passengers get the Home to ask
/// for rides, drivers get the driver area. The only place that decides it.
abstract final class RoleHome {
  static Widget make({
    required UserSession session,
    required AppServices services,
  }) => switch (session.role) {
    UserRole.passenger => HomeFactory.make(
      session: session,
      services: services,
    ),
    UserRole.driver => DriverHomeFactory.make(
      session: session,
      services: services,
    ),
  };

  /// Replaces the whole stack with the account's first screen.
  static void open(
    BuildContext context, {
    required UserSession session,
    required AppServices services,
  }) {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => make(session: session, services: services),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (_) => false,
    );
  }
}
