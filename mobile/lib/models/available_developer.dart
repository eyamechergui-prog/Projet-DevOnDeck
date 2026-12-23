class AvailableDeveloper {
  const AvailableDeveloper({
    required this.developerId,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.title = '',
    this.location = '',
    this.country = '',
    this.experienceLevel = '',
    this.yearsOfExperience,
    this.availability = '',
    this.bio = '',
    this.githubUrl = '',
    this.linkedinUrl = '',
    this.portfolioUrl = '',
    this.languages = const [],
    this.skills = const [],
    this.allCompetences = const [],
  });

  final int developerId;
  final String firstName;
  final String lastName;
  final String email;
  final String title;
  final String location;
  final String country;
  final String experienceLevel;
  final int? yearsOfExperience;
  final String availability;
  final String bio;
  final String githubUrl;
  final String linkedinUrl;
  final String portfolioUrl;
  final List<String> languages;
  final List<String> skills;
  final List<String> allCompetences;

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

  factory AvailableDeveloper.fromJson(Map<String, dynamic> json) {
    return AvailableDeveloper(
      developerId: _readInt(json['developerId']) ?? 0,
      firstName: _readString(json['firstName']),
      lastName: _readString(json['lastName']),
      email: _readString(json['email']),
      title: _readString(json['title']),
      location: _readString(json['location']),
      country: _readString(json['country']),
      experienceLevel: _readString(json['experienceLevel']),
      yearsOfExperience: _readInt(json['yearsOfExperience']),
      availability: _readString(json['availability']),
      bio: _readString(json['bio']),
      githubUrl: _readString(json['githubUrl']),
      linkedinUrl: _readString(json['linkedinUrl']),
      portfolioUrl: _readString(json['portfolioUrl']),
      languages: _readStringList(json['languages']),
      skills: _readStringList(json['skills']),
      allCompetences: _readStringList(json['allCompetences']),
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
}
