/// Ward information for Nepal
class WardInfo {
  final String province;
  final String district;
  final String municipality;
  final int wardNumber;
  final double latitude;
  final double longitude;
  final String? contactPhone;
  final String? contactEmail;

  const WardInfo({
    required this.province,
    required this.district,
    required this.municipality,
    required this.wardNumber,
    required this.latitude,
    required this.longitude,
    this.contactPhone,
    this.contactEmail,
  });

  Map<String, dynamic> toJson() => {
    'province': province,
    'district': district,
    'municipality': municipality,
    'wardNumber': wardNumber,
    'latitude': latitude,
    'longitude': longitude,
    'contactPhone': contactPhone,
    'contactEmail': contactEmail,
  };

  factory WardInfo.fromJson(Map<String, dynamic> json) => WardInfo(
    province: json['province'],
    district: json['district'],
    municipality: json['municipality'],
    wardNumber: json['wardNumber'],
    latitude: json['latitude'],
    longitude: json['longitude'],
    contactPhone: json['contactPhone'],
    contactEmail: json['contactEmail'],
  );

  WardInfo copyWith({
    String? province,
    String? district,
    String? municipality,
    int? wardNumber,
    double? latitude,
    double? longitude,
    String? contactPhone,
    String? contactEmail,
  }) {
    return WardInfo(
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
}
