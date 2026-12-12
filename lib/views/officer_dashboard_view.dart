// FixMyStreet — Officer Dashboard View
// ponytail: officer-facing dashboard with stats and priority queue

import 'package:flutter/material.dart';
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
    _vm = OfficerDashboardViewModel(AppDI.instance.issueRepository);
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
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D0D0F),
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
                color: const Color(0xFFFF6B35),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz, size: 20),
            onPressed: () => Navigator.pop(context),
            tooltip: l10n.s('switch_to_citizen'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _vm.refresh,
        color: const Color(0xFF137547),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          children: [
            // Stats row - 4 cards
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: l10n.s('total_received'),
                    value: '${_vm.totalCount}',
                    icon: Icons.assignment,
                    color: const Color(0xFF007AFF),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: l10n.s('resolved'),
                    value: '${_vm.resolvedPercent}%',
                    icon: Icons.check_circle,
                    color: const Color(0xFF43A047),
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
                    value: '${_vm.avgResolutionHours} hrs',
                    icon: Icons.access_time,
                    color: const Color(0xFF007AFF),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: l10n.s('sla_breach'),
                    value: '${_vm.slaBreachCount}',
                    icon: Icons.warning,
                    color: const Color(0xFFFF3B30),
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
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D0D0F),
                  ),
                ),
                const Spacer(),
                Text(
                  '${_vm.prioritizedIssueCount} ${l10n.s('open_issues')}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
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
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D0D0F),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
