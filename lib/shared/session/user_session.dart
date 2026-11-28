/// Logged-in user, created by the login or sign-up scene and handed to the
/// next scenes through their factories.
class UserSession {
  const UserSession({required this.token, required this.name});

  /// Bearer token for the API (see `docs/api`).
  final String token;
  final String name;

  /// "Ana Ribeiro" -> "Ana".
  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}
