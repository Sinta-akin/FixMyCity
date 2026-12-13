// FixMyStreet — My Reports View
// ponytail: tabbed list (Active / Resolved / Pending Sync) + retry sync.

import 'package:flutter/material.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';
import 'package:fixmycity/core/config.dart';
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
  bool _syncing = false;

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

  Future<void> _retrySync() async {
    setState(() => _syncing = true);
    try {
      await AppDI.instance.syncRepository.syncPending();
      await _vm.load();
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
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
            color: theme.systemBlue,
          ),
        ],
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: theme.systemBlue,
            unselectedLabelColor: theme.labelSecondary,
            indicatorColor: theme.systemBlue,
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
                Column(
                  children: [
                    Expanded(
                      child: _ReportList(
                        issues: _vm.pendingSyncIssues,
                        empty: l10n.s('no_pending_sync'),
                        l10n: l10n,
                      ),
                    ),
                    if (_vm.pendingSyncCount > 0)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _syncing ? null : _retrySync,
                            icon: _syncing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.sync),
                            label: Text(l10n.s('retry_sync')),
                          ),
                        ),
                      ),
                    if (hasFirebaseConfig && _vm.pendingSyncCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          l10n.s('sync_failed_dead'),
                          style: TextStyle(color: theme.materialGrey600),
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
