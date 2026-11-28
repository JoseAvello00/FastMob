import 'dart:convert';

import 'package:fastmob/scenes/sign_up/server_sign_up.dart';
import 'package:fastmob/scenes/sign_up/sign_up_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _request = SignUpRequest(
  name: 'Bruno Costa',
  email: 'bruno@exemplo.com',
  phoneDigits: '63999990000',
  password: 'Eletrico#2026',
);

void main() {
  group('DefaultServerSignUp (mock)', () {
    const server = DefaultServerSignUp(delay: Duration.zero);

    test('creates a new account', () async {
      final result = await server.register(_request);
      expect((result as SignUpSuccess).userName, 'Bruno Costa');
    });

    test('the demo e-mail is already taken', () async {
      final result = await server.register(
        const SignUpRequest(
          name: 'Ana Ribeiro',
          email: 'ana@fastmob.dev',
          phoneDigits: '63999990000',
          password: '12345678',
        ),
      );
      expect((result as SignUpFailure).field, SignUpField.email);
    });
  });

  group('ServerSignUpReal', () {
    late http.Request sent;

    ServerSignUpReal answering(int status, Object body) => ServerSignUpReal(
      baseUrl: 'http://localhost:8080',
      client: MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode(body),
          status,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    test('posts to /auth/register with the phone in E.164', () async {
      final server = answering(201, {
        'token': 'tok',
        'expires_in': 3600,
        'user': {'id': 'usr_1', 'name': 'Bruno Costa', 'email': 'b@e.com'},
      });

      final result = await server.register(_request);

      expect(sent.method, 'POST');
      expect(sent.url.path, '/auth/register');
      final body = jsonDecode(sent.body) as Map;
      expect(body['phone'], '+5563999990000');
      expect((result as SignUpSuccess).token, 'tok');
    });

    test('409 points at the e-mail field', () async {
      final server = answering(409, {
        'error': {'code': 'email_taken', 'message': 'x', 'fields': {}},
      });
      final result = await server.register(_request);
      expect((result as SignUpFailure).field, SignUpField.email);
    });

    test('422 is a general message', () async {
      final server = answering(422, {
        'error': {'code': 'validation_failed', 'message': 'x', 'fields': {}},
      });
      final result = await server.register(_request);
      expect((result as SignUpFailure).field, isNull);
    });

    test('a dropped connection becomes a friendly failure', () async {
      final server = ServerSignUpReal(
        baseUrl: 'http://localhost:8080',
        client: MockClient((_) async => throw http.ClientException('down')),
      );
      final result = await server.register(_request);
      expect((result as SignUpFailure).message, contains('Sem conexão'));
    });
  });
}
