import 'dart:math' as math;

import 'charging_station.dart';
import 'driver_profile.dart';

/// Driver level, from green points. Higher levels pay less at stations.
enum DriverLevel {
  bronze('Bronze', 0, 5),
  silver('Prata', 500, 10),
  gold('Ouro', 1500, 15),
  diamond('Diamante', 3000, 20);

  const DriverLevel(this.label, this.minPoints, this.discountPercent);

  final String label;
  final int minPoints;

  /// Discount at every charging station.
  final int discountPercent;

  static DriverLevel forPoints(int points) =>
      values.lastWhere((level) => points >= level.minPoints);

  DriverLevel? get next => index + 1 < values.length ? values[index + 1] : null;
}

/// A goal with a one-time bonus.
class Mission {
  const Mission({
    required this.id,
    required this.title,
    required this.target,
    required this.bonusPoints,
    required this.progressOf,
    this.unit = '',
  });

  final String id;
  final String title;
  final int target;
  final int bonusPoints;
  final int Function(DriverProfile) progressOf;

  /// Shown after the numbers ("g" for CO₂).
  final String unit;
}

/// A mission as seen by one driver.
class MissionStatus {
  const MissionStatus({
    required this.mission,
    required this.current,
    required this.claimed,
  });

  final Mission mission;
  final int current;
  final bool claimed;

  bool get done => current >= mission.target;
  double get progress => (current / mission.target).clamp(0, 1).toDouble();
}

/// A badge unlocked once.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.isUnlocked,
  });

  final String id;
  final String title;
  final String description;
  final bool Function(DriverProfile) isUnlocked;
}

/// Rules of the green points game. Pure functions: easy to test and to show.
abstract final class Gamification {
  /// Level discount plus partner bonus never goes above this.
  static const maxDiscountPercent = 40;

  /// Points of a finished ride.
  static int ridePoints(int co2AvoidedGrams) => 40 + co2AvoidedGrams ~/ 50;

  /// Points of a recharge.
  static int rechargePoints(int kwh) => 30 + kwh ~/ 2;

  static int discountPercent(DriverLevel level, ChargingStation station) =>
      math.min(
        level.discountPercent + station.partnerBonusPercent,
        maxDiscountPercent,
      );

  static RechargeQuote quote({
    required ChargingStation station,
    required DriverLevel level,
    required int kwh,
  }) {
    final full = kwh * station.pricePerKwhCents;
    final discount = discountPercent(level, station);
    return RechargeQuote(
      kwh: kwh,
      fullCents: full,
      discountPercent: discount,
      finalCents: (full * (100 - discount) / 100).round(),
    );
  }

  /// kWh that still fit in the battery (0 without a vehicle).
  static int freeKwh(DriverProfile profile) {
    final vehicle = profile.vehicle;
    if (vehicle == null) return 0;
    return ((100 - profile.batteryPercent) * vehicle.model.batteryKwh / 100)
        .ceil();
  }

  /// Battery after adding [kwh] (never above 100).
  static int batteryAfter(DriverProfile profile, int kwh) {
    final vehicle = profile.vehicle;
    if (vehicle == null) return profile.batteryPercent;
    final added = (kwh / vehicle.model.batteryKwh * 100).round();
    return math.min(100, profile.batteryPercent + added);
  }

  static const missions = <Mission>[
    Mission(
      id: 'rides_3',
      title: 'Faça 3 corridas hoje',
      target: 3,
      bonusPoints: 100,
      progressOf: _ridesToday,
    ),
    Mission(
      id: 'recharge_1',
      title: 'Recarregue em um eletroposto',
      target: 1,
      bonusPoints: 80,
      progressOf: _recharges,
    ),
    Mission(
      id: 'co2_2kg',
      title: 'Evite 2 kg de CO₂',
      target: 2000,
      bonusPoints: 120,
      progressOf: _co2,
      unit: 'g',
    ),
  ];

  static const achievements = <Achievement>[
    Achievement(
      id: 'first_ride',
      title: 'Primeira corrida',
      description: 'Concluiu a primeira corrida elétrica.',
      isUnlocked: _hasFirstRide,
    ),
    Achievement(
      id: 'eco_10kg',
      title: 'Eco 10 kg',
      description: 'Evitou 10 kg de CO₂.',
      isUnlocked: _eco10kg,
    ),
    Achievement(
      id: 'recharge_5',
      title: 'Rei da recarga',
      description: 'Fez 5 recargas em eletropostos.',
      isUnlocked: _recharge5,
    ),
    Achievement(
      id: 'gold',
      title: 'Nível Ouro',
      description: 'Chegou a 1.500 pontos verdes.',
      isUnlocked: _gold,
    ),
  ];

  static List<MissionStatus> missionsFor(DriverProfile profile) => [
    for (final mission in missions)
      MissionStatus(
        mission: mission,
        current: mission.progressOf(profile),
        claimed: profile.claimedMissions.contains(mission.id),
      ),
  ];

  /// Missions reached but not yet paid, and the total bonus they pay.
  static (List<String> ids, int bonus) newlyCompleted(DriverProfile profile) {
    final ids = <String>[];
    var bonus = 0;
    for (final status in missionsFor(profile)) {
      if (status.done && !status.claimed) {
        ids.add(status.mission.id);
        bonus += status.mission.bonusPoints;
      }
    }
    return (ids, bonus);
  }

  static int _ridesToday(DriverProfile p) => p.ridesToday;
  static int _recharges(DriverProfile p) => p.recharges;
  static int _co2(DriverProfile p) => p.co2AvoidedGrams;
  static bool _hasFirstRide(DriverProfile p) => p.totalRides >= 1;
  static bool _eco10kg(DriverProfile p) => p.co2AvoidedGrams >= 10000;
  static bool _recharge5(DriverProfile p) => p.recharges >= 5;
  static bool _gold(DriverProfile p) => p.points >= DriverLevel.gold.minPoints;
}
