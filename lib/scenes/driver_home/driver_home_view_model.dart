import 'dart:async';

import 'package:fastmob_design_system/fastmob_design_system.dart'
    show PriceText;
import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';

import '../../shared/driver/charging_station.dart';
import '../../shared/driver/driver_profile.dart';
import '../../shared/driver/driver_service.dart';
import '../../shared/driver/gamification.dart';
import '../../shared/format.dart';
import '../../shared/safe_notifier.dart';
import '../../shared/session/user_session.dart';
import 'driver_home_coordinator.dart';

/// Tabs of the driver area, in [NavigationBar] order.
enum DriverTab { drive, stations, achievements, vehicle }

/// A charging station with its distance from the driver.
typedef StationDistance = ({ChargingStation station, int meters});

/// State of the driver area: profile, online status, ride offers and the
/// derived gamification (level, missions, badges, station discounts).
class DriverHomeViewModel extends ChangeNotifier with SafeNotifier {
  DriverHomeViewModel({
    required this.session,
    required this._driverService,
    required this._coordinator,
    this.offerPollInterval = const Duration(seconds: 4),
  });

  final UserSession session;
  final DriverService _driverService;
  final DriverHomeCoordinator _coordinator;
  final Duration offerPollInterval;

  DriverProfile? _profile;
  bool _isLoading = false;
  bool _isToggling = false;
  bool _isAnswering = false;
  bool _isFetchingOffer = false;
  String? _errorMessage;
  String? _notice;
  DriverTab _tab = DriverTab.drive;
  RideOffer? _offer;
  Timer? _timer;

  DriverProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isToggling => _isToggling;
  bool get isAnswering => _isAnswering;
  String? get errorMessage => _errorMessage;
  DriverTab get tab => _tab;
  RideOffer? get offer => _offer;
  bool get isOnline => _profile?.isOnline ?? false;

  DriverLevel get level => DriverLevel.forPoints(_profile?.points ?? 0);

  List<MissionStatus> get missions =>
      _profile == null ? const [] : Gamification.missionsFor(_profile!);

  List<(Achievement, bool)> get achievements => [
    for (final achievement in Gamification.achievements)
      (achievement, _profile != null && achievement.isUnlocked(_profile!)),
  ];

  int discountFor(ChargingStation station) =>
      Gamification.discountPercent(level, station);

  /// Stations nearest first.
  List<StationDistance> get stationsByDistance {
    final here = _profile?.location;
    const distance = Distance();
    final list = [
      for (final station in ChargingStations.all)
        (
          station: station,
          meters: here == null
              ? 0
              : distance.as(LengthUnit.Meter, here, station.location).round(),
        ),
    ];
    list.sort((a, b) => a.meters.compareTo(b.meters));
    return list;
  }

  /// One-time message (trip paid, level up); the view shows it once.
  String? takeNotice() {
    final notice = _notice;
    _notice = null;
    return notice;
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    final result = await _driverService.fetchProfile();
    _isLoading = false;
    _applyProfile(result);
    notifyListeners();
  }

  void _applyProfile(DriverResult result) {
    switch (result) {
      case DriverSuccess(:final profile):
        _profile = profile;
        _errorMessage = null;
      case DriverFailure(:final message):
        _errorMessage = message;
    }
    _syncPolling();
  }

  void selectTab(DriverTab tab) {
    _tab = tab;
    notifyListeners();
  }

  Future<void> toggleOnline() async {
    if (_isToggling || _profile == null) return;
    _isToggling = true;
    _errorMessage = null;
    notifyListeners();
    final result = await _driverService.setOnline(!isOnline);
    _isToggling = false;
    _applyProfile(result);
    if (!isOnline) _offer = null;
    notifyListeners();
  }

  void _syncPolling() {
    if (isOnline && !isDisposed) {
      _timer ??= Timer.periodic(offerPollInterval, (_) => poll());
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  /// One check for a ride offer; the timer calls it, tests may too.
  Future<void> poll() async {
    if (!isOnline || _offer != null || _isFetchingOffer || isDisposed) return;
    _isFetchingOffer = true;
    final result = await _driverService.nextOffer();
    _isFetchingOffer = false;
    if (isDisposed) return;
    switch (result) {
      case OfferReceived(:final offer):
        _offer = offer;
      case NoOfferYet():
        break;
      case OfferFailure(:final message):
        _errorMessage = message;
    }
    notifyListeners();
  }

  Future<void> accept() async {
    final offer = _offer;
    if (offer == null || _isAnswering) return;
    _isAnswering = true;
    _errorMessage = null;
    notifyListeners();
    final levelBefore = level;
    final result = await _driverService.acceptOffer(offer.id);
    _isAnswering = false;
    switch (result) {
      case TripCompleted(:final profile, :final summary):
        _offer = null;
        _profile = profile;
        _notice = _tripNotice(summary, levelBefore);
        _syncPolling();
      case TripFailure(:final message):
        _errorMessage = message;
    }
    notifyListeners();
  }

  String _tripNotice(TripSummary summary, DriverLevel levelBefore) {
    final parts = [
      'Corrida concluída: +${PriceText.format(summary.earningsCents)}',
      '+${summary.points + summary.bonusPoints} pontos',
      '${formatCo2(summary.co2AvoidedGrams)} de CO₂ evitados',
    ];
    var notice = parts.join(' · ');
    if (level != levelBefore) {
      notice +=
          '\nVocê subiu para o nível ${level.label}! '
          '${level.discountPercent}% de desconto nos eletropostos.';
    }
    if (summary.wentOffline) {
      notice +=
          '\nBateria baixa: você ficou offline. Recarregue num eletroposto.';
    }
    return notice;
  }

  Future<void> decline() async {
    final offer = _offer;
    if (offer == null || _isAnswering) return;
    _isAnswering = true;
    notifyListeners();
    final result = await _driverService.declineOffer(offer.id);
    _isAnswering = false;
    _offer = null;
    _applyProfile(result);
    notifyListeners();
  }

  Future<void> openVehicleForm(BuildContext context) async {
    await _coordinator.showVehicleForm(context, _profile?.vehicle);
    if (!isDisposed) await load();
  }

  Future<void> openStation(
    BuildContext context,
    ChargingStation station,
  ) async {
    final levelBefore = level;
    await _coordinator.showStation(context, station);
    if (isDisposed) return;
    await load();
    if (level != levelBefore) {
      _notice =
          'Você subiu para o nível ${level.label}! '
          '${level.discountPercent}% de desconto nos eletropostos.';
      notifyListeners();
    }
  }

  void logout(BuildContext context) {
    _timer?.cancel();
    _timer = null;
    _coordinator.logout(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
