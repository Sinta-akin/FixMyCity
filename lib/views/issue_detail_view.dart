// FixMyStreet — Issue Detail View
// ponytail: status timeline, upvote, WhatsApp share, officer actions

import 'package:flutter/material.dart';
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
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D0D0F),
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
                      color: _statusColor(issue.status),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  issue.displayAddress,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6E6E73),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  issue.description,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF0D0D0F),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${issue.confirmations} ${l10n.s('confirm_issue').split('(')[0].trim()}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6E6E73),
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
                StatusTimeline(report: issue, l10n: l10n),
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

  Color _statusColor(ReportStatus s) => switch (s) {
    ReportStatus.submitted => const Color(0xFF8E8E93),
    ReportStatus.verified => const Color(0xFF007AFF),
    ReportStatus.assigned => const Color(0xFF007AFF),
    ReportStatus.inProgress => const Color(0xFFFF9F0A),
    ReportStatus.resolved => const Color(0xFF34C759),
  };
}
