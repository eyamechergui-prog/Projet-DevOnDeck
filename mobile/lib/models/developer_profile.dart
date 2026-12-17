class DeveloperProfile {
  const DeveloperProfile({
    this.firstName = '',
    this.lastName = '',
    this.title = '',
    this.location = '',
    this.bio = '',
  });

  final String firstName;
  final String lastName;
  final String title;
  final String location;
  final String bio;

  factory DeveloperProfile.fromJson(Map<String, dynamic> json) {
    return DeveloperProfile(
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      title: json['title'] as String? ?? '',
      location: json['location'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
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
