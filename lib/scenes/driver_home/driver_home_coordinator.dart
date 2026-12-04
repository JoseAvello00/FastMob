import 'package:flutter/material.dart';

import '../../shared/app_services.dart';
import '../../shared/driver/charging_station.dart';
import '../../shared/driver/vehicle.dart';
import '../auth/auth_factory.dart';
import '../charging_station/charging_station_factory.dart';
import '../vehicle_form/vehicle_form_factory.dart';

/// Navigation out of the driver area. The futures complete when the pushed
/// screen closes, so the area can reload the profile.
abstract interface class DriverHomeCoordinator {
  Future<void> showVehicleForm(BuildContext context, Vehicle? current);

  Future<void> showStation(BuildContext context, ChargingStation station);

  void logout(BuildContext context);
}

class DefaultDriverHomeCoordinator implements DriverHomeCoordinator {
  const DefaultDriverHomeCoordinator(this._services);

  final AppServices _services;

  @override
  Future<void> showVehicleForm(BuildContext context, Vehicle? current) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              VehicleFormFactory.make(services: _services, current: current),
        ),
      );

  @override
  Future<void> showStation(BuildContext context, ChargingStation station) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChargingStationFactory.make(
            station: station,
            services: _services,
          ),
        ),
      );

  @override
  void logout(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => AuthFactory.make(_services)),
      (_) => false,
    );
  }
}
