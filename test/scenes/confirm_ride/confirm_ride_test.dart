import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/rides/ride.dart';
import 'package:fastmob/shared/rides/ride_category.dart';
import 'package:fastmob/scenes/confirm_ride/confirm_ride_coordinator.dart';
import 'package:fastmob/scenes/confirm_ride/confirm_ride_view.dart';
import 'package:fastmob/scenes/confirm_ride/confirm_ride_view_model.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

class _FakeConfirmCoordinator implements ConfirmRideCoordinator {
  Ride? searching;

  @override
  void showSearchingDriver(BuildContext context, Ride ride) => searching = ride;
}

Ride _ride({RideStatus status = RideStatus.searching, Driver? driver}) => Ride(
  id: 'ride_1',
  status: status,
  category: RideCategory.eco,
  origin: Palmas.myLocation,
  destination: Palmas.places.first,
  priceCents: 1240,
  paymentMethod: PaymentMethod.pix,
  co2AvoidedGrams: 850,
  driver: driver,
  etaSeconds: driver == null ? null : 240,
);

void main() {
  setUp(disableMapTiles);

  group('ConfirmRide', () {
    late ScriptedRideService service;
    late _FakeConfirmCoordinator coordinator;

    setUp(() {
      service = ScriptedRideService();
      coordinator = _FakeConfirmCoordinator();
    });

    Future<ConfirmRideViewModel> viewModel() async => ConfirmRideViewModel(
      draft: await draftTo(Palmas.places.first),
      rideService: service,
      coordinator: coordinator,
    );

    test('Pix is the default payment and can be changed', () async {
      final vm = await viewModel();
      expect(vm.paymentMethod, PaymentMethod.pix);
      vm.selectPaymentMethod(PaymentMethod.card);
      expect(vm.paymentMethod, PaymentMethod.card);
    });

    test('a failed request keeps the message', () async {
      service.requestAnswer = const RideFailure('Sem motoristas agora.');
      final vm = await viewModel();
      expect(await vm.submit(), isFalse);
      expect(vm.errorMessage, 'Sem motoristas agora.');
    });

    testWidgets('shows price, CO₂ card and opens the search on confirm', (
      tester,
    ) async {
      service.requestAnswer = RideSuccess(_ride());
      final vm = await tester.runAsync(viewModel);
      await tester.pumpWidget(app(ConfirmRideView(viewModel: vm!)));

      expect(find.byKey(const Key('confirm_price')), findsOneWidget);
      expect(find.byType(ImpactCard), findsOneWidget);
      expect(find.textContaining('CO₂ evitados'), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm_submit')));
      await tester.pump();

      expect(coordinator.searching?.id, 'ride_1');
    });
  });
}
