import 'package:fastmob/main.dart';
import 'package:fastmob/scenes/auth/auth_factory.dart';
import 'package:fastmob/scenes/auth/auth_view.dart';
import 'package:fastmob/scenes/home/home_view.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  setUp(disableMapTiles);

  testWidgets('opens on the auth screen with the orange header', (
    tester,
  ) async {
    await tester.pumpWidget(FastMobApp(home: AuthFactory.make(testServices())));

    expect(find.byType(AuthView), findsOneWidget);
    expect(find.byType(BrandHeader), findsOneWidget);
    expect(find.text('Mobilidade 100% elétrica.'), findsOneWidget);
  });

  testWidgets('logs in with the demo account and lands on the Home', (
    tester,
  ) async {
    await tester.pumpWidget(FastMobApp(home: AuthFactory.make(testServices())));

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'ana@fastmob.dev',
    );
    await tester.enterText(find.byKey(const Key('login_password')), '123456');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump(); // request
    // The mock's zero delay is still a timer: time must pass for the answer
    // (and the push of the Home route) to arrive.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500)); // fade

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.textContaining('Olá, Ana'), findsOneWidget);
  });
}
