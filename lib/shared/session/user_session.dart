/// Kind of account. Decides which area opens after login or sign-up.
enum UserRole {
  passenger('passenger', 'Passageiro'),
  driver('driver', 'Motorista');

  const UserRole(this.apiValue, this.label);

  /// Value of `user.role` in the API (`docs/api/auth.md`).
  final String apiValue;
  final String label;

  /// Unknown or missing values fall back to [passenger].
  static UserRole fromApi(Object? value) => switch (value) {
    'driver' => driver,
    _ => passenger,
  };
}

/// Logged-in user, created by the login or sign-up scene and handed to the
/// next scenes through their factories.
class UserSession {
  const UserSession({
    required this.token,
    required this.name,
    this.role = UserRole.passenger,
  });

  /// Bearer token for the API (see `docs/api`).
  final String token;
  final String name;
  final UserRole role;

  bool get isDriver => role == UserRole.driver;

  /// "Ana Ribeiro" -> "Ana".
  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}
