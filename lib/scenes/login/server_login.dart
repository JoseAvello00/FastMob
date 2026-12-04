import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../shared/api_config.dart';
import '../../shared/session/user_session.dart';
import 'login_result.dart';

/// Authentication backend used by the login scene.
abstract interface class ServerLogin {
  Future<LoginResult> fetchLogin({
    required String email,
    required String password,
  });
}

/// Offline [ServerLogin] (mock) for development and previews: no network,
/// accepts only the demo accounts after a short simulated delay.
class DefaultServerLogin implements ServerLogin {
  const DefaultServerLogin({this.delay = const Duration(milliseconds: 600)});

  /// Passenger demo account.
  static const email = 'ana@fastmob.dev';

  /// Driver demo account.
  static const driverEmail = 'carlos@fastmob.dev';
  static const password = '123456';

  static const _accounts = {
    email: ('Ana Ribeiro', UserRole.passenger),
    driverEmail: ('Carlos Souza', UserRole.driver),
  };

  final Duration delay;

  @override
  Future<LoginResult> fetchLogin({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (email.isEmpty || password.isEmpty) {
      return const LoginFailure('Informe e-mail e senha.');
    }
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || password != DefaultServerLogin.password) {
      return const LoginFailure('E-mail ou senha incorretos.');
    }
    final (name, role) = account;
    return LoginSuccess(token: 'mock-token', userName: name, role: role);
  }
}

/// Real [ServerLogin], talking to the FastMob API (`POST /auth/login`).
class ServerLoginReal implements ServerLogin {
  ServerLoginReal({
    String? baseUrl,
    http.Client? client,
    this.timeout = ApiConfig.timeout,
  }) : baseUrl = baseUrl ?? ApiConfig.defaultBaseUrl(),
       _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  @override
  Future<LoginResult> fetchLogin({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(timeout);
      return _toResult(response);
    } on TimeoutException {
      return const LoginFailure('O servidor demorou demais para responder.');
    } on http.ClientException {
      return const LoginFailure(
        'Sem conexão. Verifique sua internet e tente de novo.',
      );
    } on FormatException {
      return const LoginFailure('Resposta inesperada do servidor.');
    }
  }

  LoginResult _toResult(http.Response response) {
    switch (response.statusCode) {
      case 200:
        final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
        final user = json['user'] as Map;
        return LoginSuccess(
          token: json['token'] as String,
          userName: user['name'] as String,
          role: UserRole.fromApi(user['role']),
        );
      case 401:
        return const LoginFailure('E-mail ou senha incorretos.');
      case 422:
        return const LoginFailure('Informe e-mail e senha.');
      default:
        return LoginFailure('Erro no servidor (${response.statusCode}).');
    }
  }
}
