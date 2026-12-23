class DeveloperProfile {
  const DeveloperProfile({
    this.firstName = '',
    this.lastName = '',
    this.title = '',
    this.location = '',
    this.bio = '',
    this.languages = const [],
  });

  final String firstName;
  final String lastName;
  final String title;
  final String location;
  final String bio;
  final List<String> languages;

  factory DeveloperProfile.fromJson(Map<String, dynamic> json) {
    return DeveloperProfile(
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      title: json['title'] as String? ?? '',
      location: json['location'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      languages: json['languages'] is List
          ? (json['languages'] as List).whereType<String>().toList()
          : const [],
    );
  }

  Map<String, String> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'title': title,
    'location': location,
    'bio': bio,
  };

  DeveloperProfile copyWith({
    String? firstName,
    String? lastName,
    String? title,
    String? location,
    String? bio,
  }) {
    return DeveloperProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      title: title ?? this.title,
      location: location ?? this.location,
      bio: bio ?? this.bio,
    );
  }
}
