import 'driver_profile.dart';

/// Outcome of a profile operation. A [DriverService] never throws.
sealed class DriverResult {
  const DriverResult();
}

final class DriverSuccess extends DriverResult {
  const DriverSuccess(this.profile);

  final DriverProfile profile;
}

final class DriverFailure extends DriverResult {
  const DriverFailure(this.message);

  final String message;
}

/// Outcome of asking for the next ride offer.
sealed class OfferResult {
  const OfferResult();
}

final class OfferReceived extends OfferResult {
  const OfferReceived(this.offer);

  final RideOffer offer;
}

final class NoOfferYet extends OfferResult {
  const NoOfferYet();
}

final class OfferFailure extends OfferResult {
  const OfferFailure(this.message);

  final String message;
}

/// Outcome of accepting an offer.
sealed class TripResult {
  const TripResult();
}

final class TripCompleted extends TripResult {
  const TripCompleted({required this.profile, required this.summary});

  final DriverProfile profile;
  final TripSummary summary;
}

final class TripFailure extends TripResult {
  const TripFailure(this.message);

  final String message;
}

/// Outcome of a recharge.
sealed class RechargeResult {
  const RechargeResult();
}

final class RechargeDone extends RechargeResult {
  const RechargeDone({required this.profile, required this.receipt});

  final DriverProfile profile;
  final RechargeReceipt receipt;
}

final class RechargeFailure extends RechargeResult {
  const RechargeFailure(this.message);

  final String message;
}
