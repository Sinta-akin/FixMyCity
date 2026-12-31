// FixMyStreet — My Reports View
// ponytail: tabbed list (Active / Resolved / Pending Sync)

import 'package:flutter/material.dart';
import 'package:fixmycity/viewmodels/feed_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/issue_card.dart';
import 'package:fixmycity/widgets/empty_state.dart';
import 'package:go_router/go_router.dart';

class MyReportsView extends StatefulWidget {
  const MyReportsView({super.key});

  @override
  State<MyReportsView> createState() => _MyReportsViewState();
}

class _MyReportsViewState extends State<MyReportsView>
    with SingleTickerProviderStateMixin {
  late final FeedViewModel _vm;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _vm = FeedViewModel(
      AppDI.instance.issueRepository,
      AppDI.instance.authRepository,
    );
    _vm.addListener(() => setState(() {}));
    _tabController = TabController(length: 3, vsync: this);
    _vm.load();
  }

  @override
  void dispose() {
    _vm.removeListener(() => setState(() {}));
    _vm.dispose();
    _tabController.dispose();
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
        title: Text(
          l10n.s('my_reports'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/report'),
            icon: const Icon(Icons.add),
            color: const Color(0xFF007AFF),
          ),
        ],
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF007AFF),
            unselectedLabelColor: const Color(0xFF6E6E73),
            indicatorColor: const Color(0xFF007AFF),
            indicatorWeight: 2,
            labelPadding: const EdgeInsets.symmetric(vertical: 12),
            tabs: [
              Tab(text: l10n.s('active')),
              Tab(text: l10n.s('resolved')),
              Tab(text: '${l10n.s('pending_sync')} (${_vm.pendingSyncCount})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _ReportList(
                  issues: _vm.issues
                      .where(
                        (i) =>
                            i.status != ReportStatus.resolved &&
                            !i.isPendingSync,
                      )
                      .toList(),
                  empty: l10n.s('no_active_issues'),
                  l10n: l10n,
                ),
                _ReportList(
                  issues: _vm.issues
                      .where((i) => i.status == ReportStatus.resolved)
                      .toList(),
                  empty: l10n.s('no_resolved_issues'),
                  l10n: l10n,
                ),
                _ReportList(
                  issues: _vm.pendingSyncIssues,
                  empty: l10n.s('no_pending_sync'),
                  l10n: l10n,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportList extends StatelessWidget {
  const _ReportList({
    required this.issues,
    required this.empty,
    required this.l10n,
  });
  final List<IssueReport> issues;
  final String empty;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (issues.isEmpty) {
      return EmptyState(
        icon: Icons.assignment_outlined,
        title: empty,
        subtitle: l10n.s('feed_title'),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: issues.length,
      itemBuilder: (_, i) => IssueCard(
        report: issues[i],
        onTap: () => context.push('/issue/${issues[i].ticketId}'),
      ),
    );
  }
}
