// Phase 2 tests: confirm-once, severity rules, sync backoff, officer gate
import 'package:flutter_test/flutter_test.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/location.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/data/models/ward.dart';
import 'package:fixmycity/data/repositories/sync_repository.dart';
import 'package:fixmycity/core/config.dart';

void main() {
  group('confirm-once (local guard, server enforces in prod)', () {
    test('markConfirmed idempotent', () {
      final p = UserProfile();
      expect(p.markConfirmed('FMS-1'), isTrue);
      expect(p.markConfirmed('FMS-1'), isFalse);
      expect(p.hasConfirmed('FMS-1'), isTrue);
      expect(p.hasConfirmed('FMS-2'), isFalse);
    });

    test('profile round-trips confirmations + role', () {
      final p = UserProfile(
        role: UserRole.officer,
        confirmedTicketIds: {'FMS-9'},
        officerWards: const ['KMC|Kathmandu|12'],
      );
      final restored = UserProfile.fromJson(p.toMap());
      expect(restored.isOfficer, isTrue);
      expect(restored.hasConfirmed('FMS-9'), isTrue);
      expect(restored.canOfficerWard('KMC|Kathmandu|12'), isTrue);
      expect(restored.canOfficerWard('Other|Ward|1'), isFalse);
    });

    test('citizen role cannot officer wards', () {
      final p = UserProfile();
      expect(p.isOfficer, isFalse);
      expect(p.canOfficerWard('KMC|Kathmandu|12'), isFalse);
    });
  });

  group('severity rules engine (deterministic, not AI)', () {
    IssueReport make({
      IssueCategory cat = IssueCategory.waste,
      int confirmations = 0,
      Duration age = Duration.zero,
      String? landmark,
    }) {
      final r = IssueReport(
        ticketId: 'FMS-T',
        category: cat,
        location: Location(latitude: 27.7, longitude: 85.3, landmark: landmark),
        confirmations: confirmations,
        createdAt: DateTime.now().subtract(age),
      );
      r.recomputeSeverity();
      return r;
    }

    test('base + landmark + confirmations caps', () {
      // waste 60 + landmark 15 + confirm 4*5=20 => 95 critical
      final r = make(confirmations: 4, landmark: 'School');
      expect(r.severityScore, 95);
      expect(r.severityLevel, SeverityLevel.critical);
    });

    test('confirmations capped at +20', () {
      final r = make(confirmations: 100);
      expect(r.severityScore, lessThanOrEqualTo(80)); // 60+20
    });

    test('waiting time boosts unresolved after 48h/72h', () {
      final fresh = make();
      final aged48 = make(age: const Duration(hours: 49));
      final aged73 = make(age: const Duration(hours: 73));
      expect(aged48.severityScore, greaterThan(fresh.severityScore));
      expect(aged73.severityScore, greaterThan(aged48.severityScore));
    });

    test('resolved does not gain waiting boost', () {
      final r = make(age: const Duration(hours: 100));
      // make() already applied boost while submitted (60+10+5=75).
      expect(r.severityScore, 75);
      r.status = ReportStatus.resolved;
      r.recomputeSeverity();
      // Resolved: no waiting boost -> back to base 60.
      expect(r.severityScore, 60);
    });
  });

  group('sync backoff', () {
    test('exponential capped at 16s', () {
      expect(SyncRepository.backoffFor(0), const Duration(seconds: 1));
      expect(SyncRepository.backoffFor(1), const Duration(seconds: 2));
      expect(SyncRepository.backoffFor(3), const Duration(seconds: 8));
      expect(SyncRepository.backoffFor(10), const Duration(seconds: 16));
    });
  });

  group('config', () {
    test('tile template defaults to OSM dev', () {
      expect(tileUrlTemplate, contains('tile.openstreetmap.org'));
    });

    test('demo mode true without firebase config', () {
      expect(hasFirebaseConfig, isFalse);
      expect(isDemoMode, isTrue);
    });
  });

  group('ward key', () {
    test('wardKey stable', () {
      final p = UserProfile();
      final w = Ward(
        province: 'Bagmati',
        district: 'Kathmandu',
        municipality: 'Kathmandu Metropolitan City',
        wardNumber: 12,
        latitude: 27.724,
        longitude: 85.318,
      );
      expect(p.wardKey(w), 'Kathmandu Metropolitan City|Kathmandu|12');
    });
  });
}
