import 'ride.dart';

/// Outcome of a ride operation. A [RideService] never throws.
sealed class RideResult {
  const RideResult();
}

final class RideSuccess extends RideResult {
  const RideSuccess(this.ride);

  final Ride ride;
}

final class RideFailure extends RideResult {
  const RideFailure(this.message);

  final String message;
}
