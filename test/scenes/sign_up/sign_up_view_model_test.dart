import 'package:fastmob/scenes/sign_up/sign_up_result.dart';
import 'package:fastmob/scenes/sign_up/sign_up_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  late FakeServerSignUp server;
  late SignUpViewModel viewModel;

  void fillValid() {
    viewModel
      ..onNameChanged('Bruno Costa')
      ..onEmailChanged('bruno@exemplo.com')
      ..onPhoneChanged('(63) 99999-0000')
      ..onPasswordChanged('Eletrico#2026')
      ..onTermsChanged(true);
  }

  setUp(() {
    server = FakeServerSignUp(
      const SignUpSuccess(token: 'tok', userName: 'Bruno Costa'),
    );
    viewModel = SignUpViewModel(
      serverSignUp: server,
      coordinator: FakeSignUpCoordinator(),
    );
  });

  test('does not show errors before the first submit', () {
    expect(viewModel.errorFor(SignUpField.name), isNull);
    expect(viewModel.errorFor(SignUpField.terms), isNull);
  });

  test(
    'an invalid form shows every error and does not call the server',
    () async {
      final created = await viewModel.submit();

      expect(created, isFalse);
      expect(server.lastRequest, isNull);
      for (final field in SignUpField.values) {
        expect(viewModel.errorFor(field), isNotNull, reason: field.name);
      }
    },
  );

  test('requires first and last name', () async {
    fillValid();
    viewModel.onNameChanged('Bruno');
    await viewModel.submit();
    expect(viewModel.errorFor(SignUpField.name), 'Informe nome e sobrenome.');
  });

  test('requires a mobile number with DDD (11 digits)', () async {
    fillValid();
    viewModel.onPhoneChanged('(63) 9999-000');
    await viewModel.submit();
    expect(viewModel.errorFor(SignUpField.phone), isNotNull);
  });

  test('a valid form sends phone digits and creates the session', () async {
    fillValid();
    final created = await viewModel.submit();

    expect(created, isTrue);
    expect(server.lastRequest?.phoneDigits, '63999990000');
    expect(server.lastRequest?.toJson()['phone'], '+5563999990000');
    expect(viewModel.session?.name, 'Bruno Costa');
  });

  test('a server error tied to a field shows under that field', () async {
    server = FakeServerSignUp(
      const SignUpFailure('Já existe uma conta.', field: SignUpField.email),
    );
    viewModel = SignUpViewModel(
      serverSignUp: server,
      coordinator: FakeSignUpCoordinator(),
    );
    fillValid();
    await viewModel.submit();

    expect(viewModel.errorFor(SignUpField.email), 'Já existe uma conta.');
    expect(viewModel.errorMessage, isNull);

    viewModel.onEmailChanged('outro@exemplo.com');
    expect(viewModel.errorFor(SignUpField.email), isNull);
  });

  test('a general server error shows above the button', () async {
    server = FakeServerSignUp(const SignUpFailure('Sem conexão.'));
    viewModel = SignUpViewModel(
      serverSignUp: server,
      coordinator: FakeSignUpCoordinator(),
    );
    fillValid();
    await viewModel.submit();
    expect(viewModel.errorMessage, 'Sem conexão.');
  });
}
