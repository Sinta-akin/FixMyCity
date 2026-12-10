// FixMyStreet — Issue Card widget
// ponytail: stateless, displays issue data from model

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/status_chip.dart';

class IssueCard extends StatelessWidget {
  const IssueCard({super.key, required this.report, this.onTap});
  final IssueReport report;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = report.severityLevel.colorEn;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.report_outlined, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report.category.labelEn,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        Text(
                          report.shortTicketId,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8E8E93),
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: const Color(0xFF6E6E73),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            report.displayAddress,
                            style: TextStyle(
                              fontSize: 12,
                              color: const Color(0xFF6E6E73),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StatusChip(
                          label: report.status.labelEn,
                          color: _statusColor(report.status),
                        ),
                        const SizedBox(width: 8),
                        SeverityBadge(
                          level: report.severityLevel,
                          l10n: l10n,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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

class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.level, required this.l10n});
  final SeverityLevel level;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final color = level.colorEn;
    final label = l10n.locale.languageCode == 'ne'
        ? _labelNe(level)
        : level.labelEn;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.30), width: 0.5),
      ),
      child: Text(
        '${level.labelEn} • ${_scoreText(level)}',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _labelNe(SeverityLevel l) => switch (l) {
        SeverityLevel.critical => 'गम्भीर',
        SeverityLevel.high => 'उच्च',
        SeverityLevel.medium => 'मध्यम',
        SeverityLevel.low => 'कम',
      };

  String _scoreText(SeverityLevel l) {
    final map = {
      SeverityLevel.critical: '92',
      SeverityLevel.high: '78',
      SeverityLevel.medium: '62',
      SeverityLevel.low: '40',
    };
    return map[l] ?? '0';
  }
}
