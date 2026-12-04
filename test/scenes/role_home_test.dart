import 'dart:convert';

import 'package:fastmob/scenes/driver_home/driver_home_view.dart';
import 'package:fastmob/scenes/home/home_view.dart';
import 'package:fastmob/scenes/login/login_result.dart';
import 'package:fastmob/scenes/login/server_login.dart';
import 'package:fastmob/scenes/role_home.dart';
import 'package:fastmob/scenes/sign_up/server_sign_up.dart';
import 'package:fastmob/scenes/sign_up/sign_up_result.dart';
import 'package:fastmob/scenes/sign_up/sign_up_view.dart';
import 'package:fastmob/scenes/sign_up/sign_up_view_model.dart';
import 'package:fastmob/shared/session/user_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../fakes.dart';

/// Two kinds of account: passenger and driver (feature 003).
void main() {
  setUp(disableMapTiles);

  group('UserRole', () {
    test('reads the API value, defaulting to passenger', () {
      expect(UserRole.fromApi('driver'), UserRole.driver);
      expect(UserRole.fromApi('passenger'), UserRole.passenger);
      expect(UserRole.fromApi(null), UserRole.passenger);
      expect(const UserSession(token: 't', name: 'A').isDriver, isFalse);
    });
  });

  group('login', () {
    const server = DefaultServerLogin(delay: Duration.zero);

    test('the demo accounts are a passenger and a driver', () async {
      final ana = await server.fetchLogin(
        email: DefaultServerLogin.email,
        password: '123456',
      );
      final carlos = await server.fetchLogin(
        email: DefaultServerLogin.driverEmail,
        password: '123456',
      );
      expect((ana as LoginSuccess).role, UserRole.passenger);
      expect((carlos as LoginSuccess).role, UserRole.driver);
      expect(carlos.userName, 'Carlos Souza');
    });

    test('the real login reads user.role', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'token': 'tok',
            'user': {'name': 'Carlos Souza', 'role': 'driver'},
          }),
          200,
        ),
      );
      final result = await ServerLoginReal(
        baseUrl: 'http://x',
        client: client,
      ).fetchLogin(email: 'c', password: 'p');
      expect((result as LoginSuccess).role, UserRole.driver);
    });
  });

  group('sign up', () {
    test('the chosen role goes to the server and to the session', () async {
      final server = FakeServerSignUp(
        const SignUpSuccess(
          token: 'tok',
          userName: 'Bruno Costa',
          role: UserRole.driver,
        ),
      );
      final vm = SignUpViewModel(
        serverSignUp: server,
        coordinator: FakeSignUpCoordinator(),
      );
      expect(vm.role, UserRole.passenger);
      vm
        ..onRoleChanged(UserRole.driver)
        ..onNameChanged('Bruno Costa')
        ..onEmailChanged('bruno@exemplo.com')
        ..onPhoneChanged('(63) 99999-0000')
        ..onPasswordChanged('Eletrico#2026')
        ..onTermsChanged(true);

      expect(await vm.submit(), isTrue);
      expect(server.lastRequest!.role, UserRole.driver);
      expect(server.lastRequest!.toJson()['role'], 'driver');
      expect(vm.session!.isDriver, isTrue);
      vm.dispose();
    });

    test('the mock echoes the role and refuses the demo e-mails', () async {
      const server = DefaultServerSignUp(delay: Duration.zero);
      final ok = await server.register(
        const SignUpRequest(
          name: 'Bruno Costa',
          email: 'bruno@exemplo.com',
          phoneDigits: '63999990000',
          password: 'Eletrico#2026',
          role: UserRole.driver,
        ),
      );
      expect((ok as SignUpSuccess).role, UserRole.driver);

      final taken = await server.register(
        const SignUpRequest(
          name: 'X Y',
          email: 'carlos@fastmob.dev',
          phoneDigits: '63999990000',
          password: 'Eletrico#2026',
        ),
      );
      expect((taken as SignUpFailure).field, SignUpField.email);
    });
  });

  group('RoleHome', () {
    testWidgets('a driver opens the driver area', (tester) async {
      useScreenSize(tester);
      await tester.pumpWidget(
        app(
          RoleHome.make(
            session: const UserSession(
              token: 't',
              name: 'Carlos Souza',
              role: UserRole.driver,
            ),
            services: testServices(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(DriverHomeView), findsOneWidget);
      expect(find.byType(HomeView), findsNothing);
    });

    testWidgets('a passenger opens the Home', (tester) async {
      useScreenSize(tester);
      await tester.pumpWidget(
        app(RoleHome.make(session: testSession, services: testServices())),
      );
      await tester.pump();
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('the sign-up form offers "Quero dirigir"', (tester) async {
      useScreenSize(tester);
      final vm = SignUpViewModel(
        serverSignUp: FakeServerSignUp(
          const SignUpSuccess(token: 't', userName: 'X'),
        ),
        coordinator: FakeSignUpCoordinator(),
      );
      await tester.pumpWidget(appWithScaffold(SignUpView(viewModel: vm)));
      expect(find.byKey(const Key('signup_driver_hint')), findsNothing);
      await tester.tap(find.text('Quero dirigir'));
      await tester.pump();
      expect(vm.role, UserRole.driver);
      expect(find.byKey(const Key('signup_driver_hint')), findsOneWidget);
    });
  });
}
