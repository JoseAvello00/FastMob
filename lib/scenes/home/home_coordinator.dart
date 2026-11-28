import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/rides/ride_estimate.dart';
import '../../shared/session/user_session.dart';
import '../auth/auth_factory.dart';
import '../confirm_ride/confirm_ride_factory.dart';

/// Navigation out of the Home.
abstract interface class HomeCoordinator {
  void showConfirmRide(BuildContext context, RideDraft draft);

  void logout(BuildContext context);
}

class DefaultHomeCoordinator implements HomeCoordinator {
  const DefaultHomeCoordinator({
    required this._services,
    required this._session,
  });

  final AppServices _services;
  final UserSession _session;

  @override
  void showConfirmRide(BuildContext context, RideDraft draft) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConfirmRideFactory.make(
          draft: draft,
          session: _session,
          services: _services,
        ),
      ),
    );
  }

  @override
  void logout(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => AuthFactory.make(_services)),
      (_) => false,
    );
  }
}
