class MatchingResult {
  final int developerId;
  final String firstName;
  final String lastName;
  final String title;
  final int offreId;
  final String titreOffre;
  final double? score;

  const MatchingResult({
    required this.developerId,
    required this.firstName,
    required this.lastName,
    required this.title,
    required this.offreId,
    required this.titreOffre,
    required this.score,
  });

  factory MatchingResult.fromJson(Map<String, dynamic> json) {
    return MatchingResult(
      developerId: json['developerId'] as int,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      title: json['title'] as String? ?? '',
      offreId: json['offreId'] as int,
      titreOffre: json['titreOffre'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble(),
    );
  }

  String get fullName => '$firstName $lastName'.trim();
}
