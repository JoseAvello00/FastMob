import 'package:flutter/widgets.dart';

import '../../shared/rides/ride.dart';
import '../../shared/rides/ride_estimate.dart';
import '../../shared/rides/ride_service.dart';
import '../../shared/safe_notifier.dart';
import 'confirm_ride_coordinator.dart';

/// Summary of the chosen ride, payment choice and the request itself.
class ConfirmRideViewModel extends ChangeNotifier with SafeNotifier {
  ConfirmRideViewModel({
    required this.draft,
    required this._rideService,
    required this._coordinator,
  });

  final RideDraft draft;
  final RideService _rideService;
  final ConfirmRideCoordinator _coordinator;

  PaymentMethod _payment = PaymentMethod.pix;
  bool _isRequesting = false;
  String? _errorMessage;
  Ride? _ride;

  PaymentMethod get paymentMethod => _payment;
  bool get isRequesting => _isRequesting;
  String? get errorMessage => _errorMessage;

  /// The ride created by [submit], or null.
  Ride? get ride => _ride;

  void selectPaymentMethod(PaymentMethod method) {
    _payment = method;
    notifyListeners();
  }

  Future<bool> submit() async {
    if (_isRequesting) return false;
    _isRequesting = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _rideService.requestRide(draft, _payment);

    _isRequesting = false;
    switch (result) {
      case RideSuccess(:final ride):
        _ride = ride;
      case RideFailure(:final message):
        _errorMessage = message;
    }
    notifyListeners();
    return result is RideSuccess;
  }

  void openSearching(BuildContext context) {
    final ride = _ride;
    if (ride != null) _coordinator.showSearchingDriver(context, ride);
  }
}
