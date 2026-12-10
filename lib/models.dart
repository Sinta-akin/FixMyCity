// FixMyStreet — models + logic (pure Dart, zero deps)
// ponytail: no codegen, no hive, no provider — just classes and functions

/// Issue category with base severity weight and icon
enum Category {
  pothole('Pothole', 80, 'warning'),
  garbage('Garbage', 50, 'delete'),
  streetlight('Streetlight', 60, 'lightbulb'),
  waterLeakage('Water Leakage', 70, 'water_drop'),
  damagedRoad('Damaged Road', 65, 'add_road'),
  publicToilet('Public Toilet', 55, 'wc'),
  strayAnimal('Stray Animal', 54, 'pets'),
  other('Other', 40, 'more_horiz');

  const Category(this.label, this.baseScore, this.icon);
  final String label;
  final int baseScore;
  final String icon;
}

/// Report status lifecycle
enum Status {
  submitted('Submitted'),
  verified('Verified'),
  assigned('Assigned'),
  inProgress('In Progress'),
  resolved('Resolved');

  const Status(this.label);
  final String label;
}

/// Severity level derived from score
enum SeverityLevel {
  critical(80, 'Critical', 0xFFE53935),
  high(60, 'High', 0xFFFB8C00),
  medium(40, 'Medium', 0xFFF5C400),
  low(0, 'Low', 0xFF43A047);

  const SeverityLevel(this.threshold, this.label, this.color);
  final int threshold;
  final String label;
  final int color;
}

/// Landmark for +15 severity bonus (seeded demo data)
class Landmark {
  const Landmark(this.name, this.lat, this.lng, this.type);
  final String name;
  final double lat;
  final double lng;
  final String type; // school, hospital, market, signal
}

