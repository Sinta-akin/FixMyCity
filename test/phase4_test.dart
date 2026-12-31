// Phase 4 tests: model round-trips, enum labels, ward/location/profile,
// severity + ticket services, remote Firestore mapping + resolve gate.
import 'package:flutter_test/flutter_test.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/location.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/data/models/ward.dart';
import 'package:fixmycity/data/repositories/remote_issue_repository.dart'
    show IssueReportFirestoreX;
import 'package:fixmycity/services/severity_service.dart';
import 'package:fixmycity/services/ticket_service.dart';

void main() {
  group('IssueCategory labels and scores', () {
    test('every category has en/ne labels, score, asset', () {
      for (final c in IssueCategory.values) {
        expect(c.labelEn, isNotEmpty, reason: c.name);
        expect(c.labelNe, isNotEmpty, reason: c.name);
        expect(c.baseSeverityScore, inInclusiveRange(0, 100));
        expect(c.assetName, startsWith('assets/images/'));
      }
      expect(IssueCategory.roadFootpath.labelEn, 'Road & Footpath');
      expect(IssueCategory.water.baseSeverityScore, 75);
      expect(IssueCategory.other.baseSeverityScore, 40);
    });
  });

  group('ReportStatus and SeverityLevel labels', () {
    test('status labels en/ne for all values', () {
      for (final s in ReportStatus.values) {
        expect(s.labelEn, isNotEmpty);
        expect(s.labelNe, isNotEmpty);
      }
      expect(ReportStatus.inProgress.labelEn, 'In Progress');
    });

    test('severity labels and distinct colors', () {
      final colors = <int>{};
      for (final l in SeverityLevel.values) {
        expect(l.labelEn, isNotEmpty);
        expect(l.labelNe, isNotEmpty);
        colors.add(l.colorEn.toARGB32());
      }
      expect(colors.length, SeverityLevel.values.length);
    });
  });

  group('IssueReport round-trip', () {
    IssueReport sample() => IssueReport(
      ticketId: 'FMS-9001',
      category: IssueCategory.water,
      location: const Location(
        latitude: 27.71,
        longitude: 85.32,
        address: 'Kathmandu',
        landmark: 'School',
        accuracy: 12.5,
      ),
      description: 'Burst pipe',
      status: ReportStatus.assigned,
      severityLevel: SeverityLevel.high,
      severityScore: 70,
      confirmations: 3,
      photoPath: '/tmp/a.jpg',
      resolutionPhotoPath: '/tmp/b.jpg',
      createdAt: DateTime.utc(2026, 1, 2, 3, 4, 5),
      updatedAt: DateTime.utc(2026, 1, 3),
      syncedAt: DateTime.utc(2026, 1, 4),
      ward: const Ward(
        province: 'Bagmati',
        district: 'Kathmandu',
        municipality: 'Kathmandu Metropolitan',
        wardNumber: 12,
        latitude: 27.71,
        longitude: 85.32,
        contactPhone: '+977-1-000000',
        contactEmail: 'ward@example.np',
      ),
    );

    test('toMap/fromMap round-trip preserves fields', () {
      final r = sample();
      final back = r.fromMap(r.toMap());
      expect(back.ticketId, r.ticketId);
      expect(back.category, r.category);
      expect(back.location.latitude, r.location.latitude);
      expect(back.location.landmark, 'School');
      expect(back.description, 'Burst pipe');
      expect(back.status, ReportStatus.assigned);
      expect(back.severityLevel, SeverityLevel.high);
      expect(back.confirmations, 3);
      expect(back.photoPath, '/tmp/a.jpg');
      expect(back.resolutionPhotoPath, '/tmp/b.jpg');
      expect(back.createdAt, r.createdAt);
      expect(back.ward?.wardNumber, 12);
      expect(back.toMap(), r.toMap());
    });

    test('fromJson tolerates missing/unknown fields', () {
      final r = IssueReport.fromJson({'ticket_id': 'FMS-1'});
      expect(r.category, IssueCategory.other);
      expect(r.status, ReportStatus.submitted);
      expect(r.severityLevel, SeverityLevel.low);
      expect(r.location.address, 'Unknown');
    });

    test('copyWith, equality by ticketId, short id, pending sync', () {
      final r = sample();
      final c = r.copyWith(status: ReportStatus.inProgress, confirmations: 9);
      expect(c.status, ReportStatus.inProgress);
      expect(c.confirmations, 9);
      expect(c.ticketId, r.ticketId);
      expect(c == r, isTrue);
      expect(c.hashCode, r.hashCode);
      expect(r.shortTicketId, '9001');
      expect(r.isPendingSync, isFalse);
      expect(
        r.copyWith(syncedAt: null).isPendingSync,
        isFalse,
      ); // null keeps old
      final pending = IssueReport(
        ticketId: 'FMS-2',
        category: IssueCategory.other,
        location: const Location(latitude: 0, longitude: 0),
        createdAt: DateTime.now(),
      );
      expect(pending.isPendingSync, isTrue);
    });

    test('displayAddress joins landmark and ward', () {
      final r = sample();
      expect(r.displayAddress, contains('School'));
      expect(r.displayAddress, contains('12'));
      final bare = IssueReport(
        ticketId: 'FMS-3',
        category: IssueCategory.other,
        location: const Location(
          latitude: 1.5,
          longitude: 2.5,
          address: 'Only',
        ),
        createdAt: DateTime.now(),
      );
      expect(bare.displayAddress, 'Only');
    });

    test('recomputeSeverity: clamp, landmark, confirm cap, waiting', () {
      final old = IssueReport(
        ticketId: 'FMS-4',
        category: IssueCategory.roadFootpath,
        location: const Location(latitude: 0, longitude: 0, landmark: 'Market'),
        confirmations: 100,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      );
      old.recomputeSeverity();
      expect(old.severityScore, 100); // 80+15+20+15 clamped
      expect(old.severityLevel, SeverityLevel.critical);
      final fresh = IssueReport(
        ticketId: 'FMS-5',
        category: IssueCategory.other,
        location: const Location(latitude: 0, longitude: 0),
        status: ReportStatus.resolved,
        createdAt: DateTime.now().subtract(const Duration(days: 9)),
      );
      fresh.recomputeSeverity();
      expect(fresh.severityScore, 40); // resolved: no waiting bonus
      expect(fresh.severityLevel, SeverityLevel.medium);
    });
  });

  group('StatusUpdate round-trip', () {
    test('toMap/fromMap and fromJson', () {
      final u = StatusUpdate(
        issueTicketId: 'FMS-9',
        status: ReportStatus.inProgress,
        note: 'Crew on site',
        photoPath: '/tmp/x.jpg',
        createdAt: DateTime.utc(2026, 2, 2),
      );
      final back = u.fromMap(u.toMap());
      expect(back.issueTicketId, 'FMS-9');
      expect(back.status, ReportStatus.inProgress);
      expect(back.note, 'Crew on site');
      final j = StatusUpdate.fromJson(u.toMap());
      expect(j.photoPath, '/tmp/x.jpg');
      expect(
        StatusUpdate.fromJson({'issue_ticket_id': 'FMS-0'}).status,
        ReportStatus.submitted,
      );
    });
  });

  group('Location', () {
    test('round-trip, copyWith, equality, locationFromMap fallbacks', () {
      const loc = Location(
        latitude: 27.7,
        longitude: 85.3,
        address: 'A',
        landmark: 'L',
        accuracy: 5,
      );
      final back = Location.fromJson(loc.toMap());
      expect(back, loc);
      expect(back.copyWith(address: 'B').address, 'B');
      expect(back.copyWith().latitude, 27.7);
      expect(locationFromMap(null).address, 'Unknown');
      expect(locationFromMap('x').address, 'Unknown');
      expect(locationFromMap(loc.toMap()).latitude, 27.7);
      expect(
        locationFromMap(<dynamic, dynamic>{
          'latitude': 1,
          'longitude': 2,
        }).latitude,
        1.0,
      );
    });
  });

  group('Ward', () {
    test('round-trip, copyWith, equality, municipality types', () {
      const w = Ward(
        province: 'Bagmati',
        district: 'Kathmandu',
        municipality: 'KMC',
        wardNumber: 12,
        latitude: 27.7,
        longitude: 85.3,
      );
      final back = Ward.fromJson(w.toMap());
      expect(back, w);
      expect(back.copyWith(wardNumber: 13).wardNumber, 13);
      expect(back == w.copyWith(wardNumber: 99), isFalse);
      expect(MunicipalityType.values.length, 4);
    });
  });

  group('UserProfile', () {
    test('round-trip preserves role, badges, confirmed set, flags', () {
      final p = UserProfile(
        id: 'u1',
        name: 'Sita',
        points: 42,
        badges: const ['first_report'],
        language: 'ne',
        isDarkMode: true,
        role: UserRole.officer,
        confirmedTicketIds: const {'FMS-1'},
        useNepaliNumerals: true,
        useBsDates: true,
        flagSecure: true,
        officerWards: const ['KMC|Kathmandu|12'],
      );
      final back = UserProfile.fromJson(p.toMap());
      expect(back.points, 42);
      expect(back.role, UserRole.officer);
      expect(back.isOfficer, isTrue);
      expect(back.badges, ['first_report']);
      expect(back.confirmedTicketIds, {'FMS-1'});
      expect(back.useNepaliNumerals, isTrue);
      expect(back.useBsDates, isTrue);
      expect(back.flagSecure, isTrue);
      expect(back.displayLanguage, 'नेपाली');
      expect(back.toMap()['language'], 'ne');
    });

    test('confirm-once, points, badges, ward access, equality', () {
      final p = UserProfile();
      expect(p.markConfirmed('FMS-1'), isTrue);
      expect(p.markConfirmed('FMS-1'), isFalse);
      expect(p.hasConfirmed('FMS-1'), isTrue);
      p.addPoints(10);
      expect(p.points, 10);
      p.addBadge('verifier');
      p.addBadge('verifier');
      expect(p.hasBadge('verifier'), isTrue);
      expect(p.badges.length, 1);
      expect(p.canOfficerWard('any'), isFalse); // citizen
      final officer = UserProfile(role: UserRole.officer);
      expect(officer.canOfficerWard('any'), isTrue); // empty = all wards
      final scoped = UserProfile(
        role: UserRole.officer,
        officerWards: const ['KMC|Kathmandu|12'],
      );
      expect(scoped.canOfficerWard('KMC|Kathmandu|12'), isTrue);
      expect(scoped.canOfficerWard('KMC|Kathmandu|13'), isFalse);
      expect(p.copyWith(points: 99).points, 99);
      expect(p == UserProfile(id: 'local-user'), isTrue);
    });
  });

  group('Services', () {
    test('SeverityService thresholds and caps', () {
      const svc = SeverityService();
      expect(svc.computeScore(category: IssueCategory.waste), 60);
      expect(
        svc.computeScore(
          category: IssueCategory.waste,
          hasLandmark: true,
          confirmations: 10,
        ),
        95,
      );
      expect(svc.computeLevel(80), SeverityLevel.critical);
      expect(svc.computeLevel(60), SeverityLevel.high);
      expect(svc.computeLevel(40), SeverityLevel.medium);
      expect(svc.computeLevel(39), SeverityLevel.low);
      final r = IssueReport(
        ticketId: 'FMS-7',
        category: IssueCategory.electricity,
        location: const Location(latitude: 0, longitude: 0, landmark: 'Pole'),
        createdAt: DateTime.now(),
      );
      expect(svc.computeSeverity(r), SeverityLevel.critical); // 65+15=80
    });

    test('TicketService format', () {
      final id = const TicketService().generateTicketId();
      expect(id, matches(RegExp(r'^FMS-\d{4}$')));
    });
  });

  group('Remote Firestore mapping', () {
    test('fromFirestore maps remote keys and defaults', () {
      final r = IssueReportFirestoreX.fromFirestore({
        'category': 'waste',
        'status': 'inProgress',
        'severity_level': 'high',
        'severity_score': 66,
        'confirmations': 4,
        'photoUrl': 'https://x/before.jpg',
        'resolutionPhotoUrl': 'https://x/after.jpg',
        'description': 'Overflowing bin',
        'location': {'latitude': 27.7, 'longitude': 85.3, 'address': 'Thamel'},
        'createdAt': '2026-01-01T00:00:00.000Z',
      }, 'FMS-77');
      expect(r.ticketId, 'FMS-77'); // doc id fallback
      expect(r.category, IssueCategory.waste);
      expect(r.status, ReportStatus.inProgress);
      expect(r.severityScore, 66);
      expect(r.photoPath, contains('before.jpg'));
      expect(r.resolutionPhotoPath, contains('after.jpg'));
      expect(r.createdAt.year, 2026);
      expect(locationFromMap(null).latitude, 0);
    });

    test('resolve gate is enforced in canTransition (client mirror)', () {
      expect(
        IssueReport.canTransition(
          ReportStatus.inProgress,
          ReportStatus.resolved,
          hasResolutionPhoto: false,
        ),
        isFalse,
      );
      expect(
        IssueReport.canTransition(
          ReportStatus.inProgress,
          ReportStatus.resolved,
          hasResolutionPhoto: true,
        ),
        isTrue,
      );
    });
  });
}
