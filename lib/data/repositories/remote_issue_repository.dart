// FixMyStreet — Remote issue repository (Firestore + Storage).
// Used only when hasFirebaseConfig. Writes respect firestore.rules:
// create-only (status=submitted, confirmations=0), officer status
// updates via hasOnly([...]) fields, resolution photo required to resolve.

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/location.dart';

class RemoteIssueRepository {
  RemoteIssueRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _issues =>
      _firestore.collection('issues');

  /// Upload one local photo (already EXIF-stripped) and return its URL.
  /// Path must match storage.rules: reports/{uid}/{ticketId}/photo.jpg —
  /// the uid segment is what authorizes the write. The old
  /// `issues/{ticketId}/photo.jpg` path was denied by storage.rules
  /// (catch-all deny) in production.
  Future<String> uploadPhoto(String uid, String ticketId, File file) async {
    final ref = _storage.ref('reports/$uid/$ticketId/photo.jpg');
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  /// Create the remote issue doc. Idempotent: doc id = ticketId, set().
  /// Server-controlled fields (points/status/severity) are NOT sent beyond
  /// the zero defaults firestore.rules requires at create; severity is
  /// computed by the onIssueCreated Cloud Function. Remote field names are
  /// camelCase to match what functions read/write (severityScore,
  /// severityLevel, createdAt), with reporterUid == auth uid required by
  /// rules — omitting it made every prod create fail authorization.
  Future<void> uploadIssue(
    IssueReport issue, {
    required String reporterUid,
    String? photoUrl,
  }) async {
    final data = issue.toMap();
    data.remove('photo_path');
    data.remove('resolution_photo_path');
    data.remove('synced_at');
    data.remove('severity_level');
    data.remove('severity_score');
    data.remove('created_at');
    data['photoUrl'] = photoUrl;
    data['category'] = issue.category.name;
    data['status'] = 'submitted';
    data['confirmations'] = 0;
    data['pointsAwarded'] = false;
    data['severityScore'] = 0;
    data['severityLevel'] = 'low';
    data['reporterUid'] = reporterUid;
    data['createdAt'] = Timestamp.fromDate(issue.createdAt);
    if (issue.ward != null) {
      data['wardKey'] =
          '${issue.ward!.municipality}|${issue.ward!.district}|${issue.ward!.wardNumber}';
    }
    await _issues.doc(issue.ticketId).set(data, SetOptions(merge: true));
  }

  /// Officer status update. Rules allow only status/assignedCrew/
  /// resolutionPhotoUrl/updatedAt; resolve requires a photo URL.
  Future<void> updateStatus(
    String ticketId,
    ReportStatus status, {
    String? assignedCrew,
    String? resolutionPhotoUrl,
  }) async {
    if (status == ReportStatus.resolved && resolutionPhotoUrl == null) {
      throw StateError('Resolution photo required before resolving');
    }
    final payload = <String, dynamic>{
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (assignedCrew != null) payload['assignedCrew'] = assignedCrew;
    if (resolutionPhotoUrl != null) {
      payload['resolutionPhotoUrl'] = resolutionPhotoUrl;
    }
    await _issues.doc(ticketId).update(payload);
  }

  Stream<List<IssueReport>> watchIssues() {
    return _issues.orderBy('createdAt', descending: true).snapshots().map((
      snap,
    ) {
      return snap.docs
          .map((d) => IssueReportFirestoreX.fromFirestore(d.data(), d.id))
          .toList();
    });
  }
}

/// Firestore → model mapping (snake_case local keys → camelCase remote).
extension IssueReportFirestoreX on IssueReport {
  static IssueReport fromFirestore(Map<String, dynamic> d, String docId) {
    return IssueReport(
      ticketId: d['ticket_id'] as String? ?? docId,
      category: IssueCategory.values.firstWhere(
        (e) => e.name == d['category'],
        orElse: () => IssueCategory.other,
      ),
      location: locationFromMap(d['location']),
      description: d['description'] as String? ?? '',
      status: ReportStatus.values.firstWhere(
        (e) => e.name == d['status'],
        orElse: () => ReportStatus.submitted,
      ),
      // Functions write camelCase (severityLevel/severityScore); the
      // snake_case keys were local-only and always read as low/0 remotely.
      severityLevel: SeverityLevel.values.firstWhere(
        (e) => e.name == (d['severityLevel'] ?? d['severity_level']),
        orElse: () => SeverityLevel.low,
      ),
      severityScore:
          ((d['severityScore'] ?? d['severity_score']) as num?)?.toInt() ?? 0,
      confirmations: (d['confirmations'] as num?)?.toInt() ?? 0,
      photoPath: d['photoUrl'] as String?,
      resolutionPhotoPath: d['resolutionPhotoUrl'] as String?,
      createdAt: _toDate(d['createdAt']) ?? DateTime.now(),
      updatedAt: _toDate(d['updatedAt']),
    );
  }

  static DateTime? _toDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }
}
