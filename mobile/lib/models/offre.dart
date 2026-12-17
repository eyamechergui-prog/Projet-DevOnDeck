class Offre {
  final int id;
  final String titre;
  final String description;
  final List<String> competences;

  const Offre({
    required this.id,
    required this.titre,
    required this.description,
    required this.competences,
  });

  factory Offre.fromJson(Map<String, dynamic> json) {
    return Offre(
      id: json['id'] as int,
      titre: json['titre'] as String? ?? '',
      description: json['description'] as String? ?? '',
      competences: List<String>.from(json['competences'] ?? []),
    );
  }
}
