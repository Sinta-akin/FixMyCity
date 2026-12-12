// FixMyStreet — Issue Report model (Nepali civic categories)
// ponytail: pure Dart, no UI imports except Color for severity

import 'package:flutter/material.dart';
import 'base_model.dart';
import 'ward.dart';
import 'location.dart';

enum IssueCategory {
  roadFootpath,
  waste,
  drainage,
  water,
  electricity,
  safetyParks,
  other;

  String get labelEn => switch (this) {
    roadFootpath => 'Road & Footpath',
    waste => 'Waste Management',
    drainage => 'Drainage & Waterlogging',
    water => 'Drinking Water',
    electricity => 'Streetlight & Electricity',
    safetyParks => 'Public Safety & Parks',
    other => 'Other',
  };

  String get labelNe => switch (this) {
    roadFootpath => 'सडक तथा पेटी',
    waste => 'फोहोर व्यवस्थापन',
    drainage => 'ढल तथा पानी जम्ने',
    water => 'खानेपानी',
    electricity => 'सडक बत्ती तथा विद्युत',
    safetyParks => 'सार्वजनिक सुरक्षा तथा पार्क',
    other => 'अन्य',
  };

  int get baseSeverityScore => switch (this) {
    roadFootpath => 80,
    water => 75,
    drainage => 70,
    electricity => 65,
    waste => 60,
    safetyParks => 55,
    other => 40,
  };

  String get assetName => switch (this) {
    roadFootpath => 'assets/images/pothole.png',
    waste => 'assets/images/garbage.png',
    water => 'assets/images/water.png',
    electricity => 'assets/images/streetlight.png',
    drainage => 'assets/images/placeholder.png',
    safetyParks => 'assets/images/placeholder.png',
    other => 'assets/images/placeholder.png',
  };
}

enum ReportStatus {
  submitted,
  verified,
  assigned,
  inProgress,
  resolved;

  String get labelEn => switch (this) {
    submitted => 'Submitted',
    verified => 'Verified',
    assigned => 'Assigned',
    inProgress => 'In Progress',
    resolved => 'Resolved',
  };

  String get labelNe => switch (this) {
    submitted => 'बुझाइएको',
    verified => 'प्रमाणित',
    assigned => 'नियुक्त',
    inProgress => 'कार्यरत',
    resolved => 'समाधान भएको',
  };
}

enum SeverityLevel {
  critical,
  high,
  medium,
  low;

  String get labelEn => switch (this) {
    critical => 'Critical',
    high => 'High',
    medium => 'Medium',
    low => 'Low',
  };

  String get labelNe => switch (this) {
    critical => 'गम्भीर',
    high => 'उच्च',
    medium => 'मध्यम',
    low => 'कम',
  };

  Color get colorEn => switch (this) {
    critical => const Color(0xFFFF3B30),
    high => const Color(0xFFFF9F0A),
    medium => const Color(0xFFFFCC00),
    low => const Color(0xFF34C759),
  };
}

class IssueReport with BaseModel<IssueReport> {
  IssueReport({
    required this.ticketId,
    required this.category,
    required this.location,
    this.description = '',
    this.status = ReportStatus.submitted,
    this.severityLevel = SeverityLevel.low,
    this.severityScore = 0,
    this.confirmations = 0,
    this.photoPath,
    this.resolutionPhotoPath,
    required this.createdAt,
    this.updatedAt,
    this.syncedAt,
    this.ward,
  });

  final String ticketId;
  final IssueCategory category;
  final Location location;
  final String description;
  ReportStatus status;
  SeverityLevel severityLevel;
  int severityScore;
  int confirmations;
  String? photoPath;
  String? resolutionPhotoPath;
  final DateTime createdAt;
  DateTime? updatedAt;
  DateTime? syncedAt;
  Ward? ward;

  void recomputeSeverity() {
    int score = category.baseSeverityScore;
    if (location.landmark != null && location.landmark!.isNotEmpty) {
      score += 15;
    }
    score += (confirmations * 5).clamp(0, 20);
    // Waiting-time component (deterministic rules engine, not AI):
    // unresolved issues gain urgency with age.
    if (status != ReportStatus.resolved) {
      final hours = DateTime.now().difference(createdAt).inHours;
      if (hours >= 72) score += 10;
      if (hours >= 48) score += 5;
    }
    severityScore = score.clamp(0, 100);
    severityLevel = SeverityLevel.values.firstWhere(
      (l) => score >= _thresholdFor(l),
      orElse: () => SeverityLevel.low,
    );
    updatedAt = DateTime.now();
  }

  int _thresholdFor(SeverityLevel l) => switch (l) {
    SeverityLevel.critical => 80,
    SeverityLevel.high => 60,
    SeverityLevel.medium => 40,
    SeverityLevel.low => 0,
  };

