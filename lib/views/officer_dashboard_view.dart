// FixMyStreet — Officer Dashboard View
// ponytail: officer-facing dashboard with stats and priority queue

import 'package:flutter/material.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';
import 'package:fixmycity/viewmodels/officer_dashboard_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/issue_card.dart';
import 'package:fixmycity/widgets/empty_state.dart';
import 'package:go_router/go_router.dart';

class OfficerDashboardView extends StatefulWidget {
  const OfficerDashboardView({super.key});

  @override
  State<OfficerDashboardView> createState() => _OfficerDashboardViewState();
}

class _OfficerDashboardViewState extends State<OfficerDashboardView> {
  late final OfficerDashboardViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = OfficerDashboardViewModel(
      AppDI.instance.issueRepository,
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
    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.darkBackground,
        title: Row(
          children: [
            Text(
              'Ward 12 Console',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.25,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.ctaOrange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Officer Mode',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        // No client role switch: officer role comes from the server
        // claim only. Tapping a queue item opens issue detail, where
        // assign / in-progress / resolve actions live.
      ),
      body: RefreshIndicator(
        onRefresh: _vm.refresh,
        color: theme.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          children: [
            // Stats row - 4 cards
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: l10n.s('total_received'),
                    value: _vm.localeFormat.number(_vm.totalCount),
                    icon: Icons.assignment,
                    color: theme.systemBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: l10n.s('resolved'),
                    value: '${_vm.localeFormat.number(_vm.resolvedPercent)}%',
                    icon: Icons.check_circle,
                    color: theme.severityLow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: l10n.s('avg_fix_time'),
                    value:
                        '${_vm.localeFormat.number(_vm.avgResolutionHours.round())} ${l10n.s('hrs')}',
                    icon: Icons.access_time,
                    color: theme.systemBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: l10n.s('sla_breach'),
                    value: _vm.localeFormat.number(_vm.slaBreachCount),
                    icon: Icons.warning,
                    color: theme.systemRed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Priority Queue header
            Row(
              children: [
                Text(
                  l10n.s('priority_queue'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: theme.darkBackground,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_vm.localeFormat.number(_vm.prioritizedIssueCount)} ${l10n.s('open_issues')}',
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.materialGrey600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_vm.prioritizedIssues.isEmpty)
              EmptyState(
                icon: Icons.check_circle,
                title: l10n.s('no_active_issues'),
                subtitle: l10n.s('all_issues_resolved'),
              )
            else
              ..._vm.prioritizedIssues.map(
                (r) => IssueCard(
                  report: r,
                  onTap: () => context.push('/issue/${r.ticketId}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: theme.darkBackground,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: theme.materialGrey600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
