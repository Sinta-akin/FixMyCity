// FixMyStreet — Status Timeline
// ponytail: vertical timeline with connected nodes

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';

class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.report, required this.l10n});
  final IssueReport report;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps(report, l10n);
    final currentIdx = steps.indexWhere((s) => s.status == report.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length, (i) {
        final step = steps[i];
        final done = i < currentIdx;
        final current = i == currentIdx;
        return _TimelineItem(
          step: step,
          done: done,
          current: current,
          isLast: i == steps.length - 1,
        );
      }),
    );
  }

  List<_TimelineStep> _buildSteps(IssueReport r, AppLocalizations l) {
    final label = l.locale.languageCode == 'ne'
        ? _neLabel(r.status)
        : r.status.labelEn;
    return [
      _TimelineStep(ReportStatus.submitted, l.s('status_submitted'), r.createdAt, done: true),
      _TimelineStep(ReportStatus.verified, l.s('status_verified'), r.createdAt, done: r.status.index >= ReportStatus.verified.index),
      _TimelineStep(ReportStatus.assigned, l.s('status_assigned'), r.createdAt, done: r.status.index >= ReportStatus.assigned.index),
      _TimelineStep(ReportStatus.inProgress, l.s('status_in_progress'), r.updatedAt ?? r.createdAt, done: r.status.index >= ReportStatus.inProgress.index),
      _TimelineStep(ReportStatus.resolved, l.s('status_resolved'), r.updatedAt, done: r.status == ReportStatus.resolved),
    ];
  }

  String _neLabel(ReportStatus s) => switch (s) {
        ReportStatus.submitted => 'बुझाइएको',
        ReportStatus.verified => 'प्रमाणित',
        ReportStatus.assigned => 'नियुक्त',
        ReportStatus.inProgress => 'कार्यरत',
        ReportStatus.resolved => 'समाधान भएको',
      };
}

class _TimelineStep {
  final ReportStatus status;
  final String label;
  final DateTime? time;
  final bool done;
  _TimelineStep(this.status, this.label, this.time, {this.done = false});
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.step,
    required this.done,
    required this.current,
    required this.isLast,
  });
  final _TimelineStep step;
  final bool done;
  final bool current;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final activeColor = step.status == ReportStatus.inProgress
        ? const Color(0xFFFF9F0A)
        : const Color(0xFF007AFF);
    final color = done || current ? activeColor : const Color(0xFFE5E5EA);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: done || current ? color : const Color(0xFFF2F2F7),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Center(
                  child: Icon(
                    done ? Icons.check : _iconFor(step.status),
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 40,
                  color: done || current ? activeColor : const Color(0xFFF2F2F7),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      step.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: done || current
                            ? const Color(0xFF0D0D0F)
                            : const Color(0xFF8E8E93),
                      ),
                    ),
                    if (current && step.status == ReportStatus.inProgress)
                      const SizedBox(width: 8),
                    if (current && step.status == ReportStatus.inProgress)
                      const SizedBox(
                        width: 8,
                        height: 8,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFFF9F0A),
                        ),
                      ),
                  ],
                ),
                if (step.time != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      _formatTime(step.time!),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6E6E73),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(ReportStatus s) => switch (s) {
        ReportStatus.submitted => Icons.send,
        ReportStatus.verified => Icons.verified,
        ReportStatus.assigned => Icons.assignment_ind,
        ReportStatus.inProgress => Icons.engineering,
        ReportStatus.resolved => Icons.check_circle,
      };

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month}/${dt.year} $h:$m';
  }
}
