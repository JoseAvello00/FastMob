import 'ride.dart';
import 'ride_category.dart';
import 'ride_estimate.dart';

/// Requests and follows rides. Strategy: [DefaultRideService] simulates the
/// backend; a real implementation follows `docs/api/rides.md`.
abstract interface class RideService {
  Future<RideResult> requestRide(RideDraft draft, PaymentMethod payment);

  Future<RideResult> fetchRide(String id);

  Future<RideResult> cancelRide(String id);

  /// Rates the driver of a completed ride.
  Future<RatingResult> rateRide(String id, RideRating rating);
}

/// In-memory backend. Counting status checks: a driver accepts after
/// [assignAfterPolls], reaches the passenger [arriveAfterPolls] later and
/// drops them at the destination [tripPolls] after that.
class DefaultRideService implements RideService {
  DefaultRideService({
    this.delay = const Duration(milliseconds: 700),
    this.assignAfterPolls = 3,
    this.arriveAfterPolls = 3,
    this.tripPolls = 4,
  }) : assert(assignAfterPolls > 0 && arriveAfterPolls > 0 && tripPolls > 0);

  final Duration delay;
  final int assignAfterPolls;
  final int arriveAfterPolls;
  final int tripPolls;

  final Map<String, Ride> _rides = {};
  final Map<String, int> _polls = {};
  final Map<String, int> _tripSeconds = {};
  final Map<String, RideRating> _ratings = {};
  int _nextId = 1;

  static Driver driverFor(RideCategory category) => switch (category) {
    RideCategory.eco => const Driver(
      id: 'drv_eco',
      name: 'Carlos Souza',
      rating: 4.9,
      vehicleModel: 'BYD Dolphin Mini',
      vehicleColor: 'branco',
      plate: 'RKT-2E31',
      batteryPercent: 82,
    ),
    RideCategory.comfort => const Driver(
      id: 'drv_comfort',
      name: 'Juliana Lima',
      rating: 4.95,
      vehicleModel: 'BYD Seal',
      vehicleColor: 'azul',
      plate: 'QXE-7B09',
      batteryPercent: 76,
    ),
    RideCategory.moto => const Driver(
      id: 'drv_moto',
      name: 'Rafael Melo',
      rating: 4.8,
      vehicleModel: 'Voltz EVS',
      vehicleColor: 'preta',
      plate: 'SBA-4F12',
      batteryPercent: 68,
    ),
  };

  Future<void> _wait() =>
      delay == Duration.zero ? Future<void>.value() : Future.delayed(delay);

  @override
  Future<RideResult> requestRide(RideDraft draft, PaymentMethod payment) async {
    await _wait();
    if (_rides.values.any(
      (r) => r.status.hasDriver || r.status == RideStatus.searching,
    )) {
      return const RideFailure('Você já tem uma corrida em andamento.');
    }
    final ride = Ride(
      id: 'ride_${_nextId++}',
      status: RideStatus.searching,
      category: draft.quote.category,
      origin: draft.origin,
      destination: draft.destination,
      priceCents: draft.quote.priceCents,
      paymentMethod: payment,
      co2AvoidedGrams: draft.quote.co2AvoidedGrams,
    );
    _rides[ride.id] = ride;
    _polls[ride.id] = 0;
    _tripSeconds[ride.id] = draft.estimate.durationSeconds;
    return RideSuccess(ride);
  }

  @override
  Future<RideResult> fetchRide(String id) async {
    await _wait();
    final ride = _rides[id];
    if (ride == null) return const RideFailure('Corrida não encontrada.');
    if (_isFinished(ride.status)) return RideSuccess(ride);

    final polls = (_polls[id] ?? 0) + 1;
    _polls[id] = polls;
    final updated = _advance(ride, polls);
    _rides[id] = updated;
    return RideSuccess(updated);
  }

  static bool _isFinished(RideStatus status) =>
      status == RideStatus.completed ||
      status == RideStatus.cancelled ||
      status == RideStatus.noDriver;

  /// Where the simulated ride is after [polls] status checks.
  Ride _advance(Ride ride, int polls) {
    final arrivesAt = assignAfterPolls + arriveAfterPolls;
    final finishesAt = arrivesAt + tripPolls;

    if (polls < assignAfterPolls) return ride;
    if (polls >= finishesAt) {
      return ride.copyWith(status: RideStatus.completed, etaSeconds: 0);
    }
    if (polls >= arrivesAt) {
      final total = _tripSeconds[ride.id] ?? 0;
      return ride.copyWith(
        status: RideStatus.inProgress,
        driver: ride.driver ?? driverFor(ride.category),
        etaSeconds: _remaining(total, polls - arrivesAt, tripPolls),
      );
    }
    return ride.copyWith(
      status: RideStatus.driverArriving,
      driver: driverFor(ride.category),
      etaSeconds: _remaining(
        ride.category.etaSeconds,
        polls - assignAfterPolls,
        arriveAfterPolls,
      ),
    );
  }

  /// [total] seconds shrinking evenly over [steps] polls; [step] starts at 0.
  static int _remaining(int total, int step, int steps) =>
      (total * (steps - step) / steps).round();

  @override
  Future<RideResult> cancelRide(String id) async {
    await _wait();
    final ride = _rides[id];
    if (ride == null) return const RideFailure('Corrida não encontrada.');
    if (ride.status == RideStatus.inProgress ||
        ride.status == RideStatus.completed) {
      return const RideFailure('Esta corrida não pode mais ser cancelada.');
    }
    final cancelled = ride.copyWith(status: RideStatus.cancelled);
    _rides[id] = cancelled;
    return RideSuccess(cancelled);
  }

  @override
  Future<RatingResult> rateRide(String id, RideRating rating) async {
    await _wait();
    final ride = _rides[id];
    if (ride == null) return const RatingFailure('Corrida não encontrada.');
    if (ride.status != RideStatus.completed) {
      return const RatingFailure('A corrida ainda não terminou.');
    }
    if (_ratings.containsKey(id)) {
      return const RatingFailure('Você já avaliou esta corrida.');
    }
    _ratings[id] = rating;
    return const RatingSent();
  }

  /// The rating sent for ride [id], if any. For tests and the demo.
  RideRating? ratingOf(String id) => _ratings[id];
}
