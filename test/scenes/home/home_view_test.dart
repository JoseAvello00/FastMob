import 'package:fastmob/shared/places/place_search.dart';
import 'package:fastmob/shared/rides/ride_category.dart';
import 'package:fastmob/shared/rides/ride_estimate.dart';
import 'package:fastmob/shared/rides/ride_estimator.dart';
import 'package:fastmob/scenes/home/home_coordinator.dart';
import 'package:fastmob/scenes/home/home_factory.dart';
import 'package:fastmob/scenes/home/home_view.dart';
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

  group('HomeView notice', () {
    testWidgets('shows the notice once on arrival', (tester) async {
      final vm = HomeViewModel(
        session: testSession,
        placeSearch: const DefaultPlaceSearch(),
        estimator: const DefaultRideEstimator(),
        coordinator: coordinator,
        notice: 'Corrida concluída · 850 g de CO₂ evitados',
      );
      await tester.pumpWidget(app(HomeView(viewModel: vm)));
      await tester.pump();

      expect(find.byKey(const Key('home_notice')), findsOneWidget);
      expect(
        find.text('Corrida concluída · 850 g de CO₂ evitados'),
        findsOneWidget,
      );
      expect(vm.takeNotice(), isNull);
    });

    testWidgets('no notice when none was given', (tester) async {
      await tester.pumpWidget(app(HomeView(viewModel: viewModel())));
      await tester.pump();
      expect(find.byKey(const Key('home_notice')), findsNothing);
    });
  });

  group('HomeView', () {
    testWidgets('HomeFactory builds the Home with the map', (tester) async {
      await tester.pumpWidget(
        app(HomeFactory.make(session: testSession, services: testServices())),
      );
      await tester.pump();

      expect(find.byType(HomeView), findsOneWidget);
      expect(find.text('Frota 100% elétrica'), findsOneWidget);
      expect(find.text('© OpenStreetMap'), findsOneWidget);
    });

    testWidgets('pick a place, choose a category and continue', (tester) async {
      useScreenSize(tester);
      await tester.pumpWidget(app(HomeView(viewModel: viewModel())));
      await tester.pump();

      await tester.tap(find.byKey(const Key('place_airport')));
      await tester.pump(); // loading
      await tester.pump(); // estimate

      expect(find.byKey(const Key('ride_eco')), findsOneWidget);
      expect(find.byKey(const Key('home_co2')), findsOneWidget);

      await tester.tap(find.byKey(const Key('ride_comfort')));
      await tester.pump();
      expect(find.text('Continuar com Eco Conforto'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home_continue')));
      expect(coordinator.confirmed?.destination.id, 'airport');
      expect(coordinator.confirmed?.quote.category, RideCategory.comfort);
    });

    testWidgets('searching filters the suggestions', (tester) async {
      useScreenSize(tester);
      await tester.pumpWidget(app(HomeView(viewModel: viewModel())));
      await tester.pump();

      await tester.enterText(find.byKey(const Key('home_search')), 'cesamar');
      await tester.pump();

      expect(find.byKey(const Key('place_cesamar')), findsOneWidget);
      expect(find.byKey(const Key('place_airport')), findsNothing);
    });
  });
}
