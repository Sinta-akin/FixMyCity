// FixMyStreet — Issue Detail ViewModel
// ponytail: status transitions, upvotes, WhatsApp sharing

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:fixmycity/core/utils/locale_format.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/auth_repository.dart';

class IssueDetailViewModel extends BaseViewModel {
  IssueDetailViewModel(
    this._issueRepository,
    this.ticketId,
    this._authRepository,
  );
  final IssueRepository _issueRepository;
  final AuthRepository _authRepository;
  final String ticketId;

  IssueReport? _issue;
  bool _hasAfterPhoto = false;
  bool _hasConfirmed = false;

  IssueReport? get issue => _issue;
  bool get hasAfterPhoto => _hasAfterPhoto;
  bool get hasConfirmed => _hasConfirmed;
  String get whatsappNumber {
    const defined = String.fromEnvironment('WHATSAPP_NUMBER');
    return defined;
  }

  Future<void> load() async {
    await runAsync(() async {
      _issue = _issueRepository.getIssue(ticketId);
      _hasConfirmed = _issueRepository.hasUserConfirmed(ticketId);
      notifyListeners();
    });
  }

  Future<void> confirmIssue() async {
    if (_issue == null || _hasConfirmed) return;
    final ok = await _issueRepository.confirmIssue(ticketId);
    if (ok) {
      _hasConfirmed = true;
      await load();
      setSuccess('+1 confirmation added');
    }
  }

  bool get isOfficer => _authRepository.getProfile().isOfficer;

  LocaleFormat get localeFormat {
    final p = _authRepository.getProfile();
    return LocaleFormat(
      useNepaliNumerals: p.useNepaliNumerals,
      useBsDates: p.useBsDates,
    );
  }

  Future<void> transitionStatus(
    ReportStatus newStatus, {
    bool hasResolutionPhoto = false,
  }) async {
    if (_issue == null) return;
    if (!isOfficer) {
      setError('Officer role required');
      return;
    }
    await _issueRepository.transitionStatus(
      ticketId,
      newStatus,
      hasResolutionPhoto: hasResolutionPhoto,
    );
    await load();
    setSuccess('Status updated');
  }

  Future<void> uploadResolutionPhoto(String photoPath) async {
    if (_issue == null) return;
    if (!isOfficer) {
      setError('Officer role required');
      return;
    }
    if (photoPath.isEmpty) {
      setError('resolution_photo_required');
      return;
    }
    await runAsync(() async {
      // Persist photo via repository, then resolve (blocked without photo).
      final ok = await _issueRepository.resolveWithPhoto(ticketId, photoPath);
      if (!ok) {
        setError('resolution_photo_required');
        return;
      }
      _hasAfterPhoto = true;
      await load();
      setSuccess('Resolution photo uploaded');
    });
  }

  /// Officer: assign crew (Verified → Assigned).
  Future<bool> assignCrew(String crew) async {
    if (!isOfficer || _issue == null) {
      setError('Officer role required');
      return false;
    }
    final ok = await _issueRepository.assignCrew(ticketId, crew);
    if (ok) await load();
    return ok;
  }

  /// Officer: mark in progress (Assigned → In Progress).
  Future<bool> markInProgress() async {
    if (!isOfficer || _issue == null) {
      setError('Officer role required');
      return false;
    }
    final ok = await _issueRepository.markInProgress(ticketId);
    if (ok) await load();
    return ok;
  }

  void toggleAfterPhoto(bool value) {
    _hasAfterPhoto = value;
    notifyListeners();
  }

  Future<void> shareWhatsApp() async {
    if (_issue == null) return;
    final issue = _issue!;
    final msg =
        '''🚨 FixMyCity Ticket ${issue.ticketId}
Issue: ${issue.category.labelEn}
Severity: ${issue.severityLevel.labelEn}
Location: https://maps.google.com/?q=${issue.location.latitude},${issue.location.longitude}
Reported by: Citizen''';
    if (whatsappNumber.isEmpty) {
      setError('WhatsApp number not configured for this ward');
      return;
    }
    final uri = Uri.parse(
      'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(msg)}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> callOfficer() async {
    final uri = Uri.parse('tel:$whatsappNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