/// Civic report — JSON serializable, offline-first
class CivicReport {
  CivicReport({
    required this.ticketId,
    required this.category,
    required this.lat,
    required this.lng,
    required this.address,
    required this.photoPath,
    this.description = '',
    this.severityScore = 0,
    this.severityLevel = SeverityLevel.low,
    this.status = Status.submitted,
    this.confirmations = 0,
    this.wardId = 'ward-12',
    this.nearLandmark = false,
    this.resolutionPhotoPath,
    required this.createdAt,
    DateTime? updatedAt,
    this.syncedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  final String ticketId;
  final Category category;
  final double lat;
  final double lng;
  final String address;
  final String photoPath;
  final String description;
  int severityScore;
  SeverityLevel severityLevel;
  Status status;
  int confirmations;
  final String wardId;
  final bool nearLandmark;
  String? resolutionPhotoPath;
  final DateTime createdAt;
  DateTime updatedAt;
  DateTime? syncedAt; // null = pending sync

  /// Compute severity from category, landmark proximity, confirmations, photo
  void recomputeSeverity(List<Landmark> landmarks) {
    int score = category.baseScore;
    if (nearLandmark) score += 15;
    score += (confirmations * 5).clamp(0, 20);
    severityScore = score.clamp(0, 100);
    severityLevel = SeverityLevel.values.firstWhere(
      (l) => score >= l.threshold,
      orElse: () => SeverityLevel.low,
    );
  }

  /// Valid status transitions (officer only)
  static bool canTransition(
    Status from,
    Status to, {
    bool hasResolutionPhoto = false,
  }) {
    const allowed = {
      Status.submitted: {Status.verified},
      Status.verified: {Status.assigned},
      Status.assigned: {Status.inProgress},
      Status.inProgress: {Status.resolved},
    };
    if (to == Status.resolved && !hasResolutionPhoto) return false;
    return allowed[from]?.contains(to) ?? false;
  }

  Map<String, dynamic> toJson() => {
    'ticketId': ticketId,
    'category': category.name,
    'lat': lat,
    'lng': lng,
    'address': address,
    'photoPath': photoPath,
    'description': description,
    'severityScore': severityScore,
    'severityLevel': severityLevel.name,
    'status': status.name,
    'confirmations': confirmations,
    'wardId': wardId,
    'nearLandmark': nearLandmark,
    'resolutionPhotoPath': resolutionPhotoPath,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'syncedAt': syncedAt?.toIso8601String(),
  };

  static CivicReport fromJson(Map<String, dynamic> j) => CivicReport(
    ticketId: j['ticketId'] as String,
    category: Category.values.byName(j['category'] as String),
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    address: j['address'] as String,
    photoPath: j['photoPath'] as String,
    description: j['description'] as String? ?? '',
    severityScore: j['severityScore'] as int? ?? 0,
    severityLevel: SeverityLevel.values.byName(
      j['severityLevel'] as String? ?? 'low',
    ),
    status: Status.values.byName(j['status'] as String? ?? 'submitted'),
    confirmations: j['confirmations'] as int? ?? 0,
    wardId: j['wardId'] as String? ?? 'ward-12',
    nearLandmark: j['nearLandmark'] as bool? ?? false,
    resolutionPhotoPath: j['resolutionPhotoPath'] as String?,
    createdAt: DateTime.parse(j['createdAt'] as String),
    updatedAt: DateTime.parse(j['updatedAt'] as String),
    syncedAt: j['syncedAt'] != null
        ? DateTime.parse(j['syncedAt'] as String)
        : null,
  );
}

/// User profile + gamification
class UserProfile {
  UserProfile({
    this.id = 'local-user',
    this.name = 'Citizen',
    this.points = 0,
    this.badges = const [],
    this.language = 'en',
    this.wardId = 'ward-12',
  });

  final String id;
  final String name;
  int points;
  final List<String> badges;
  String language; // 'en' | 'hi'
  final String wardId;

  void addPoints(int p) => points += p;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'points': points,
    'badges': badges,
    'language': language,
    'wardId': wardId,
  };

  static UserProfile fromJson(Map<String, dynamic> j) => UserProfile(
    id: j['id'] as String? ?? 'local-user',
    name: j['name'] as String? ?? 'Citizen',
    points: j['points'] as int? ?? 0,
    badges: (j['badges'] as List?)?.map((e) => e as String).toList() ?? [],
    language: j['language'] as String? ?? 'en',
    wardId: j['wardId'] as String? ?? 'ward-12',
  );
}

/// Demo seed data
const demoLandmarks = [
  Landmark('City Hospital', 28.6145, 77.2095, 'hospital'),
  Landmark('Connaught Place Metro', 28.6315, 77.2167, 'signal'),
  Landmark('Modern School', 28.6250, 77.2100, 'school'),
  Landmark('Janpath Market', 28.6280, 77.2180, 'market'),
];

String generateTicketId() =>
    'FMS-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

/// Local asset image for a category (no external URLs).
String assetForCategory(Category c) => switch (c) {
  Category.pothole => 'assets/images/pothole.png',
  Category.garbage => 'assets/images/garbage.png',
  Category.waterLeakage => 'assets/images/water.png',
  Category.streetlight => 'assets/images/streetlight.png',
  Category.damagedRoad => 'assets/images/placeholder.png',
  Category.publicToilet => 'assets/images/placeholder.png',
  Category.strayAnimal => 'assets/images/placeholder.png',
  Category.other => 'assets/images/placeholder.png',
};

/// EN/HI strings in one map — no ARB, no intl package
const strings = {
  'en': {
    'app_title': 'FixMyStreet',
    'report_issue': 'Report Issue',
    'take_photo': 'Take Photo',
    'gallery': 'Gallery',
    'location': 'Location',
    'change_location': 'Change Location',
    'select_category': 'Select Category',
    'describe_optional': 'Describe the problem (optional)',
    'submit_report': 'Submit Report',
    'ticket_submitted': 'Report Submitted!',
    'ticket_id': 'Ticket ID',
    'send_whatsapp': 'Send to Officer on WhatsApp',
    'view_map': 'View on Map',
    'track_report': 'Track Report',
    'back_home': 'Back to Home',
    'my_reports': 'My Reports',
    'active': 'Active',
    'resolved': 'Resolved',
    'pending_sync': 'Pending Sync',
    'pending_count': 'Queued offline — will sync automatically',
    'profile': 'Profile',
    'points': 'Points',
    'badges': 'Civic Badges',
    'leaderboard': 'Ward Leaderboard',
    'language': 'Language',
    'switch_officer': 'Switch to Officer Mode',
    'reset_demo': 'Reset Demo Data',
    'confirm_issue': 'I confirm too (+5 pts)',
    'status_timeline': 'Resolution Timeline',
    'share_whatsapp': 'Share on WhatsApp',
    'call_officer': 'Call Ward Officer',
    'officer_dashboard': 'Ward 12 Console',
    'priority_queue': 'Priority Queue',
    'sla_breach': 'SLA BREACH',
    'assign_crew': 'Assign to Crew',
    'mark_progress': 'Mark In Progress',
    'upload_proof': 'Upload Resolution Photo',
    'mark_resolved': 'Mark Resolved',
    'before_after': 'Before & After Resolution Proof',
    'before': 'Before (Citizen)',
    'after': 'After (Officer)',
    'officer_mode': 'Officer Mode',
    'citizen_mode': 'Citizen Mode',
    'severity_critical': 'Critical',
    'severity_high': 'High',
    'severity_medium': 'Medium',
    'severity_low': 'Low',
  },
  'hi': {
    'app_title': 'फिक्स माय स्ट्रीट',
    'report_issue': 'समस्या दर्ज करें',
    'take_photo': 'फोटो लें',
    'gallery': 'गैलरी',
    'location': 'स्थान',
    'change_location': 'स्थान बदलें',
    'select_category': 'श्रेणी चुनें',
    'describe_optional': 'समस्या का वर्णन करें (वैकल्पिक)',
    'submit_report': 'रिपोर्ट जमा करें',
    'ticket_submitted': 'रिपोर्ट जमा हो गई!',
    'ticket_id': 'टिकट आईडी',
    'send_whatsapp': 'WhatsApp पर अधिकारी को भेजें',
    'view_map': 'मानचित्र पर देखें',
    'track_report': 'रिपोर्ट ट्रैक करें',
    'back_home': 'होम पर वापस जाएं',
    'my_reports': 'मेरी रिपोर्ट्स',
    'active': 'सक्रिय',
    'resolved': 'हल हो गई',
    'pending_sync': 'सिंक लंबित',
    'pending_count': 'ऑफ़लाइन कतारबद्ध — कनेक्ट होने पर सिंक होगा',
    'profile': 'प्रोफ़ाइल',
    'points': 'अंक',
    'badges': 'सिविक बैज',
    'leaderboard': 'वार्ड लीडरबोर्ड',
    'language': 'भाषा',
    'switch_officer': 'अधिकारी मोड पर स्विच करें',
    'reset_demo': 'डेमो डेटा रीसेट करें',
    'confirm_issue': 'मैं भी पुष्टि करता हूँ (+5 अंक)',
    'status_timeline': 'समाधान टाइमलाइन',
    'share_whatsapp': 'WhatsApp पर शेयर करें',
    'call_officer': 'वार्ड अधिकारी को कॉल करें',
    'officer_dashboard': 'वार्ड 12 कंसोल',
    'priority_queue': 'प्राथमिकता कतार',
    'sla_breach': 'SLA उल्लंघन',
    'assign_crew': 'कर्मी नियुक्त करें',
    'mark_progress': 'प्रगति में चिह्नित करें',
    'upload_proof': 'समाधान फोटो अपलोड करें',
    'mark_resolved': 'हल हुआ चिह्नित करें',
    'before_after': 'पहले और बाद का प्रमाण',
    'before': 'पहले (नागरिक)',
    'after': 'बाद में (अधिकारी)',
    'officer_mode': 'अधिकारी मोड',
    'citizen_mode': 'नागरिक मोड',
    'severity_critical': 'गंभीर',
    'severity_high': 'उच्च',
    'severity_medium': 'मध्यम',
    'severity_low': 'कम',
  },
};

String tr(String key, String lang) =>
    strings[lang]?[key] ?? strings['en']![key] ?? key;
