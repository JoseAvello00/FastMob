import 'package:flutter/widgets.dart';

import '../../shared/rides/ride.dart';
import '../../shared/rides/ride_service.dart';
import '../../shared/safe_notifier.dart';
import 'rate_ride_coordinator.dart';

/// Summary of the finished ride and the passenger's rating of the driver.
class RateRideViewModel extends ChangeNotifier with SafeNotifier {
  RateRideViewModel({
    required this.ride,
    required this._rideService,
    required this._coordinator,
  });

  final Ride ride;
  final RideService _rideService;
  final RateRideCoordinator _coordinator;

  int _stars = 0;
  String _comment = '';
  bool _isSending = false;
  bool _sent = false;
  bool _left = false;
  String? _errorMessage;

  /// 0 while no star is chosen.
  int get stars => _stars;
  String get comment => _comment;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;
  bool get canSubmit => _stars > 0 && !_isSending && !_sent;

  int get commentLength => _comment.length;
  static const maxCommentLength = RideRating.maxCommentLength;

  void setStars(int stars) {
    if (_isSending) return;
    _stars = stars.clamp(RideRating.minStars, RideRating.maxStars);
    _errorMessage = null;
    notifyListeners();
  }

  void setComment(String comment) {
    _comment = comment;
    notifyListeners();
  }

  /// Sends the rating; true when the server accepted it.
  Future<bool> submit() async {
    if (!canSubmit) return false;
    _isSending = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _rideService.rateRide(
      ride.id,
      RideRating(stars: _stars, comment: _comment),
    );

    _isSending = false;
    switch (result) {
      case RatingSent():
        _sent = true;
      case RatingFailure(:final message):
        _errorMessage = message;
    }
    notifyListeners();
    return result is RatingSent;
  }

  /// Back to the Home, after sending or skipping. Runs once.
  void leave(BuildContext context) {
    if (_left || _isSending) return;
    _left = true;
    _coordinator.backToHome(context, ride);
  }
}
