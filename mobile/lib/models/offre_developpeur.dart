class OffreDeveloppeur {
  const OffreDeveloppeur({
    required this.id,
    required this.titre,
    required this.description,
    required this.competences,
    required this.datePublication,
    required this.organisation,
    required this.dejaPostule,
  });

  final int id;
  final String titre;
  final String description;
  final List<String> competences;

  /// Date au format "2026-12-19" (vide si le backend ne l'envoie pas).
  final String datePublication;

  /// Nom de l'organisation qui a publié l'offre.
  final String organisation;

  /// true si le développeur connecté a déjà postulé à cette offre.
  final bool dejaPostule;

  factory OffreDeveloppeur.fromJson(Map<String, dynamic> json) {
    return OffreDeveloppeur(
      id: (json['id'] as num).toInt(),
      titre: json['titre'] as String? ?? '',
      description: json['description'] as String? ?? '',
      competences: (json['competences'] as List<dynamic>? ?? [])
          .map((c) => c.toString())
          .toList(),
      datePublication: _readDate(json['datePublication']),
      organisation: (json['organisation'] as String? ?? '').trim(),
      dejaPostule: json['dejaPostule'] == true,
    );
  }

  /// Copie de l'offre avec `dejaPostule` modifié (après une candidature).
  OffreDeveloppeur copyWith({bool? dejaPostule}) {
    return OffreDeveloppeur(
      id: id,
      titre: titre,
      description: description,
      competences: competences,
      datePublication: datePublication,
      organisation: organisation,
      dejaPostule: dejaPostule ?? this.dejaPostule,
    );
  }

  /// Spring envoie normalement "2026-12-19", mais ce peut être un tableau
  /// [2026, 12, 19] selon la configuration. On gère les deux.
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