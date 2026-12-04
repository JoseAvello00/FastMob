import 'package:flutter/widgets.dart';

/// Navigation out of the vehicle form.
abstract interface class VehicleFormCoordinator {
  /// Back to the driver area (which reloads the profile).
  void close(BuildContext context);
}

class DefaultVehicleFormCoordinator implements VehicleFormCoordinator {
  const DefaultVehicleFormCoordinator();

  @override
  void close(BuildContext context) => Navigator.of(context).maybePop();
}
