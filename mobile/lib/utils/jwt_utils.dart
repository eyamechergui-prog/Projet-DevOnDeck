import 'dart:convert';

/// Indique si un JWT est expiré, en lisant son champ "exp".
///
/// Un JWT = 3 morceaux séparés par des points : en-tête.contenu.signature.
/// Le contenu est du JSON encodé en base64. On ne vérifie PAS la signature
/// (seul le serveur le peut) : on évite seulement un appel réseau inutile.
/// Un token illisible est considéré comme expiré.
bool isJwtExpired(String token, {DateTime? now}) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return true;

    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final data = jsonDecode(payload);
    if (data is! Map<String, dynamic>) return true;

    final exp = data['exp'];
    if (exp is! num) return true;

    final nowInSeconds = (now ?? DateTime.now()).millisecondsSinceEpoch / 1000;
    return nowInSeconds >= exp;
  } on FormatException {
    return true;
  }
}
