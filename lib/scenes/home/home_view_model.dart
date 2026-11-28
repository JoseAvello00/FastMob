import 'package:flutter/widgets.dart';

import '../../shared/places/place.dart';
import '../../shared/places/place_search.dart';
import '../../shared/rides/ride_category.dart';
import '../../shared/rides/ride_estimate.dart';
import '../../shared/rides/ride_estimator.dart';
import '../../shared/safe_notifier.dart';
import '../../shared/session/user_session.dart';
import 'home_coordinator.dart';

/// State of the Home: the destination search and the category choice.
class HomeViewModel extends ChangeNotifier with SafeNotifier {
  HomeViewModel({
    required this.session,
    required this._placeSearch,
    required this._estimator,
    required this._coordinator,
    this.origin = Palmas.myLocation,
    this._notice,
  }) {
    onQueryChanged('');
  }

  /// One-time message for the arrival on the Home, like the CO₂ a ride that
  /// just finished avoided.
  String? _notice;

  /// Returns the notice once; later calls return null.
  String? takeNotice() {
    final notice = _notice;
    _notice = null;
    return notice;
  }

  final UserSession session;
  final Place origin;
  final PlaceSearch _placeSearch;
  final RideEstimator _estimator;
  final HomeCoordinator _coordinator;

  String _query = '';
  List<Place> _suggestions = const [];
  Place? _destination;
  RideEstimate? _estimate;
  RideCategory _selected = RideCategory.eco;
  bool _isEstimating = false;

  // Discards answers of searches that were overtaken by newer typing.
  int _searchToken = 0;

  String get query => _query;
  List<Place> get suggestions => _suggestions;
  Place? get destination => _destination;
  RideEstimate? get estimate => _estimate;
  RideCategory get selectedCategory => _selected;
  bool get isEstimating => _isEstimating;

  RideQuote? get selectedQuote => _estimate?.quoteFor(_selected);

  bool get canContinue => selectedQuote?.available ?? false;

  RideDraft? get draft {
    final destination = _destination;
    final estimate = _estimate;
    if (destination == null || estimate == null) return null;
    return RideDraft(
      origin: origin,
      destination: destination,
      estimate: estimate,
      quote: estimate.quoteFor(_selected),
    );
  }

  Future<void> onQueryChanged(String value) async {
    _query = value;
    final token = ++_searchToken;
    final results = await _placeSearch.search(value);
    if (token != _searchToken) return;
    _suggestions = results;
    notifyListeners();
  }

  Future<void> selectDestination(Place place) async {
    _destination = place;
    _estimate = null;
    _isEstimating = true;
    notifyListeners();

    final estimate = await _estimator.estimate(
      origin: origin,
      destination: place,
    );
    if (_destination != place) return;
    _estimate = estimate;
    _isEstimating = false;
    notifyListeners();
  }

  void clearDestination() {
    _destination = null;
    _estimate = null;
    _isEstimating = false;
    notifyListeners();
  }

  void selectCategory(RideCategory category) {
    _selected = category;
    notifyListeners();
  }

  void continueToConfirm(BuildContext context) {
    final draft = this.draft;
    if (draft != null && canContinue) {
      _coordinator.showConfirmRide(context, draft);
    }
  }

  void logout(BuildContext context) => _coordinator.logout(context);
}
