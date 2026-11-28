import 'package:fastmob/scenes/login/login_factory.dart';
import 'package:fastmob/scenes/login/login_result.dart';
import 'package:fastmob/scenes/login/login_view.dart';
import 'package:fastmob/scenes/login/login_view_model.dart';
import 'package:fastmob/scenes/login/server_login.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  late FakeLoginCoordinator coordinator;

  setUp(() => coordinator = FakeLoginCoordinator());

  LoginView view(ServerLogin server) => LoginView(
    viewModel: LoginViewModel(serverLogin: server, coordinator: coordinator),
  );

  testWidgets('LoginFactory.make builds the login scene', (tester) async {
    await tester.pumpWidget(appWithScaffold(LoginFactory.make(testServices())));

    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('renders e-mail, password and a primary button', (tester) async {
    await tester.pumpWidget(
      appWithScaffold(view(FakeServerLogin(const LoginFailure('x')))),
    );

    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(find.byType(PasswordField), findsOneWidget);
    final button = tester.widget<AppButton>(
      find.byKey(const Key('login_submit')),
    );
    expect(button.variant, AppButtonVariant.primary);
  });

  testWidgets('success opens the Home through the coordinator', (tester) async {
    final server = FakeServerLogin(
      const LoginSuccess(token: 'tok', userName: 'Ana Ribeiro'),
    );
    await tester.pumpWidget(appWithScaffold(view(server)));

    await tester.enterText(find.byKey(const Key('login_email')), 'a@b.com');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(server.calls, 1);
    expect(coordinator.shownHomeWith?.name, 'Ana Ribeiro');
    expect(coordinator.shownHomeWith?.token, 'tok');
  });

  testWidgets('failure shows the message and stays', (tester) async {
    final server = FakeServerLogin(
      const LoginFailure('E-mail ou senha incorretos.'),
    );
    await tester.pumpWidget(appWithScaffold(view(server)));

    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
    expect(coordinator.shownHomeWith, isNull);
  });

  testWidgets('typing again clears the error', (tester) async {
    await tester.pumpWidget(
      appWithScaffold(view(FakeServerLogin(const LoginFailure('Erro')))),
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();
    expect(find.byKey(const Key('login_error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login_email')), 'x');
    await tester.pump();
    expect(find.byKey(const Key('login_error')), findsNothing);
  });

  testWidgets('"Esqueci minha senha" goes to the coordinator', (tester) async {
    await tester.pumpWidget(
      appWithScaffold(view(FakeServerLogin(const LoginFailure('x')))),
    );
    await tester.tap(find.byKey(const Key('login_forgot')));
    expect(coordinator.forgotCalls, 1);
  });
}
