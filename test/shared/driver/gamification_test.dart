import 'package:fastmob/shared/driver/charging_station.dart';
import 'package:fastmob/shared/driver/driver_profile.dart';
import 'package:fastmob/shared/driver/ev_models.dart';
import 'package:fastmob/shared/driver/gamification.dart';
import 'package:fastmob/shared/driver/vehicle.dart';
import 'package:fastmob/shared/places/place.dart';
import 'package:flutter_test/flutter_test.dart';

final _car = Vehicle(
  model: EvModels.byId('byd_dolphin_mini')!, // 38 kWh
  plate: 'RKT2E31',
  color: 'Branco',
  year: 2024,
);

DriverProfile _profile({int battery = 50, int points = 0, Vehicle? vehicle}) =>
    DriverProfile(
      location: Palmas.myLocation.location,
      vehicle: vehicle ?? _car,
      batteryPercent: battery,
      points: points,
    );

const _station = ChargingStation(
  id: 's',
  name: 'Teste',
  address: 'Rua',
  location: Palmas.center,
  pricePerKwhCents: 200,
  connector: 'CCS2',
  partnerBonusPercent: 10,
);

void main() {
  group('DriverLevel', () {
    test('follows the point thresholds', () {
      expect(DriverLevel.forPoints(0), DriverLevel.bronze);
      expect(DriverLevel.forPoints(499), DriverLevel.bronze);
      expect(DriverLevel.forPoints(500), DriverLevel.silver);
      expect(DriverLevel.forPoints(1500), DriverLevel.gold);
      expect(DriverLevel.forPoints(99999), DriverLevel.diamond);
      expect(DriverLevel.silver.next, DriverLevel.gold);
      expect(DriverLevel.diamond.next, isNull);
    });
  });

  group('discount and price', () {
    test('level plus partner bonus, capped at 40%', () {
      expect(Gamification.discountPercent(DriverLevel.bronze, _station), 15);
      expect(Gamification.discountPercent(DriverLevel.diamond, _station), 30);
      const generous = ChargingStation(
        id: 'g',
        name: 'G',
        address: 'A',
        location: Palmas.center,
        pricePerKwhCents: 200,
        connector: 'x',
        partnerBonusPercent: 35,
      );
      expect(
        Gamification.discountPercent(DriverLevel.diamond, generous),
        Gamification.maxDiscountPercent,
      );
    });

    test('quote applies the discount to kWh × price', () {
      final quote = Gamification.quote(
        station: _station,
        level: DriverLevel.silver, // 10% + 10% partner
        kwh: 20,
      );
      expect(quote.fullCents, 4000);
      expect(quote.discountPercent, 20);
      expect(quote.finalCents, 3200);
      expect(quote.savedCents, 800);
    });
  });

  group('battery', () {
    test('free kWh and battery after a recharge', () {
      final profile = _profile(battery: 50);
      expect(Gamification.freeKwh(profile), 19); // 50% of 38 kWh
      expect(Gamification.batteryAfter(profile, 19), 100);
      expect(Gamification.batteryAfter(profile, 100), 100);
      expect(Gamification.batteryAfter(profile, 0), 50);
    });

    test('no vehicle, no room', () {
      final profile = DriverProfile(location: Palmas.center);
      expect(Gamification.freeKwh(profile), 0);
    });
  });

  group('points and missions', () {
    test('ride and recharge points', () {
      expect(Gamification.ridePoints(500), 50);
      expect(Gamification.rechargePoints(20), 40);
    });

    test('missions are paid once', () {
      var profile = _profile().copyWith(ridesToday: 3, recharges: 1);
      final (ids, bonus) = Gamification.newlyCompleted(profile);
      expect(ids, containsAll(['rides_3', 'recharge_1']));
      expect(bonus, 180);

      profile = profile.copyWith(claimedMissions: ids.toSet());
      final (again, againBonus) = Gamification.newlyCompleted(profile);
      expect(again, isEmpty);
      expect(againBonus, 0);
    });

    test('mission progress is clamped to 1', () {
      final status = Gamification.missionsFor(
        _profile().copyWith(ridesToday: 9),
      ).firstWhere((s) => s.mission.id == 'rides_3');
      expect(status.done, isTrue);
      expect(status.progress, 1);
    });

    test('achievements unlock from the profile', () {
      final rookie = _profile();
      final veteran = _profile(points: 1600)
          .copyWith(totalRides: 1, co2AvoidedGrams: 10000, recharges: 5);
      for (final a in Gamification.achievements) {
        expect(a.isUnlocked(rookie), isFalse, reason: a.id);
        expect(a.isUnlocked(veteran), isTrue, reason: a.id);
      }
    });
  });

  group('Vehicle validation', () {
    test('accepts Mercosul and old plates, with or without hyphen', () {
      expect(Vehicle.isValidPlate('RKT-2E31'), isTrue);
      expect(Vehicle.isValidPlate('rkt2e31'), isTrue);
      expect(Vehicle.isValidPlate('ABC-1234'), isTrue);
      expect(Vehicle.isValidPlate('AB-1234'), isFalse);
      expect(Vehicle.isValidPlate('ABCD123'), isFalse);
      expect(_car.displayPlate, 'RKT-2E31');
    });

    test('reports every invalid field', () {
      final errors = Vehicle.validate(
        model: null,
        plate: 'x',
        color: '',
        year: '1999',
        currentYear: 2026,
      );
      expect(errors.keys, containsAll(VehicleField.values));

      final ok = Vehicle.validate(
        model: EvModels.all.first,
        plate: 'RKT-2E31',
        color: 'Azul',
        year: '2027',
        currentYear: 2026,
      );
      expect(ok, isEmpty);
    });
  });
}
