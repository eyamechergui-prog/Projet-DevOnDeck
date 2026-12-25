/// Candidature reçue par une organisation (GET /api/organisation/candidatures).
class CandidatureRecue {
  const CandidatureRecue({
    required this.id,
    required this.offreId,
    required this.offreTitre,
    required this.developerId,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.title = '',
    this.availability = '',
    this.location = '',
    this.country = '',
    this.experienceLevel = '',
    this.yearsOfExperience,
    this.bio = '',
    this.competences = const [],
    this.datePostulation = '',
    this.statut = '',
  });

  final int id;
  final int offreId;
  final String offreTitre;
  final int developerId;
  final String firstName;
  final String lastName;
  final String email;
  final String title;
  final String availability;
  final String location;
  final String country;
  final String experienceLevel;
  final int? yearsOfExperience;
  final String bio;
  final List<String> competences;
  final String datePostulation;
  final String statut;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? email : name;
  }

  String get initials {
    final first = firstName.trim().isNotEmpty ? firstName.trim()[0] : '';
    final last = lastName.trim().isNotEmpty ? lastName.trim()[0] : '';
    final combined = '$first$last'.toUpperCase();
    return combined.isEmpty ? 'D' : combined;
  }

  String get formattedLocation {
    final parts = [
      location.trim(),
      country.trim(),
    ].where((item) => item.isNotEmpty).toList();
    return parts.join(', ');
  }

  String get statutLabel {
    if (statut == 'EN_ATTENTE') return 'En attente';
    return statut;
  }

  /// "2026-12-24" -> "24/12/2026" (vide si absente).
  String get formattedDate {
    final parts = datePostulation.split('-');
    if (parts.length != 3) return datePostulation;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  factory CandidatureRecue.fromJson(Map<String, dynamic> json) {
    return CandidatureRecue(
      id: _readInt(json['id']) ?? 0,
      offreId: _readInt(json['offreId']) ?? 0,
      offreTitre: _readString(json['offreTitre']),
      developerId: _readInt(json['developerId']) ?? 0,
      firstName: _readString(json['firstName']),
      lastName: _readString(json['lastName']),
      email: _readString(json['email']),
      title: _readString(json['title']),
      availability: _readString(json['availability']),
      location: _readString(json['location']),
      country: _readString(json['country']),
      experienceLevel: _readString(json['experienceLevel']),
      yearsOfExperience: _readInt(json['yearsOfExperience']),
      bio: _readString(json['bio']),
      competences: _readStringList(json['competences']),
      datePostulation: _readDate(json['datePostulation']),
      statut: _readString(json['statut']),
    );
  }

  static String _readString(Object? value) => value is String ? value : '';

  static int? _readInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  static List<String> _readStringList(Object? value) {
    if (value is! List) return const [];
    return value.whereType<String>().toList();
  }

  static String _readDate(Object? value) {
    if (value is List && value.length >= 3) {
      final mois = value[1].toString().padLeft(2, '0');
      final jour = value[2].toString().padLeft(2, '0');
      return '${value[0]}-$mois-$jour';
    }
    return value?.toString() ?? '';
  }
}
