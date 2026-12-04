import 'package:flutter/widgets.dart';

import '../../shared/safe_notifier.dart';
import '../../shared/session/user_session.dart';
import 'login_coordinator.dart';
import 'login_result.dart';
import 'server_login.dart';

/// State and actions of the login scene.
///
/// The scene logs in with whatever [ServerLogin] the factory injected: the
/// mock ([DefaultServerLogin]) or the real API ([ServerLoginReal]).
class LoginViewModel extends ChangeNotifier with SafeNotifier {
  LoginViewModel({required this._serverLogin, required this._coordinator});

  final ServerLogin _serverLogin;
  final LoginCoordinator _coordinator;

  String _email = '';
  String _password = '';
  bool _isLoading = false;
  String? _errorMessage;
  UserSession? _session;

  String get email => _email;
  String get password => _password;
  bool get isLoading => _isLoading;

  /// Message of the last failed attempt, or null.
  String? get errorMessage => _errorMessage;

  /// The session created by the last successful login, or null.
  UserSession? get session => _session;

  /// Name of the logged-in user, or null while not logged in.
  String? get userName => _session?.name;

  void onEmailChanged(String value) {
    _email = value;
    if (_errorMessage != null) _errorMessage = null;
    notifyListeners();
  }

  void onPasswordChanged(String value) {
    _password = value;
    if (_errorMessage != null) _errorMessage = null;
    notifyListeners();
  }

  Future<bool> submit() async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _serverLogin.fetchLogin(
      email: _email.trim(),
      password: _password,
    );

    _isLoading = false;
    switch (result) {
      case LoginSuccess(:final token, :final userName, :final role):
        _session = UserSession(token: token, name: userName, role: role);
      case LoginFailure(:final message):
        _errorMessage = message;
    }
    notifyListeners();
    return result is LoginSuccess;
  }

  void openHome(BuildContext context) {
    final session = _session;
    if (session != null) _coordinator.showHome(context, session);
  }

  void openForgotPassword(BuildContext context) {
    _coordinator.showForgotPassword(context);
  }
}
