import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  group('ImpactCard', () {
    testWidgets('shows title, value and description', (tester) async {
      await tester.pumpWidget(
        wrap(
          const ImpactCard(
            value: '1,2 kg de CO₂ evitados',
            description: 'Comparado a um carro a combustão.',
          ),
        ),
      );
      expect(find.text('Corrida 100% elétrica'), findsOneWidget);
      expect(find.text('1,2 kg de CO₂ evitados'), findsOneWidget);
      expect(find.text('Comparado a um carro a combustão.'), findsOneWidget);
      expect(find.byIcon(Icons.eco_outlined), findsOneWidget);
    });
  });

  group('DriverCard battery', () {
    testWidgets('shows the battery only when given', (tester) async {
      await tester.pumpWidget(
        wrap(
          const DriverCard(
            name: 'Carlos Souza',
            rating: 4.9,
            vehicle: 'BYD Dolphin Mini branco',
            plate: 'RKT-2E31',
            batteryPercent: 82,
          ),
        ),
      );
      expect(find.text('82%'), findsOneWidget);

      await tester.pumpWidget(
        wrap(
          const DriverCard(
            name: 'Carlos Souza',
            rating: 4.9,
            vehicle: 'BYD Dolphin Mini branco',
            plate: 'RKT-2E31',
          ),
        ),
      );
      expect(find.byKey(const Key('driver_battery')), findsNothing);
    });
  });
}
