const String jwtToken = String.fromEnvironment(
  'JWT_TOKEN',
  defaultValue: '',
);

class TokenStorage {
  static const String missingTokenMessage =
      "Aucun token. Lancez l'app avec --dart-define=JWT_TOKEN=...";

  static String readToken() => jwtToken;
}
