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
  Future<String> uploadPhoto(String ticketId, File file) async {
    final ref = _storage.ref('issues/$ticketId/photo.jpg');
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  /// Create the remote issue doc. Idempotent: doc id = ticketId, set().
  /// Server-controlled fields (points/status) are NOT sent beyond defaults.
  Future<void> uploadIssue(IssueReport issue, {String? photoUrl}) async {
    final data = issue.toMap();
    data.remove('photo_path');
    data.remove('resolution_photo_path');
    data.remove('synced_at');
    data['photoUrl'] = photoUrl;
    data['category'] = issue.category.name;
    data['status'] = 'submitted';
    data['confirmations'] = 0;
    data['pointsAwarded'] = false;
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
      severityLevel: SeverityLevel.values.firstWhere(
        (e) => e.name == d['severity_level'],
        orElse: () => SeverityLevel.low,
      ),
      severityScore: (d['severity_score'] as num?)?.toInt() ?? 0,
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
