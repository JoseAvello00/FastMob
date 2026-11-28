import 'package:fastmob/scenes/auth/auth_factory.dart';
import 'package:fastmob/scenes/auth/auth_view.dart';
import 'package:fastmob/scenes/sign_up/sign_up_result.dart';
import 'package:fastmob/scenes/sign_up/sign_up_view.dart';
import 'package:fastmob/scenes/sign_up/sign_up_view_model.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  setUp(disableMapTiles);

  Future<void> tallScreen(WidgetTester tester) async {
    useScreenSize(tester, const Size(800, 1600));
  }

  testWidgets('starts on "Entrar" and switches to "Criar conta"', (
    tester,
  ) async {
    await tallScreen(tester);
    await tester.pumpWidget(app(AuthFactory.make(testServices())));

    expect(find.byKey(const Key('login_submit')), findsOneWidget);
    expect(find.byKey(const Key('signup_submit')), findsNothing);

    await tester.tap(find.byKey(const Key('segmented_tab_1')));
    await tester.pump();

    expect(find.byKey(const Key('signup_submit')), findsOneWidget);
    expect(find.byKey(const Key('login_submit')), findsNothing);
  });

  testWidgets('keeps what was typed when switching tabs', (tester) async {
    await tallScreen(tester);
    await tester.pumpWidget(app(AuthFactory.make(testServices())));

    await tester.enterText(find.byKey(const Key('login_email')), 'a@b.com');
    await tester.tap(find.byKey(const Key('segmented_tab_1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('segmented_tab_0')));
    await tester.pump();

    expect(find.text('a@b.com'), findsOneWidget);
  });

  testWidgets('can open directly on the sign-up tab', (tester) async {
    await tallScreen(tester);
    await tester.pumpWidget(
      app(AuthFactory.make(testServices(), initialTab: AuthTab.signUp)),
    );
    expect(find.byKey(const Key('signup_submit')), findsOneWidget);
  });

  group('SignUpView', () {
    late FakeSignUpCoordinator coordinator;
    late FakeServerSignUp server;

    Widget build() => appWithScaffold(
      SignUpView(
        viewModel: SignUpViewModel(
          serverSignUp: server,
          coordinator: coordinator,
        ),
      ),
    );

    setUp(() {
      coordinator = FakeSignUpCoordinator();
      server = FakeServerSignUp(
        const SignUpSuccess(token: 'tok', userName: 'Bruno Costa'),
      );
    });

    testWidgets('masks the phone while typing', (tester) async {
      await tallScreen(tester);
      await tester.pumpWidget(build());

      await tester.enterText(
        find.byKey(const Key('signup_phone')),
        '63999990000',
      );
      await tester.pump();

      expect(find.text('(63) 99999-0000'), findsOneWidget);
    });

    testWidgets('submitting empty shows the field errors', (tester) async {
      await tallScreen(tester);
      await tester.pumpWidget(build());

      await tester.tap(find.byKey(const Key('signup_submit')));
      await tester.pump();

      expect(find.text('Informe nome e sobrenome.'), findsOneWidget);
      expect(find.text('Aceite os termos para continuar.'), findsOneWidget);
      expect(server.lastRequest, isNull);
    });

    testWidgets('a complete form creates the account and opens the Home', (
      tester,
    ) async {
      await tallScreen(tester);
      await tester.pumpWidget(build());

      await tester.enterText(
        find.byKey(const Key('signup_name')),
        'Bruno Costa',
      );
      await tester.enterText(
        find.byKey(const Key('signup_email')),
        'bruno@exemplo.com',
      );
      await tester.enterText(
        find.byKey(const Key('signup_phone')),
        '63999990000',
      );
      await tester.enterText(
        find.byKey(const Key('signup_password')),
        'Eletrico#2026',
      );
      await tester.tap(find.byKey(const Key('signup_terms')));
      await tester.pump();

      expect(find.byType(PasswordField), findsOneWidget);
      await tester.tap(find.byKey(const Key('signup_submit')));
      await tester.pump();

      expect(server.lastRequest?.email, 'bruno@exemplo.com');
      expect(coordinator.shownHomeWith?.name, 'Bruno Costa');
    });
  });
}
