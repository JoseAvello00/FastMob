import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/format.dart';
import '../../shared/rides/ride.dart';
import '../../shared/session/user_session.dart';
import '../home/home_factory.dart';

/// Navigation out of the rating.
abstract interface class RateRideCoordinator {
  /// Opens a fresh Home that shows the CO₂ the finished [ride] avoided.
  void backToHome(BuildContext context, Ride ride);
}

class DefaultRateRideCoordinator implements RateRideCoordinator {
  const DefaultRateRideCoordinator({
    required this._services,
    required this._session,
  });

  final AppServices _services;
  final UserSession _session;

  static String completedNotice(Ride ride) =>
      'Corrida concluída · ${formatCo2(ride.co2AvoidedGrams)} de CO₂ evitados';

  @override
  void backToHome(BuildContext context, Ride ride) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => HomeFactory.make(
          session: _session,
          services: _services,
          notice: completedNotice(ride),
        ),
      ),
      (_) => false,
    );
  }
}
