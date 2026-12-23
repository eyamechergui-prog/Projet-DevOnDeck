/// Une offre de recrutement reçue du backend Spring Boot
/// (GET /api/organisation/offres).
class Offre {
  const Offre({
    required this.id,
    required this.titre,
    required this.description,
    required this.competences,
    required this.datePublication,
  });

  final int id;
  final String titre;
  final String description;
  final List<String> competences;

  /// Date au format "2026-12-19" (vide si le backend ne l'envoie pas).
  final String datePublication;

  /// Transforme le JSON du backend en objet Offre.
  /// Les noms (titre, description...) sont ceux de la classe Offre en Java.
  factory Offre.fromJson(Map<String, dynamic> json) {
    return Offre(
      id: (json['id'] as num).toInt(),
      titre: json['titre'] as String? ?? '',
      description: json['description'] as String? ?? '',
      competences: (json['competences'] as List<dynamic>? ?? [])
          .map((c) => c.toString())
          .toList(),
      datePublication: _readDate(json['datePublication']),
    );
  }

  /// Spring envoie normalement "2026-12-19", mais selon la configuration
  /// de Jackson ce peut être un tableau [2026, 12, 19]. On gère les deux.
  static String _readDate(Object? value) {
    if (value is List && value.length >= 3) {
      final mois = value[1].toString().padLeft(2, '0');
      final jour = value[2].toString().padLeft(2, '0');
      return '${value[0]}-$mois-$jour';
    }
    return value?.toString() ?? '';
  }

  /// "2026-12-19" -> "19/12/2026" pour l'affichage.
  String get dateAffichee {
    final parts = datePublication.split('-');
    if (parts.length != 3) return datePublication;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}
