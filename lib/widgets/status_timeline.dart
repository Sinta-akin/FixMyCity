// FixMyStreet — Status Timeline
// ponytail: vertical timeline with connected nodes

import 'package:flutter/material.dart';
import 'package:fixmycity/core/utils/locale_format.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';

class StatusTimeline extends StatelessWidget {
  const StatusTimeline({
    super.key,
    required this.report,
    required this.l10n,
    this.format = LocaleFormat.gregorianLatin,
  });
  final IssueReport report;
  final AppLocalizations l10n;
  final LocaleFormat format;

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
          format: format,
        );
      }),
    );
  }

  List<_TimelineStep> _buildSteps(IssueReport r, AppLocalizations l) {
    return [
      _TimelineStep(
        ReportStatus.submitted,
        l.s('status_submitted'),
        r.createdAt,
        done: true,
      ),
      _TimelineStep(
        ReportStatus.verified,
        l.s('status_verified'),
        r.createdAt,
        done: r.status.index >= ReportStatus.verified.index,
      ),
      _TimelineStep(
        ReportStatus.assigned,
        l.s('status_assigned'),
        r.createdAt,
        done: r.status.index >= ReportStatus.assigned.index,
      ),
      _TimelineStep(
        ReportStatus.inProgress,
        l.s('status_in_progress'),
        r.updatedAt ?? r.createdAt,
        done: r.status.index >= ReportStatus.inProgress.index,
      ),
      _TimelineStep(
        ReportStatus.resolved,
        l.s('status_resolved'),
        r.updatedAt,
        done: r.status == ReportStatus.resolved,
      ),
    ];
  }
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
    required this.format,
  });
  final _TimelineStep step;
  final bool done;
  final bool current;
  final bool isLast;
  final LocaleFormat format;

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    final activeColor = step.status == ReportStatus.inProgress
        ? theme.ctaOrange
        : theme.systemBlue;
    final color = done || current ? activeColor : theme.surfaceContainerHigh;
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
                  color: done || current ? color : theme.surfaceContainerLow,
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
                  color: done || current
                      ? activeColor
                      : theme.surfaceContainerLow,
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
                            ? theme.darkBackground
                            : theme.systemGray,
                      ),
                    ),
                    if (current && step.status == ReportStatus.inProgress)
                      const SizedBox(width: 8),
                    if (current && step.status == ReportStatus.inProgress)
                      SizedBox(
                        width: 8,
                        height: 8,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.ctaOrange,
                        ),
                      ),
                  ],
                ),
                if (step.time != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      format.dateTime(step.time!),
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.onSurfaceVariant,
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
}
