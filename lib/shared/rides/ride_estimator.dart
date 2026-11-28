import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../places/place.dart';
import 'ride_category.dart';
import 'ride_estimate.dart';

/// Computes prices for a route. Strategy: local formula today, the API's
/// `POST /rides/estimates` later.
abstract interface class RideEstimator {
  Future<RideEstimate> estimate({
    required Place origin,
    required Place destination,
  });
}

/// Straight-line distance times a street factor, at an average city speed.
class DefaultRideEstimator implements RideEstimator {
  const DefaultRideEstimator();

  /// Streets are longer than the straight line between two points.
  static const double streetFactor = 1.3;

  /// About 32 km/h, a typical urban average.
  static const double metersPerSecond = 9;

  static int priceCents(RideCategory c, int meters, int seconds) {
    final raw =
        c.baseCents +
        c.perKmCents * meters / 1000 +
        c.perMinuteCents * seconds / 60;
    final rounded = (raw / 10).round() * 10;
    return math.max(c.minimumCents, rounded);
  }

  @override
  Future<RideEstimate> estimate({
    required Place origin,
    required Place destination,
  }) async {
    final straight = const Distance().as(
      LengthUnit.Meter,
      origin.location,
      destination.location,
    );
    final meters = (straight * streetFactor).round();
    final seconds = (meters / metersPerSecond).round();

    return RideEstimate(
      distanceMeters: meters,
      durationSeconds: seconds,
      quotes: [
        for (final category in RideCategory.values)
          RideQuote(
            category: category,
            priceCents: priceCents(category, meters, seconds),
            etaSeconds: category.etaSeconds,
            co2AvoidedGrams: (category.avoidedCo2GramsPerKm * meters / 1000)
                .round(),
          ),
      ],
    );
  }
}
