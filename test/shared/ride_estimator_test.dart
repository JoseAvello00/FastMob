import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/rides/ride_category.dart';
import 'package:fastmob/shared/rides/ride_estimator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DefaultRideEstimator', () {
    const estimator = DefaultRideEstimator();
    final airport = Palmas.places.firstWhere((p) => p.id == 'airport');

    test('quotes every electric category', () async {
      final estimate = await estimator.estimate(
        origin: Palmas.myLocation,
        destination: airport,
      );
      expect(estimate.quotes.map((q) => q.category), RideCategory.values);
      expect(estimate.distanceMeters, greaterThan(10000));
    });

    test('moto is cheapest and comfort most expensive', () async {
      final e = await estimator.estimate(
        origin: Palmas.myLocation,
        destination: airport,
      );
      final moto = e.quoteFor(RideCategory.moto).priceCents;
      final eco = e.quoteFor(RideCategory.eco).priceCents;
      final comfort = e.quoteFor(RideCategory.comfort).priceCents;
      expect(moto, lessThan(eco));
      expect(eco, lessThan(comfort));
    });

    test('prices are rounded to 10 cents and respect the minimum', () {
      expect(DefaultRideEstimator.priceCents(RideCategory.eco, 100, 10), 800);
      final p = DefaultRideEstimator.priceCents(RideCategory.eco, 12345, 1300);
      expect(p % 10, 0);
    });

    test('CO₂ avoided grows with distance', () async {
      final near = await estimator.estimate(
        origin: Palmas.myLocation,
        destination: Palmas.places.first,
      );
      final far = await estimator.estimate(
        origin: Palmas.myLocation,
        destination: airport,
      );
      expect(
        far.quoteFor(RideCategory.eco).co2AvoidedGrams,
        greaterThan(near.quoteFor(RideCategory.eco).co2AvoidedGrams),
      );
    });
  });
}
