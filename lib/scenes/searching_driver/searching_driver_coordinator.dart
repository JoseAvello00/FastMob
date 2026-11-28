import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/rides/ride.dart';
import '../../shared/session/user_session.dart';
import '../home/home_factory.dart';
import '../rate_ride/rate_ride_factory.dart';

/// Navigation out of the ride tracking (search, driver arriving, trip).
abstract interface class SearchingDriverCoordinator {
  void backToHome(BuildContext context);

  void showRating(BuildContext context, Ride ride);
}

class DefaultSearchingDriverCoordinator implements SearchingDriverCoordinator {
  const DefaultSearchingDriverCoordinator({
    required this._services,
    required this._session,
  });

  final AppServices _services;
  final UserSession _session;

  @override
  void backToHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) =>
            HomeFactory.make(session: _session, services: _services),
      ),
      (_) => false,
    );
  }

  @override
  void showRating(BuildContext context, Ride ride) {
    // Clears the stack: the finished trip cannot be reopened and the rating
    // leaves only through "Enviar avaliação" or "Pular".
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => RateRideFactory.make(
          ride: ride,
          session: _session,
          services: _services,
        ),
      ),
      (_) => false,
    );
  }
}
