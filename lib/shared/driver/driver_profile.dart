import 'package:latlong2/latlong.dart';

import '../places/place.dart';
import 'charging_station.dart';
import 'vehicle.dart';

/// Everything the driver area shows about the logged-in driver.
class DriverProfile {
  const DriverProfile({
    required this.location,
    this.vehicle,
    this.batteryPercent = 64,
    this.isOnline = false,
    this.points = 0,
    this.ridesToday = 0,
    this.totalRides = 0,
    this.earningsTodayCents = 0,
    this.co2AvoidedGrams = 0,
    this.recharges = 0,
    this.claimedMissions = const {},
    this.checkedInStationId,
  });

  final Vehicle? vehicle;

  /// 0 to 100.
  final int batteryPercent;
  final bool isOnline;

  /// Green points of the gamification.
  final int points;
  final int ridesToday;
  final int totalRides;
  final int earningsTodayCents;
  final int co2AvoidedGrams;
  final int recharges;

  /// Ids of missions whose bonus was already paid.
  final Set<String> claimedMissions;

  /// Station where the driver checked in (is parked), if any.
  final String? checkedInStationId;

  /// Current position of the driver (simulated, no GPS yet).
  final LatLng location;

  bool get hasVehicle => vehicle != null;

  /// Below this the driver must recharge before taking rides.
  static const minBatteryToDrive = 15;

  bool get batteryLow => batteryPercent < minBatteryToDrive;

  DriverProfile copyWith({
    Vehicle? vehicle,
    int? batteryPercent,
    bool? isOnline,
    int? points,
    int? ridesToday,
    int? totalRides,
    int? earningsTodayCents,
    int? co2AvoidedGrams,
    int? recharges,
    Set<String>? claimedMissions,
    String? checkedInStationId,
    bool clearCheckIn = false,
    LatLng? location,
  }) {
    return DriverProfile(
      vehicle: vehicle ?? this.vehicle,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      isOnline: isOnline ?? this.isOnline,
      points: points ?? this.points,
      ridesToday: ridesToday ?? this.ridesToday,
      totalRides: totalRides ?? this.totalRides,
      earningsTodayCents: earningsTodayCents ?? this.earningsTodayCents,
      co2AvoidedGrams: co2AvoidedGrams ?? this.co2AvoidedGrams,
      recharges: recharges ?? this.recharges,
      claimedMissions: claimedMissions ?? this.claimedMissions,
      checkedInStationId: clearCheckIn
          ? null
          : checkedInStationId ?? this.checkedInStationId,
      location: location ?? this.location,
    );
  }
}

/// A ride offered to an online driver.
class RideOffer {
  const RideOffer({
    required this.id,
    required this.passengerName,
    required this.pickup,
    required this.destination,
    required this.distanceMeters,
    required this.driverEarningsCents,
    required this.co2AvoidedGrams,
    required this.batteryCostPercent,
  });

  final String id;
  final String passengerName;
  final Place pickup;
  final Place destination;
  final int distanceMeters;

  /// The driver's share (80% of the fare).
  final int driverEarningsCents;
  final int co2AvoidedGrams;

  /// Battery the trip will use.
  final int batteryCostPercent;
}

/// What a finished ride paid.
class TripSummary {
  const TripSummary({
    required this.earningsCents,
    required this.points,
    required this.bonusPoints,
    required this.co2AvoidedGrams,
    required this.wentOffline,
  });

  final int earningsCents;
  final int points;

  /// Mission bonuses paid by this ride.
  final int bonusPoints;
  final int co2AvoidedGrams;

  /// The battery dropped below the minimum and the driver went offline.
  final bool wentOffline;
}

/// Price of a recharge with the driver's discount.
class RechargeQuote {
  const RechargeQuote({
    required this.kwh,
    required this.fullCents,
    required this.discountPercent,
    required this.finalCents,
  });

  final int kwh;
  final int fullCents;
  final int discountPercent;
  final int finalCents;

  int get savedCents => fullCents - finalCents;
}

/// Receipt of a finished recharge.
class RechargeReceipt {
  const RechargeReceipt({
    required this.station,
    required this.quote,
    required this.points,
    required this.bonusPoints,
    required this.batteryBefore,
    required this.batteryAfter,
  });

  final ChargingStation station;
  final RechargeQuote quote;
  final int points;
  final int bonusPoints;
  final int batteryBefore;
  final int batteryAfter;
}