  static bool canTransition(
    ReportStatus from,
    ReportStatus to, {
    bool hasResolutionPhoto = false,
  }) {
    const allowed = {
      ReportStatus.submitted: {ReportStatus.verified},
      ReportStatus.verified: {ReportStatus.assigned},
      ReportStatus.assigned: {ReportStatus.inProgress},
      ReportStatus.inProgress: {ReportStatus.resolved},
    };
    if (to == ReportStatus.resolved && !hasResolutionPhoto) return false;
    return allowed[from]?.contains(to) ?? false;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'ticket_id': ticketId,
      'category': category.name,
      'location': location.toMap(),
      'description': description,
      'status': status.name,
      'severity_level': severityLevel.name,
      'severity_score': severityScore,
      'confirmations': confirmations,
      'photo_path': photoPath,
      'resolution_photo_path': resolutionPhotoPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'synced_at': syncedAt?.toIso8601String(),
      'ward': ward?.toMap(),
    };
  }

  @override
  IssueReport fromMap(Map<String, dynamic> map) {
    return IssueReport(
      ticketId: map['ticket_id'] as String,
      category: IssueCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => IssueCategory.other,
      ),
      location: map['location'] != null
          ? Location.fromJson(map['location'] as Map<String, dynamic>)
          : Location(latitude: 0, longitude: 0, address: 'Unknown'),
      description: map['description'] as String? ?? '',
      status: ReportStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ReportStatus.submitted,
      ),
      severityLevel: SeverityLevel.values.firstWhere(
        (e) => e.name == map['severity_level'],
        orElse: () => SeverityLevel.low,
      ),
      severityScore: map['severity_score'] as int? ?? 0,
      confirmations: map['confirmations'] as int? ?? 0,
      photoPath: map['photo_path'] as String?,
      resolutionPhotoPath: map['resolution_photo_path'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      syncedAt: map['synced_at'] != null
          ? DateTime.parse(map['synced_at'] as String)
          : null,
      ward: map['ward'] != null ? Ward.fromJson(map['ward']) : null,
    );
  }

  factory IssueReport.fromJson(Map<String, dynamic> map) {
    return IssueReport(
      ticketId: map['ticket_id'] as String? ?? '',
      category: IssueCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => IssueCategory.other,
      ),
      location: map['location'] != null
          ? Location.fromJson(map['location'] as Map<String, dynamic>)
          : Location(latitude: 0, longitude: 0, address: 'Unknown'),
      description: map['description'] as String? ?? '',
      status: ReportStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ReportStatus.submitted,
      ),
      severityLevel: SeverityLevel.values.firstWhere(
        (e) => e.name == map['severity_level'],
        orElse: () => SeverityLevel.low,
      ),
      severityScore: map['severity_score'] as int? ?? 0,
      confirmations: map['confirmations'] as int? ?? 0,
      photoPath: map['photo_path'] as String?,
      resolutionPhotoPath: map['resolution_photo_path'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      syncedAt: map['synced_at'] != null
          ? DateTime.parse(map['synced_at'] as String)
          : null,
      ward: map['ward'] != null ? Ward.fromJson(map['ward']) : null,
    );
  }

  IssueReport copyWith({
    String? ticketId,
    IssueCategory? category,
    Location? location,
    String? description,
    ReportStatus? status,
    SeverityLevel? severityLevel,
    int? severityScore,
    int? confirmations,
    String? photoPath,
    String? resolutionPhotoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? syncedAt,
    Ward? ward,
  }) {
    return IssueReport(
      ticketId: ticketId ?? this.ticketId,
      category: category ?? this.category,
      location: location ?? this.location,
      description: description ?? this.description,
      status: status ?? this.status,
      severityLevel: severityLevel ?? this.severityLevel,
      severityScore: severityScore ?? this.severityScore,
      confirmations: confirmations ?? this.confirmations,
      photoPath: photoPath ?? this.photoPath,
      resolutionPhotoPath: resolutionPhotoPath ?? this.resolutionPhotoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      ward: ward ?? this.ward,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IssueReport &&
          runtimeType == other.runtimeType &&
          ticketId == other.ticketId;

  @override
  int get hashCode => ticketId.hashCode;

  String get shortTicketId => ticketId.replaceFirst(RegExp(r'^FMS-'), '');

  bool get isPendingSync => syncedAt == null;

  String get displayAddress {
    final parts = <String>[];
    if (location.landmark != null && location.landmark!.isNotEmpty) {
      parts.add(location.landmark!);
    }
    if (ward != null) {
      parts.add('वडा नं. ${ward!.wardNumber}');
    }
    if (parts.isNotEmpty) return parts.join(' • ');
    return location.address ?? location.latitude.toString();
  }
}

class StatusUpdate with BaseModel<StatusUpdate> {
  StatusUpdate({
    required this.issueTicketId,
    required this.status,
    this.note,
    this.photoPath,
    required this.createdAt,
  });

  final String issueTicketId;
  final ReportStatus status;
  final String? note;
  final String? photoPath;
  final DateTime createdAt;

  @override
  Map<String, dynamic> toMap() {
    return {
      'issue_ticket_id': issueTicketId,
      'status': status.name,
      'note': note,
      'photo_path': photoPath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  StatusUpdate fromMap(Map<String, dynamic> map) {
    return StatusUpdate(
      issueTicketId: map['issue_ticket_id'] as String,
      status: ReportStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ReportStatus.submitted,
      ),
      note: map['note'] as String?,
      photoPath: map['photo_path'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  factory StatusUpdate.fromJson(Map<String, dynamic> map) {
    return StatusUpdate(
      issueTicketId: map['issue_ticket_id'] as String,
      status: ReportStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ReportStatus.submitted,
      ),
      note: map['note'] as String?,
      photoPath: map['photo_path'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }
}
