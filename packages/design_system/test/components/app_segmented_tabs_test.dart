import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  group('AppSegmentedTabs', () {
    testWidgets('shows every label and reports taps', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 320,
            child: AppSegmentedTabs(
              labels: const ['Entrar', 'Criar conta'],
              selectedIndex: 0,
              onChanged: (index) => tapped = index,
            ),
          ),
        ),
      );

      expect(find.text('Entrar'), findsOneWidget);
      expect(find.text('Criar conta'), findsOneWidget);

      await tester.tap(find.byKey(const Key('segmented_tab_1')));
      expect(tapped, 1);
    });

    testWidgets('builds in dark theme', (tester) async {
      await tester.pumpWidget(
        wrap(
          dark: true,
          SizedBox(
            width: 320,
            child: AppSegmentedTabs(
              labels: const ['A', 'B', 'C'],
              selectedIndex: 2,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.byType(AppSegmentedTabs), findsOneWidget);
    });
  });
}
