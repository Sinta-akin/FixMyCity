/// Location model for issue reporting
Location locationFromMap(dynamic v) {
  if (v is Map<String, dynamic>) return Location.fromJson(v);
  if (v is Map) {
    return Location.fromJson(v.cast<String, dynamic>());
  }
  return Location(latitude: 0, longitude: 0, address: 'Unknown');
}

class Location {
  final double latitude;
  final double longitude;
  final String? address;
  final String? landmark;
  final double? accuracy;

  const Location({
    required this.latitude,
    required this.longitude,
    this.address,
    this.landmark,
    this.accuracy,
  });

  Map<String, dynamic> toMap() => {
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'landmark': landmark,
    'accuracy': accuracy,
  };

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    address: json['address'],
    landmark: json['landmark'],
    accuracy: (json['accuracy'] as num?)?.toDouble(),
  );

  Location copyWith({
    double? latitude,
    double? longitude,
    String? address,
    String? landmark,
    double? accuracy,
  }) {
    return Location(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      accuracy: accuracy ?? this.accuracy,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Location &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
