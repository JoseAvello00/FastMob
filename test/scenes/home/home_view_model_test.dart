import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/places/place_search.dart';
import 'package:fastmob/shared/rides/ride_category.dart';
import 'package:fastmob/shared/rides/ride_estimate.dart';
import 'package:fastmob/shared/rides/ride_estimator.dart';
import 'package:fastmob/scenes/home/home_coordinator.dart';
import 'package:fastmob/scenes/home/home_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

class _FakeHomeCoordinator implements HomeCoordinator {
  RideDraft? confirmed;
  int logouts = 0;

  @override
  void showConfirmRide(BuildContext context, RideDraft draft) =>
      confirmed = draft;

  @override
  void logout(BuildContext context) => logouts++;
}

void main() {
  late _FakeHomeCoordinator coordinator;

  setUp(() {
    disableMapTiles();
    coordinator = _FakeHomeCoordinator();
  });

  HomeViewModel viewModel() => HomeViewModel(
    session: testSession,
    placeSearch: const DefaultPlaceSearch(),
    estimator: const DefaultRideEstimator(),
    coordinator: coordinator,
  );

  group('HomeViewModel', () {
    test('starts with the Palmas suggestions and no destination', () async {
      final vm = viewModel();
      await Future<void>.delayed(Duration.zero);
      expect(vm.suggestions, Palmas.places);
      expect(vm.destination, isNull);
      expect(vm.canContinue, isFalse);
    });

    test(
      'choosing a destination estimates every category, Eco first',
      () async {
        final vm = viewModel();
        await vm.selectDestination(Palmas.places.first);

        expect(vm.estimate?.quotes, hasLength(RideCategory.values.length));
        expect(vm.selectedCategory, RideCategory.eco);
        expect(vm.canContinue, isTrue);
      },
    );

    test('the draft follows the selected category', () async {
      final vm = viewModel();
      await vm.selectDestination(Palmas.places.first);
      vm.selectCategory(RideCategory.moto);
      expect(vm.draft?.quote.category, RideCategory.moto);
    });

    test('clearing the destination goes back to the search', () async {
      final vm = viewModel();
      await vm.selectDestination(Palmas.places.first);
      vm.clearDestination();
      expect(vm.destination, isNull);
      expect(vm.draft, isNull);
    });
  });
}
