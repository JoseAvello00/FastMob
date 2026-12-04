import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../places/place.dart';
import 'charging_station.dart';
import 'driver_profile.dart';
import 'driver_result.dart';
import 'gamification.dart';
import 'vehicle.dart';

export 'driver_result.dart';

/// Everything the driver area does. Strategy: [DefaultDriverService]
/// simulates the backend; a real one follows `docs/api/driver.md`.
abstract interface class DriverService {
  Future<DriverResult> fetchProfile();

  Future<DriverResult> saveVehicle(Vehicle vehicle);

  /// Going online needs a vehicle and at least 15% of battery.
  Future<DriverResult> setOnline(bool online);

  /// Polled while online.
  Future<OfferResult> nextOffer();

  Future<TripResult> acceptOffer(String offerId);

  Future<DriverResult> declineOffer(String offerId);

  /// Simulates arriving at [stationId]: moves the driver there.
  Future<DriverResult> checkIn(String stationId);

  Future<RechargeResult> recharge({
    required String stationId,
    required int kwh,
  });
}

/// In-memory backend. One driver per app session, no persistence.
class DefaultDriverService implements DriverService {
  DefaultDriverService({
    this.delay = const Duration(milliseconds: 400),
    this.offerEveryPolls = 2,
    DriverProfile? initial,
  }) : _profile =
           initial ??
           DriverProfile(
             location: Palmas.myLocation.location,
             // Close to Prata: the first rides of a demo already level up.
             points: 420,
           );

  final Duration delay;

  /// A new offer arrives after this many polls while online.
  final int offerEveryPolls;

  DriverProfile _profile;
  RideOffer? _pendingOffer;
  int _polls = 0;
  int _offerCount = 0;

  static const _passengers = [
    'Ana Ribeiro',
    'Bruno Costa',
    'Marina Alves',
    'Pedro Lima',
    'Júlia Martins',
  ];

  Future<void> _wait() =>
      delay == Duration.zero ? Future<void>.value() : Future.delayed(delay);

  DriverLevel get _level => DriverLevel.forPoints(_profile.points);

  /// Pays missions reached by [profile] and returns the new profile + bonus.
  static (DriverProfile, int) _payMissions(DriverProfile profile) {
    final (ids, bonus) = Gamification.newlyCompleted(profile);
    if (ids.isEmpty) return (profile, 0);
    return (
      profile.copyWith(
        points: profile.points + bonus,
        claimedMissions: {...profile.claimedMissions, ...ids},
      ),
      bonus,
    );
  }

  @override
  Future<DriverResult> fetchProfile() async {
    await _wait();
    return DriverSuccess(_profile);
  }

  @override
  Future<DriverResult> saveVehicle(Vehicle vehicle) async {
    await _wait();
    _profile = _profile.copyWith(vehicle: vehicle);
    return DriverSuccess(_profile);
  }

  @override
  Future<DriverResult> setOnline(bool online) async {
    await _wait();
    if (online) {
      if (!_profile.hasVehicle) {
        return const DriverFailure(
          'Cadastre seu carro elétrico para ficar online.',
        );
      }
      if (_profile.batteryLow) {
        return DriverFailure(
          'Bateria baixa (${_profile.batteryPercent}%). '
          'Recarregue num eletroposto para ficar online.',
        );
      }
    } else {
      _pendingOffer = null;
    }
    _polls = 0;
    _profile = _profile.copyWith(isOnline: online);
    return DriverSuccess(_profile);
  }

  @override
  Future<OfferResult> nextOffer() async {
    await _wait();
    if (!_profile.isOnline) return const NoOfferYet();
    final pending = _pendingOffer;
    if (pending != null) return OfferReceived(pending);

    _polls++;
    if (_polls < offerEveryPolls) return const NoOfferYet();
    _polls = 0;
    final offer = _makeOffer();
    _pendingOffer = offer;
    return OfferReceived(offer);
  }

