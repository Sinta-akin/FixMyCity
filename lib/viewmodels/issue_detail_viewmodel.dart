// FixMyStreet — Issue Detail ViewModel
// ponytail: status transitions, upvotes, WhatsApp sharing

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';

class IssueDetailViewModel extends BaseViewModel {
  IssueDetailViewModel(this._issueRepository, this.ticketId);
  final IssueRepository _issueRepository;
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
      _hasConfirmed = false;
      notifyListeners();
    });
  }

  Future<void> confirmIssue() async {
    if (_issue == null) return;
    await _issueRepository.confirmIssue(ticketId);
    _hasConfirmed = true;
    await load();
    setSuccess('+1 confirmation added');
  }

  Future<void> transitionStatus(ReportStatus newStatus,
      {bool hasResolutionPhoto = false}) async {
    if (_issue == null) return;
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
    await runAsync(() async {
      _issue = _issue!.copyWith(resolutionPhotoPath: photoPath);
      await _issueRepository.transitionStatus(
        ticketId,
        ReportStatus.resolved,
        hasResolutionPhoto: true,
      );
      _hasAfterPhoto = true;
      await load();
      setSuccess('Resolution photo uploaded');
    });
  }

  void toggleAfterPhoto(bool value) {
    _hasAfterPhoto = value;
    notifyListeners();
  }

  Future<void> shareWhatsApp() async {
    if (_issue == null) return;
    final issue = _issue!;
    final msg = '''🚨 FixMyCity Ticket ${issue.ticketId}
Issue: ${issue.category.labelEn}
Severity: ${issue.severityLevel.labelEn}
Location: https://maps.google.com/?q=${issue.location.latitude},${issue.location.longitude}
Reported by: Citizen''';
    final uri = Uri.parse(
        'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(msg)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> callOfficer() async {
    final uri = Uri.parse('tel:$whatsappNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
