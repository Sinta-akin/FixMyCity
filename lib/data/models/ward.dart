/// Ward information for Nepal
class Ward {
  final String province;
  final String district;
  final String municipality;
  final int wardNumber;
  final double latitude;
  final double longitude;
  final String? contactPhone;
  final String? contactEmail;

  const Ward({
    required this.province,
    required this.district,
    required this.municipality,
    required this.wardNumber,
    required this.latitude,
    required this.longitude,
    this.contactPhone,
    this.contactEmail,
  });

  Map<String, dynamic> toMap() => {
    'province': province,
    'district': district,
    'municipality': municipality,
    'wardNumber': wardNumber,
    'latitude': latitude,
    'longitude': longitude,
    'contactPhone': contactPhone,
    'contactEmail': contactEmail,
  };

  factory Ward.fromJson(Map<String, dynamic> json) => Ward(
    province: json['province'],
    district: json['district'],
    municipality: json['municipality'],
    wardNumber: json['wardNumber'],
    latitude: json['latitude'],
    longitude: json['longitude'],
    contactPhone: json['contactPhone'],
    contactEmail: json['contactEmail'],
  );

  Ward copyWith({
    String? province,
    String? district,
    String? municipality,
    int? wardNumber,
    double? latitude,
    double? longitude,
    String? contactPhone,
    String? contactEmail,
  }) {
    return Ward(
      province: province ?? this.province,
      district: district ?? this.district,
      municipality: municipality ?? this.municipality,
      wardNumber: wardNumber ?? this.wardNumber,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ward &&
          runtimeType == other.runtimeType &&
          wardNumber == other.wardNumber &&
          district == other.district &&
          municipality == other.municipality;

  @override
  int get hashCode => Object.hash(wardNumber, district, municipality);
}

/// Municipality type enumeration
enum MunicipalityType {
  metropolitanCity,
  subMetropolitanCity,
  municipality,
  ruralMunicipality,
}
