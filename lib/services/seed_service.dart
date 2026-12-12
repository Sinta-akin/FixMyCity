import 'dart:convert';
import 'package:flutter/services.dart';
import '../data/models/ward.dart';

/// Service to seed and load ward data
class SeedService {
  static const String _wardDataPath = 'assets/data/kathmandu_wards.json';

  /// Load ward data from assets
  Future<List<Ward>> loadWards() async {
    final String jsonString = await rootBundle.loadString(_wardDataPath);
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Ward.fromJson(json)).toList();
  }

  /// Get ward by ward number
  Future<Ward?> getWardByNumber(int wardNumber) async {
    final wards = await loadWards();
    try {
      return wards.firstWhere((ward) => ward.wardNumber == wardNumber);
    } on StateError {
      return null;
    }
  }

  /// Get wards by district
  Future<List<Ward>> getWardsByDistrict(String district) async {
    final wards = await loadWards();
    return wards.where((ward) => ward.district == district).toList();
  }

  /// Get wards by municipality
  Future<List<Ward>> getWardsByMunicipality(String municipality) async {
    final wards = await loadWards();
    return wards.where((ward) => ward.municipality == municipality).toList();
  }
}