  RideOffer _makeOffer() {
    final n = _offerCount++;
    final places = Palmas.places;
    final pickup = places[n % places.length];
    final destination = places[(n + 3) % places.length];
    final straight = const Distance().as(
      LengthUnit.Meter,
      pickup.location,
      destination.location,
    );
    final meters = math.max(1500, (straight * 1.3).round());
    final km = meters / 1000;
    final fareCents = (550 + km * 190).round();
    return RideOffer(
      id: 'offer_${n + 1}',
      passengerName: _passengers[n % _passengers.length],
      pickup: pickup,
      destination: destination,
      distanceMeters: meters,
      driverEarningsCents: (fareCents * 0.8).round(),
      co2AvoidedGrams: (km * 120).round(),
      batteryCostPercent: (km * 0.6).round().clamp(2, 6),
    );
  }

  @override
  Future<TripResult> acceptOffer(String offerId) async {
    await _wait();
    final offer = _pendingOffer;
    if (offer == null || offer.id != offerId) {
      return const TripFailure('Esta oferta não está mais disponível.');
    }
    if (_profile.batteryLow ||
        _profile.batteryPercent < offer.batteryCostPercent) {
      return const TripFailure(
        'Bateria insuficiente para esta corrida. Recarregue num eletroposto.',
      );
    }
    _pendingOffer = null;

    final points = Gamification.ridePoints(offer.co2AvoidedGrams);
    final battery = math.max(
      0,
      _profile.batteryPercent - offer.batteryCostPercent,
    );
    var profile = _profile.copyWith(
      ridesToday: _profile.ridesToday + 1,
      totalRides: _profile.totalRides + 1,
      earningsTodayCents:
          _profile.earningsTodayCents + offer.driverEarningsCents,
      co2AvoidedGrams: _profile.co2AvoidedGrams + offer.co2AvoidedGrams,
      points: _profile.points + points,
      batteryPercent: battery,
      location: offer.destination.location,
      clearCheckIn: true,
    );
    final (paid, bonus) = _payMissions(profile);
    profile = paid;
    final wentOffline = profile.batteryLow;
    if (wentOffline) profile = profile.copyWith(isOnline: false);
    _profile = profile;
    _polls = 0;

    return TripCompleted(
      profile: _profile,
      summary: TripSummary(
        earningsCents: offer.driverEarningsCents,
        points: points,
        bonusPoints: bonus,
        co2AvoidedGrams: offer.co2AvoidedGrams,
        wentOffline: wentOffline,
      ),
    );
  }

  @override
  Future<DriverResult> declineOffer(String offerId) async {
    await _wait();
    if (_pendingOffer?.id == offerId) _pendingOffer = null;
    _polls = 0;
    return DriverSuccess(_profile);
  }

  @override
  Future<DriverResult> checkIn(String stationId) async {
    await _wait();
    final station = ChargingStations.byId(stationId);
    if (station == null) {
      return const DriverFailure('Eletroposto não encontrado.');
    }
    _profile = _profile.copyWith(
      checkedInStationId: station.id,
      location: station.location,
    );
    return DriverSuccess(_profile);
  }

  @override
  Future<RechargeResult> recharge({
    required String stationId,
    required int kwh,
  }) async {
    await _wait();
    final station = ChargingStations.byId(stationId);
    if (station == null) {
      return const RechargeFailure('Eletroposto não encontrado.');
    }
    if (!_profile.hasVehicle) {
      return const RechargeFailure('Cadastre seu carro elétrico primeiro.');
    }
    if (_profile.checkedInStationId != station.id) {
      return const RechargeFailure('Faça o check-in no eletroposto primeiro.');
    }
    if (_profile.batteryPercent >= 100) {
      return const RechargeFailure('A bateria já está cheia.');
    }
    if (kwh <= 0) return const RechargeFailure('Escolha quantos kWh.');

    final amount = math.min(kwh, Gamification.freeKwh(_profile));
    final quote = Gamification.quote(
      station: station,
      level: _level,
      kwh: amount,
    );
    final points = Gamification.rechargePoints(amount);
    final before = _profile.batteryPercent;
    var profile = _profile.copyWith(
      batteryPercent: Gamification.batteryAfter(_profile, amount),
      recharges: _profile.recharges + 1,
      points: _profile.points + points,
    );
    final (paid, bonus) = _payMissions(profile);
    _profile = paid;

    return RechargeDone(
      profile: _profile,
      receipt: RechargeReceipt(
        station: station,
        quote: quote,
        points: points,
        bonusPoints: bonus,
        batteryBefore: before,
        batteryAfter: _profile.batteryPercent,
      ),
    );
  }
}
