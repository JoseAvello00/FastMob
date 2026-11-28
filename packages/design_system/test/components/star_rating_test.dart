import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  group('StarRating', () {
    testWidgets('fills the stars up to the value', (tester) async {
      await tester.pumpWidget(wrap(const StarRating(value: 3)));
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
      expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(2));
    });

    testWidgets('tapping a star reports its number', (tester) async {
      int? chosen;
      await tester.pumpWidget(
        wrap(StarRating(value: 0, onChanged: (stars) => chosen = stars)),
      );
      await tester.tap(find.byKey(const Key('star_4')));
      expect(chosen, 4);
    });

    testWidgets('without onChanged it is read only', (tester) async {
      await tester.pumpWidget(wrap(const StarRating(value: 2)));
      await tester.tap(find.byKey(const Key('star_5')));
      await tester.pump();
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
    });

    testWidgets('each star is labelled for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(wrap(StarRating(value: 1, onChanged: (_) {})));
      expect(find.bySemanticsLabel('1 estrela'), findsOneWidget);
      expect(find.bySemanticsLabel('5 estrelas'), findsOneWidget);
      handle.dispose();
    });
  });
}
