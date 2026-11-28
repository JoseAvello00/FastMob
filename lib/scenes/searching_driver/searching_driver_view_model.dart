import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../shared/rides/ride.dart';
import '../../shared/rides/ride_service.dart';
import '../../shared/safe_notifier.dart';
import 'searching_driver_coordinator.dart';

/// Follows the ride from the driver search to the destination: polls its
/// status until it ends, lets the passenger cancel before boarding and opens
/// the rating once the ride is completed.
class SearchingDriverViewModel extends ChangeNotifier with SafeNotifier {
  SearchingDriverViewModel({
    required this._ride,
    required this._rideService,
    required this._coordinator,
    this.pollInterval = const Duration(seconds: 2),
  });

  final RideService _rideService;
  final SearchingDriverCoordinator _coordinator;
  final Duration pollInterval;

  Ride _ride;
  Timer? _timer;
  bool _isFetching = false;
  bool _isCancelling = false;
  bool _ratingOpened = false;
  String? _errorMessage;

  Ride get ride => _ride;
  bool get isSearching => _ride.status == RideStatus.searching;
  bool get hasDriver => _ride.status.hasDriver && _ride.driver != null;
  bool get isInProgress => _ride.status == RideStatus.inProgress;
  bool get isCompleted => _ride.status == RideStatus.completed;
  bool get isCancelling => _isCancelling;
  String? get errorMessage => _errorMessage;

  /// Only before the passenger boards.
  bool get canCancel => switch (_ride.status) {
    RideStatus.searching ||
    RideStatus.driverAssigned ||
    RideStatus.driverArriving => true,
    _ => false,
  };

  /// No more status changes to wait for.
  bool get isFinished => switch (_ride.status) {
    RideStatus.completed || RideStatus.cancelled || RideStatus.noDriver => true,
    _ => false,
  };

  /// Starts polling. Safe to call more than once.
  void start() {
    _timer ??= Timer.periodic(pollInterval, (_) => poll());
  }

  /// One status check; the timer calls it, tests may call it directly.
  Future<void> poll() async {
    if (_isFetching || _isCancelling || isFinished || isDisposed) return;
    _isFetching = true;
    final result = await _rideService.fetchRide(_ride.id);
    _isFetching = false;
    if (isDisposed) return;

    switch (result) {
      case RideSuccess(:final ride):
        _ride = ride;
        _errorMessage = null;
      case RideFailure(:final message):
        _errorMessage = message;
    }
    if (isFinished) _stop();
    notifyListeners();
  }

  /// Opens the rating once, after the ride is completed.
  void openRating(BuildContext context) {
    if (!isCompleted || _ratingOpened) return;
    _ratingOpened = true;
    _coordinator.showRating(context, _ride);
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> cancel(BuildContext context) async {
    if (_isCancelling || !canCancel) return;
    _isCancelling = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _rideService.cancelRide(_ride.id);

    _isCancelling = false;
    switch (result) {
      case RideSuccess(:final ride):
        _ride = ride;
        _stop();
        notifyListeners();
        if (context.mounted) _coordinator.backToHome(context);
      case RideFailure(:final message):
        _errorMessage = message;
        notifyListeners();
    }
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
