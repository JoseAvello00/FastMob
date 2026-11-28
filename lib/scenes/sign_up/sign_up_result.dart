/// Field of the sign-up form, used to attach server errors to a field.
enum SignUpField { name, email, phone, password, terms }

/// Outcome of a sign-up attempt. A [ServerSignUp] never throws.
sealed class SignUpResult {
  const SignUpResult();
}

final class SignUpSuccess extends SignUpResult {
  const SignUpSuccess({required this.token, required this.userName});

  final String token;
  final String userName;
}

final class SignUpFailure extends SignUpResult {
  const SignUpFailure(this.message, {this.field});

  final String message;

  /// When set, the message is shown under that field instead of the button.
  final SignUpField? field;
}
