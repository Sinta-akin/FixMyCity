// FixMyStreet — Severity Service
// ponytail: pure Dart, deterministic severity scoring

import 'package:fixmycity/data/models/issue_report.dart';

class SeverityService {
  const SeverityService();

  int computeScore({
    required IssueCategory category,
    bool hasLandmark = false,
    int confirmations = 0,
    bool hasPhoto = false,
  }) {
    int score = category.baseSeverityScore;
    if (hasLandmark) score += 15;
    score += (confirmations * 5).clamp(0, 20);
    return score.clamp(0, 100);
  }

  SeverityLevel computeLevel(int score) {
    if (score >= 80) return SeverityLevel.critical;
    if (score >= 60) return SeverityLevel.high;
    if (score >= 40) return SeverityLevel.medium;
    return SeverityLevel.low;
  }

  SeverityLevel computeSeverity(IssueReport report) {
    final score = computeScore(
      category: report.category,
      hasLandmark:
          report.location.landmark != null &&
          report.location.landmark!.isNotEmpty,
      confirmations: report.confirmations,
      hasPhoto: report.photoPath != null,
    );
    return computeLevel(score);
  }
}
