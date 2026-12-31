// FixMyStreet — Issue Detail View
// ponytail: status timeline, confirm, WhatsApp share, officer actions
// (assign crew / in-progress / resolve-with-photo). Officer actions only
// render when the server claim role is officer (profile.isOfficer).

import 'package:flutter/material.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fixmycity/viewmodels/issue_detail_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/status_timeline.dart';
import 'package:fixmycity/widgets/status_chip.dart';
import 'package:fixmycity/widgets/outline_button.dart';

class IssueDetailView extends StatefulWidget {
  const IssueDetailView({super.key, required this.ticketId});
  final String ticketId;

  @override
  State<IssueDetailView> createState() => _IssueDetailViewState();
}

class _IssueDetailViewState extends State<IssueDetailView> {
  late final IssueDetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = IssueDetailViewModel(
      AppDI.instance.issueRepository,
      widget.ticketId,
      AppDI.instance.authRepository,
    );
    _vm.addListener(() => setState(() {}));
    _vm.load();
  }

  @override
  void dispose() {
    _vm.removeListener(() => setState(() {}));
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    final l10n = AppLocalizations.of(context);
    final issue = _vm.issue;
    if (issue == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final color = issue.severityLevel.colorEn;

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.darkBackground,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          issue.shortTicketId,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
          ),
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              issue.severityLevel.labelEn,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        children: [
          // Photo
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              issue.category.assetName,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        issue.category.labelEn,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    StatusChip(
                      label: issue.status.labelEn,
                      color: _statusColor(issue.status, theme),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  issue.displayAddress,
                  style: TextStyle(fontSize: 14, color: theme.labelSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  issue.description,
                  style: TextStyle(
                    fontSize: 15,
                    color: theme.darkBackground,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${_vm.localeFormat.number(issue.confirmations)} ${l10n.s('confirm_issue').split('(')[0].trim()}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.labelSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlineButton(
                    label: _vm.hasConfirmed
                        ? l10n.s('confirm_issue')
                        : l10n.s('confirm_issue'),
                    onPressed: () {
                      if (!_vm.hasConfirmed) {
                        _vm.confirmIssue();
                      }
                    },
                    enabled: !_vm.hasConfirmed,
                  ),
                ),
                const SizedBox(height: 24),
                StatusTimeline(
                  report: issue,
                  l10n: l10n,
                  format: _vm.localeFormat,
                ),
                if (_vm.isOfficer) ...[
                  const SizedBox(height: 24),
                  Text(
                    l10n.s('officer_mode'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: theme.darkBackground,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Assign crew (Verified → Assigned)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: issue.status == ReportStatus.verified
                          ? () => _promptCrew(context, l10n)
                          : null,
                      child: Text(l10n.s('assign_crew')),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Mark in progress (Assigned → In Progress)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: issue.status == ReportStatus.assigned
                          ? () => _vm.markInProgress()
                          : null,
                      child: Text(l10n.s('mark_progress')),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Upload resolution photo (In Progress → Resolved).
                  // Disabled until a photo is picked; resolve blocked server-side too.
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          issue.status == ReportStatus.inProgress ||
                              issue.status == ReportStatus.assigned
                          ? () => _pickResolutionPhoto(context, l10n)
                          : null,
                      icon: const Icon(Icons.photo_camera),
                      label: Text(l10n.s('upload_proof')),
                    ),
                  ),
                  if (issue.resolutionPhotoPath != null &&
                      issue.resolutionPhotoPath!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: issue.resolutionPhotoPath!.startsWith('assets/')
                          ? Image.asset(
                              issue.resolutionPhotoPath!,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Image.network(
                              issue.resolutionPhotoPath!,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox(height: 140),
                            ),
                    ),
                  ],
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlineButton(
                        label: l10n.s('share_whatsapp'),
                        onPressed: () => _vm.shareWhatsApp(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlineButton(
                        label: l10n.s('call_officer'),
                        onPressed: () => _vm.callOfficer(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _promptCrew(BuildContext context, AppLocalizations l10n) async {
    final controller = TextEditingController();
    final crew = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.s('assign_crew')),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: l10n.s('crew_name_hint')),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.s('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.s('assign_crew')),
          ),
        ],
      ),
    );
    if (crew != null && crew.isNotEmpty && context.mounted) {
      await _vm.assignCrew(crew);
    }
  }

  Future<void> _pickResolutionPhoto(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null || !context.mounted) return;
    await _vm.uploadResolutionPhoto(file.path);
  }

  Color _statusColor(ReportStatus s, FixMyCityThemeExtension theme) =>
      switch (s) {
        ReportStatus.submitted => theme.systemGray,
        ReportStatus.verified => theme.systemBlue,
        ReportStatus.assigned => theme.systemBlue,
        ReportStatus.inProgress => theme.systemOrange,
        ReportStatus.resolved => theme.systemGreen,
      };
}
