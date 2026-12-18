/// Les deux rôles renvoyés par le backend.
class UserRole {
  static const String developer = 'DEVELOPPEUR';
  static const String organization = 'ORGANISATION';

  static bool isKnown(String role) => role == developer || role == organization;
}

/// Ce que l'on garde de l'utilisateur connecté.
/// Le mot de passe n'est JAMAIS conservé.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.email,
    required this.role,
  });

  final String token;
  final String email;
  final String role;

  bool get isDeveloper => role == UserRole.developer;
  bool get isOrganization => role == UserRole.organization;

  /// Lit la réponse de POST /api/auth/login : {token, email, role}.
  factory AuthSession.fromLoginJson(Map<String, dynamic> json) {
    return AuthSession(
      token: json['token'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
    );
  }

  AuthSession copyWith({String? email, String? role}) {
    return AuthSession(
      token: token,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }
}
