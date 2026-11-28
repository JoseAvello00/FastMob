import '../places/place.dart';
import 'ride_category.dart';

/// Price and timing of one category for a route.
class RideQuote {
  const RideQuote({
    required this.category,
    required this.priceCents,
    required this.etaSeconds,
    required this.co2AvoidedGrams,
    this.available = true,
  });

  final RideCategory category;
  final int priceCents;
  final int etaSeconds;
  final int co2AvoidedGrams;
  final bool available;
}

/// All quotes for one route.
class RideEstimate {
  const RideEstimate({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.quotes,
  });

  final int distanceMeters;
  final int durationSeconds;
  final List<RideQuote> quotes;

  RideQuote quoteFor(RideCategory category) =>
      quotes.firstWhere((quote) => quote.category == category);
}

/// What the passenger chose on the Home: route plus category.
class RideDraft {
  const RideDraft({
    required this.origin,
    required this.destination,
    required this.estimate,
    required this.quote,
  });

  final Place origin;
  final Place destination;
  final RideEstimate estimate;
  final RideQuote quote;
}
