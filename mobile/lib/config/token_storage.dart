/// Garde le JWT de la session courante EN MÉMOIRE.
///
/// Les services (profil, annuaire, recherche) lisent le token ici avec
/// [readToken]. La sauvegarde durable sur le téléphone est faite
/// par SessionStorage (stockage sécurisé), et c'est AuthProvider qui
/// remplit cette classe au démarrage et à la connexion.
class TokenStorage {
  static const String missingTokenMessage =
      'Session absente. Veuillez vous reconnecter.';
  static const String sessionExpiredMessage =
      'Session expirée, veuillez vous reconnecter.';

  static String? _token;

  /// Appelée quand le serveur répond 401 (branchée par AuthProvider).
  static void Function()? onSessionExpired;

  static String readToken() => _token ?? '';

  static void setToken(String token) => _token = token;

  static void clear() => _token = null;

  /// À appeler par un service dès qu'il reçoit une réponse 401.
  static void handleUnauthorized() => onSessionExpired?.call();
}
