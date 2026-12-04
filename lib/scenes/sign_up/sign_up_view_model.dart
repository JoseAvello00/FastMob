import 'package:flutter/widgets.dart';

import '../../shared/format.dart';
import '../../shared/safe_notifier.dart';
import '../../shared/session/user_session.dart';
import 'server_sign_up.dart';
import 'sign_up_coordinator.dart';
import 'sign_up_result.dart';

/// State and actions of the sign-up scene.
///
/// Field errors only show after the first submit, so the form does not scold
/// the passenger while they are still typing.
class SignUpViewModel extends ChangeNotifier with SafeNotifier {
  SignUpViewModel({required this._serverSignUp, required this._coordinator});

  final ServerSignUp _serverSignUp;
  final SignUpCoordinator _coordinator;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const minPasswordLength = 8;

  String _name = '';
  String _email = '';
  String _phone = '';
  String _password = '';
  bool _acceptedTerms = false;
  UserRole _role = UserRole.passenger;

  bool _submitted = false;
  bool _isLoading = false;
  String? _errorMessage;
  final Map<SignUpField, String> _serverErrors = {};
  UserSession? _session;

  bool get acceptedTerms => _acceptedTerms;

  /// Kind of account being created; passenger unless the person picks driver.
  UserRole get role => _role;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserSession? get session => _session;

  /// Message to show under [field], or null.
  String? errorFor(SignUpField field) {
    final server = _serverErrors[field];
    if (server != null) return server;
    if (!_submitted) return null;
    return validate()[field];
  }

  /// All local validation errors of the current values.
  Map<SignUpField, String> validate() {
    final errors = <SignUpField, String>{};
    final words = _name.trim().split(RegExp(r'\s+'));
    if (words.length < 2 || words.any((w) => w.length < 2)) {
      errors[SignUpField.name] = 'Informe nome e sobrenome.';
    }
    if (!_emailPattern.hasMatch(_email.trim())) {
      errors[SignUpField.email] = 'Informe um e-mail válido.';
    }
    if (phoneDigits(_phone).length != 11) {
      errors[SignUpField.phone] = 'Celular com DDD: (63) 99999-9999.';
    }
    if (_password.length < minPasswordLength) {
      errors[SignUpField.password] =
          'Use pelo menos $minPasswordLength caracteres.';
    }
    if (!_acceptedTerms) {
      errors[SignUpField.terms] = 'Aceite os termos para continuar.';
    }
    return errors;
  }

  void _changed(SignUpField field) {
    _serverErrors.remove(field);
    _errorMessage = null;
    notifyListeners();
  }

  void onNameChanged(String value) {
    _name = value;
    _changed(SignUpField.name);
  }

  void onEmailChanged(String value) {
    _email = value;
    _changed(SignUpField.email);
  }

  void onPhoneChanged(String value) {
    _phone = value;
    _changed(SignUpField.phone);
  }

  void onPasswordChanged(String value) {
    _password = value;
    _changed(SignUpField.password);
  }

  void onRoleChanged(UserRole value) {
    if (_isLoading) return;
    _role = value;
    _errorMessage = null;
    notifyListeners();
  }

  void onTermsChanged(bool value) {
    _acceptedTerms = value;
    _changed(SignUpField.terms);
  }

  Future<bool> submit() async {
    if (_isLoading) return false;
    _submitted = true;
    _errorMessage = null;
    if (validate().isNotEmpty) {
      notifyListeners();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    final result = await _serverSignUp.register(
      SignUpRequest(
        name: _name.trim(),
        email: _email.trim(),
        phoneDigits: phoneDigits(_phone),
        password: _password,
        role: _role,
      ),
    );

    _isLoading = false;
    switch (result) {
      case SignUpSuccess(:final token, :final userName, :final role):
        _session = UserSession(token: token, name: userName, role: role);
      case SignUpFailure(:final message, :final field):
        if (field != null) {
          _serverErrors[field] = message;
        } else {
          _errorMessage = message;
        }
    }
    notifyListeners();
    return result is SignUpSuccess;
  }

  void openHome(BuildContext context) {
    final session = _session;
    if (session != null) _coordinator.showHome(context, session);
  }

  void openTerms(BuildContext context) => _coordinator.showTerms(context);
}
