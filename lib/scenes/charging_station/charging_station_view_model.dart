import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../shared/driver/charging_station.dart';
import '../../shared/driver/driver_profile.dart';
import '../../shared/driver/driver_service.dart';
import '../../shared/driver/gamification.dart';
import '../../shared/safe_notifier.dart';
import 'charging_station_coordinator.dart';

/// One charging station: check in, pick kWh, pay with the driver's discount.
class ChargingStationViewModel extends ChangeNotifier with SafeNotifier {
  ChargingStationViewModel({
    required this.station,
    required this._driverService,
    required this._coordinator,
  });

  final ChargingStation station;
  final DriverService _driverService;
  final ChargingStationCoordinator _coordinator;

  /// Default amount proposed when the screen opens.
  static const suggestedKwh = 20;

  DriverProfile? _profile;
  bool _isLoading = false;
  bool _isCheckingIn = false;
  bool _isRecharging = false;
  String? _errorMessage;
  int _kwh = 0;
  RechargeReceipt? _receipt;

  DriverProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isCheckingIn => _isCheckingIn;
  bool get isRecharging => _isRecharging;
  String? get errorMessage => _errorMessage;
  int get kwh => _kwh;
  RechargeReceipt? get receipt => _receipt;

  DriverLevel get level => DriverLevel.forPoints(_profile?.points ?? 0);
  int get discountPercent => Gamification.discountPercent(level, station);

  /// Price per kWh after the discount.
  int get discountedPricePerKwhCents =>
      (station.pricePerKwhCents * (100 - discountPercent) / 100).round();

  bool get isCheckedIn => _profile?.checkedInStationId == station.id;
  bool get hasVehicle => _profile?.hasVehicle ?? false;
  int get freeKwh => _profile == null ? 0 : Gamification.freeKwh(_profile!);
  bool get batteryFull => (_profile?.batteryPercent ?? 0) >= 100;

  bool get canRecharge =>
      isCheckedIn && hasVehicle && !batteryFull && _kwh > 0 && !_isRecharging;

  RechargeQuote get quote =>
      Gamification.quote(station: station, level: level, kwh: _kwh);

  int get batteryAfter =>
      _profile == null ? 0 : Gamification.batteryAfter(_profile!, _kwh);

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    final result = await _driverService.fetchProfile();
    _isLoading = false;
    _apply(result);
    _kwh = math.min(suggestedKwh, freeKwh);
    notifyListeners();
  }

  void _apply(DriverResult result) {
    switch (result) {
      case DriverSuccess(:final profile):
        _profile = profile;
        _errorMessage = null;
      case DriverFailure(:final message):
        _errorMessage = message;
    }
  }

  /// Simulates arriving at the station.
  Future<void> checkIn() async {
    if (_isCheckingIn) return;
    _isCheckingIn = true;
    _errorMessage = null;
    notifyListeners();
    final result = await _driverService.checkIn(station.id);
    _isCheckingIn = false;
    _apply(result);
    notifyListeners();
  }

  void setKwh(int value) {
    _kwh = value.clamp(0, freeKwh);
    notifyListeners();
  }

  Future<bool> recharge() async {
    if (!canRecharge) return false;
    _isRecharging = true;
    _errorMessage = null;
    notifyListeners();
    final result = await _driverService.recharge(
      stationId: station.id,
      kwh: _kwh,
    );
    _isRecharging = false;
    switch (result) {
      case RechargeDone(:final profile, :final receipt):
        _profile = profile;
        _receipt = receipt;
      case RechargeFailure(:final message):
        _errorMessage = message;
    }
    notifyListeners();
    return result is RechargeDone;
  }

  void close(BuildContext context) => _coordinator.close(context);
}
