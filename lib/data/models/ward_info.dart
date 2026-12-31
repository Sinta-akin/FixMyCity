// FixMyStreet — Ward & Administrative models (Nepali local governance)
// ponytail: pure Dart, no UI imports

import 'base_model.dart';

class Location with BaseModel<Location> {
  Location({
    required this.latitude,
    required this.longitude,
    this.address,
    this.landmark,
  });

  final double latitude;
  final double longitude;
  final String? address;
  final String? landmark;

  @override
  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'landmark': landmark,
    };
  }

  @override
  Location fromMap(Map<String, dynamic> map) {
    return Location(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      address: map['address'] as String?,
      landmark: map['landmark'] as String?,
    );
  }

  factory Location.fromJson(Map<String, dynamic> map) {
    return Location(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      address: map['address'] as String?,
      landmark: map['landmark'] as String?,
    );
  }

  Location copyWith({
    double? latitude,
    double? longitude,
    String? address,
    String? landmark,
  }) {
    return Location(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Location &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          address == other.address &&
          landmark == other.landmark;

  @override
  int get hashCode =>
      latitude.hashCode ^
      longitude.hashCode ^
      address.hashCode ^
      landmark.hashCode;
}

enum MunicipalityType {
  metropolitan,
  subMetropolitan,
  municipality,
  ruralMunicipality;

  String get labelEn => switch (this) {
        metropolitan => 'Metropolitan City',
        subMetropolitan => 'Sub-Metropolitan City',
        municipality => 'Municipality',
        ruralMunicipality => 'Rural Municipality',
      };

  String get labelNe => switch (this) {
        metropolitan => 'महानगरपालिका',
        subMetropolitan => 'उपमहानगरपालिका',
        municipality => 'नगरपालिका',
        ruralMunicipality => 'गाउँपालिका',
      };
}

class Ward with BaseModel<Ward> {
  Ward({
    required this.wardNumber,
    required this.name,
    required this.province,
    required this.district,
    required this.municipality,
    required this.municipalityType,
    this.typicalIssues = const [],
  });

  final int wardNumber;
  final String name;
  final String province;
  final String district;
  final String municipality;
  final MunicipalityType municipalityType;
  final List<String> typicalIssues;

  String get fullPathEn =>
      '$province → $district → $municipality → Ward No. $wardNumber';

  String get fullPathNe =>
      '$province → $district → $municipality → वडा नं. $wardNumber';

  @override
  Map<String, dynamic> toMap() {
    return {
      'ward_number': wardNumber,
      'name': name,
      'province': province,
      'district': district,
      'municipality': municipality,
      'municipality_type': municipalityType.index,
      'typical_issues': typicalIssues,
    };
  }

  @override
  Ward fromMap(Map<String, dynamic> map) {
    return Ward(
      wardNumber: map['ward_number'] as int,
      name: map['name'] as String,
      province: map['province'] as String,
      district: map['district'] as String,
      municipality: map['municipality'] as String,
      municipalityType: MunicipalityType.values[map['municipality_type'] as int],
      typicalIssues: (map['typical_issues'] as List?)
          ?.map((e) => e as String)
          .toList() ?? [],
    );
  }

  factory Ward.fromJson(Map<String, dynamic> map) {
    return Ward(
      wardNumber: map['ward_number'] as int,
      name: map['name'] as String,
      province: map['province'] as String,
      district: map['district'] as String,
      municipality: map['municipality'] as String,
      municipalityType: MunicipalityType.values[map['municipality_type'] as int],
      typicalIssues: (map['typical_issues'] as List?)
          ?.map((e) => e as String)
          .toList() ?? [],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ward &&
          runtimeType == other.runtimeType &&
          wardNumber == other.wardNumber &&
          province == other.province &&
          district == other.district &&
          municipality == other.municipality;

  @override
  int get hashCode =>
      wardNumber.hashCode ^
      province.hashCode ^
      district.hashCode ^
      municipality.hashCode;
}

/// Default demo ward: Kathmandu Metropolitan City, Ward 12, Bagmati Province
final Ward demoWard = Ward(
  wardNumber: 12,
  name: 'Kathmandu Ward 12',
  province: 'Bagmati',
  district: 'Kathmandu',
  municipality: 'Kathmandu Metropolitan City',
  municipalityType: MunicipalityType.metropolitan,
  typicalIssues: [
    'pothole',
    'garbage',
    'drainage',
    'streetlight',
  ],
);
