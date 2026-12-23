/// Réponse de GET/PUT /api/organisation/me/profile.
/// Les champs correspondent exactement à OrganizationProfileResponse.java.
class OrganizationProfile {
  const OrganizationProfile({
    this.id,
    this.email = '',
    this.contactFullName = '',
    this.contactRole = '',
    this.organizationName = '',
    this.website = '',
    this.phone = '',
    this.address = '',
    this.country = '',
    this.city = '',
    this.logoUrl,
    this.description = '',
    this.uniqueIdentifier = '',
    this.sector = '',
    this.companySize = '',
  });

  final int? id;
  final String email;
  final String contactFullName;
  final String contactRole;
  final String organizationName;
  final String website;
  final String phone;
  final String address;
  final String country;
  final String city;
  final String? logoUrl;
  final String description;
  final String uniqueIdentifier;
  final String sector;
  final String companySize;

  factory OrganizationProfile.fromJson(Map<String, dynamic> json) {
    return OrganizationProfile(
      id: _readInt(json['id']),
      email: _readString(json['email']),
      contactFullName: _readString(json['contactFullName']),
      contactRole: _readString(json['contactRole']),
      organizationName: _readString(json['organizationName']),
      website: _readString(json['website']),
      phone: _readString(json['phone']),
      address: _readString(json['address']),
      country: _readString(json['country']),
      city: _readString(json['city']),
      logoUrl: _readNullableString(json['logoUrl']),
      description: _readString(json['description']),
      uniqueIdentifier: _readString(json['uniqueIdentifier']),
      sector: _readString(json['sector']),
      companySize: _readString(json['companySize']),
    );
  }

  static String _readString(Object? value) {
    return value is String ? value : '';
  }

  static String? _readNullableString(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return value;
  }

  static int? _readInt(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
