import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/rides/ride.dart';
import '../../shared/session/user_session.dart';
import '../searching_driver/searching_driver_factory.dart';

/// Navigation out of the confirmation screen.
abstract interface class ConfirmRideCoordinator {
  void showSearchingDriver(BuildContext context, Ride ride);
}

class DefaultConfirmRideCoordinator implements ConfirmRideCoordinator {
  const DefaultConfirmRideCoordinator({
    required this._services,
    required this._session,
  });

  final AppServices _services;
  final UserSession _session;

  @override
  void showSearchingDriver(BuildContext context, Ride ride) {
    // Replaces the confirmation: "back" from the search must not reopen it.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SearchingDriverFactory.make(
          ride: ride,
          session: _session,
          services: _services,
        ),
      ),
    );
  }
}
