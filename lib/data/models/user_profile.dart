// FixMyStreet — User Profile model
// ponytail: pure Dart, no UI imports

import 'package:flutter/material.dart';
import 'base_model.dart';
import 'ward.dart';

enum UserRole { citizen, officer }

class UserProfile with BaseModel<UserProfile> {
  UserProfile({
    this.id = 'local-user',
    this.name = 'Citizen',
    this.points = 0,
    List<String>? badges,
    this.language = 'en',
    this.ward,
    this.isDarkMode = false,
    this.role = UserRole.citizen,
    Set<String>? confirmedTicketIds,
    this.useNepaliNumerals = false,
    this.useBsDates = false,
    this.flagSecure = false,
    List<String>? officerWards,
  }) : badges = badges == null ? <String>[] : List<String>.of(badges),
       confirmedTicketIds = confirmedTicketIds == null
           ? <String>{}
           : Set<String>.of(confirmedTicketIds),
       officerWards = officerWards ?? const [];

  final String id;
  final String name;
  int points;
  final List<String> badges;
  String language;
  Ward? ward;
  bool isDarkMode;
  UserRole role;
  final Set<String> confirmedTicketIds;
  bool useNepaliNumerals;
  bool useBsDates;
  bool flagSecure;
  final List<String> officerWards;

  bool get isOfficer => role == UserRole.officer;
  bool canOfficerWard(String wardKey) =>
      isOfficer && (officerWards.isEmpty || officerWards.contains(wardKey));

  String wardKey(Ward w) => '${w.municipality}|${w.district}|${w.wardNumber}';

  bool hasConfirmed(String ticketId) => confirmedTicketIds.contains(ticketId);

  bool markConfirmed(String ticketId) {
    if (confirmedTicketIds.contains(ticketId)) return false;
    confirmedTicketIds.add(ticketId);
    return true;
  }

  void addPoints(int p) => points += p;

  bool hasBadge(String badge) => badges.contains(badge);

  void addBadge(String badge) {
    if (!badges.contains(badge)) badges.add(badge);
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'points': points,
      'badges': badges,
      'language': language,
      'ward': ward?.toMap(),
      'isDarkMode': isDarkMode,
      'role': role.name,
      'confirmedTicketIds': confirmedTicketIds.toList(),
      'useNepaliNumerals': useNepaliNumerals,
      'useBsDates': useBsDates,
      'flagSecure': flagSecure,
      'officerWards': officerWards,
    };
  }

  static UserRole _roleFrom(String? v) =>
      v == 'officer' ? UserRole.officer : UserRole.citizen;

  @override
  UserProfile fromMap(Map<String, dynamic> map) => UserProfile.fromJson(map);

  factory UserProfile.fromJson(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String? ?? 'local-user',
      name: map['name'] as String? ?? 'Citizen',
      points: map['points'] as int? ?? 0,
      badges: (map['badges'] as List?)?.map((e) => e as String).toList() ?? [],
      language: map['language'] as String? ?? 'en',
      ward: map['ward'] != null ? Ward.fromJson(map['ward']) : null,
      isDarkMode: map['isDarkMode'] as bool? ?? false,
      role: _roleFrom(map['role'] as String?),
      confirmedTicketIds:
          (map['confirmedTicketIds'] as List?)
              ?.map((e) => e as String)
              .toSet() ??
          const {},
      useNepaliNumerals: map['useNepaliNumerals'] as bool? ?? false,
      useBsDates: map['useBsDates'] as bool? ?? false,
      flagSecure: map['flagSecure'] as bool? ?? false,
      officerWards:
          (map['officerWards'] as List?)?.map((e) => e as String).toList() ??
          const [],
    );
  }

  UserProfile copyWith({
    String? name,
    int? points,
    List<String>? badges,
    String? language,
    Ward? ward,
    bool? isDarkMode,
    UserRole? role,
    Set<String>? confirmedTicketIds,
    bool? useNepaliNumerals,
    bool? useBsDates,
    bool? flagSecure,
    List<String>? officerWards,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      points: points ?? this.points,
      badges: badges ?? this.badges,
      language: language ?? this.language,
      ward: ward ?? this.ward,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      role: role ?? this.role,
      confirmedTicketIds: confirmedTicketIds ?? this.confirmedTicketIds,
      useNepaliNumerals: useNepaliNumerals ?? this.useNepaliNumerals,
      useBsDates: useBsDates ?? this.useBsDates,
      flagSecure: flagSecure ?? this.flagSecure,
      officerWards: officerWards ?? this.officerWards,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  String get displayLanguage => language == 'ne' ? 'नेपाली' : 'English';
}

class BadgeInfo {
  const BadgeInfo({
    required this.id,
    required this.labelEn,
    required this.labelNe,
    required this.icon,
    this.iconColor = const Color(0xFF007AFF),
    required this.threshold,
  });

  final String id;
  final String labelEn;
  final String labelNe;
  final IconData icon;
  final Color iconColor;
  final int threshold;
}

const List<BadgeInfo> civicBadges = [
  BadgeInfo(
    id: 'first_report',
    labelEn: 'First Report',
    labelNe: 'पहिलो रिपोर्ट',
    icon: Icons.flag,
    threshold: 1,
  ),
  BadgeInfo(
    id: 'road_watcher',
    labelEn: 'Road Watcher',
    labelNe: 'सडक प्रहरी',
    icon: Icons.directions,
    threshold: 5,
  ),
  BadgeInfo(
    id: 'verifier',
    labelEn: 'Verifier',
    labelNe: 'पुष्टि गर्ने',
    icon: Icons.verified,
    threshold: 20,
  ),
  BadgeInfo(
    id: 'five_hundred_club',
    labelEn: '500 Club',
    labelNe: '५०० क्लब',
    icon: Icons.emoji_events,
    threshold: 500,
  ),
  BadgeInfo(
    id: 'water_saver',
    labelEn: 'Water Saver',
    labelNe: 'पानी बचाउने',
    icon: Icons.water_drop,
    threshold: 3,
  ),
  BadgeInfo(
    id: 'ward_champion',
    labelEn: 'Ward Champion',
    labelNe: 'वर्ड च्याम्पियन',
    icon: Icons.star,
    threshold: 1000,
  ),
];
