import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../shared/api_config.dart';
import '../../shared/session/user_session.dart';
import 'sign_up_result.dart';

/// Data sent to create an account.
class SignUpRequest {
  const SignUpRequest({
    required this.name,
    required this.email,
    required this.phoneDigits,
    required this.password,
    this.role = UserRole.passenger,
  });

  final String name;
  final String email;

  /// DDD + number, digits only ("63999990000").
  final String phoneDigits;
  final String password;
  final UserRole role;

  /// Body of `POST /auth/register` (phone in E.164).
  Map<String, Object> toJson() => {
    'name': name,
    'email': email,
    'phone': '+55$phoneDigits',
    'password': password,
    'role': role.apiValue,
  };
}

/// Account creation backend used by the sign-up scene.
abstract interface class ServerSignUp {
  Future<SignUpResult> register(SignUpRequest request);
}

/// Offline [ServerSignUp] (mock). The demo accounts' e-mails are taken.
class DefaultServerSignUp implements ServerSignUp {
  const DefaultServerSignUp({this.delay = const Duration(milliseconds: 700)});

  static const takenEmail = 'ana@fastmob.dev';
  static const takenDriverEmail = 'carlos@fastmob.dev';

  final Duration delay;

  @override
  Future<SignUpResult> register(SignUpRequest request) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final email = request.email.toLowerCase();
    if (email == takenEmail || email == takenDriverEmail) {
      return const SignUpFailure(
        'Já existe uma conta com este e-mail.',
        field: SignUpField.email,
      );
    }
    return SignUpSuccess(
      token: 'mock-token',
      userName: request.name,
      role: request.role,
    );
  }
}

/// Real [ServerSignUp], talking to `POST /auth/register`.
class ServerSignUpReal implements ServerSignUp {
  ServerSignUpReal({
    String? baseUrl,
    http.Client? client,
    this.timeout = ApiConfig.timeout,
  }) : baseUrl = baseUrl ?? ApiConfig.defaultBaseUrl(),
       _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  @override
  Future<SignUpResult> register(SignUpRequest request) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(request.toJson()),
          )
          .timeout(timeout);
      return _toResult(response);
    } on TimeoutException {
      return const SignUpFailure('O servidor demorou demais para responder.');
    } on http.ClientException {
      return const SignUpFailure(
        'Sem conexão. Verifique sua internet e tente de novo.',
      );
    } on FormatException {
      return const SignUpFailure('Resposta inesperada do servidor.');
    }
  }

  SignUpResult _toResult(http.Response response) {
    switch (response.statusCode) {
      case 201:
      case 200:
        final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
        final user = json['user'] as Map;
        return SignUpSuccess(
          token: json['token'] as String,
          userName: user['name'] as String,
          role: UserRole.fromApi(user['role']),
        );
      case 409:
        return const SignUpFailure(
          'Já existe uma conta com este e-mail.',
          field: SignUpField.email,
        );
      case 422:
        return const SignUpFailure('Confira os dados e tente de novo.');
      default:
        return SignUpFailure('Erro no servidor (${response.statusCode}).');
    }
  }
}
