import 'package:flutter/widgets.dart';

/// Navigation out of a charging station.
abstract interface class ChargingStationCoordinator {
  /// Back to the driver area (which reloads the profile).
  void close(BuildContext context);
}

class DefaultChargingStationCoordinator implements ChargingStationCoordinator {
  const DefaultChargingStationCoordinator();

  @override
  void close(BuildContext context) => Navigator.of(context).maybePop();
}
