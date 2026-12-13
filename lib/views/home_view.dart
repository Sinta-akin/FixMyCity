// FixMyStreet — Home / Citizen Feed View
// ponytail: thin view, reactive to FeedViewModel, matches Stitch design

import 'package:flutter/material.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';
import 'package:fixmycity/viewmodels/feed_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/issue_card.dart';
import 'package:fixmycity/widgets/empty_state.dart';
import 'package:fixmycity/widgets/primary_button.dart';
import 'package:fixmycity/widgets/language_toggle.dart';
import 'package:go_router/go_router.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final FeedViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = FeedViewModel(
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: theme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.edit_road,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.s('app_title'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                    color: theme.darkBackground,
                  ),
                ),
              ],
            ),
            Text(
              'Ward No. 12 • Kathmandu',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: theme.labelSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.translate, size: 20),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Text(l10n.s('language')),
                  content: LanguageToggle(
                    currentLang: _vm.language,
                    onChanged: (lang) => _vm.toggleLanguage(),
                  ),
                ),
              );
            },
            tooltip: l10n.s('language'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 22),
            tooltip: l10n.s('notifications'),
            onPressed: () => _showNotifications(context, l10n),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _vm.refresh,
        color: theme.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          children: [
            if (_vm.pendingSyncCount > 0)
              Card(
                color: theme.selectedFill,
                child: ListTile(
                  leading: Icon(Icons.cloud_off, color: theme.secondary),
                  title: Text(
                    '${_vm.localeFormat.number(_vm.pendingSyncCount)} ${l10n.s('pending_sync')}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: TextButton(
                    onPressed: _vm.refresh,
                    child: Text(l10n.s('sync_done')),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: PrimaryButton(
                label: '+ ${l10n.s('report_issue')}',
                onPressed: () => context.push('/report'),
                fullWidth: true,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.s('points'),
                            style: TextStyle(
                              color: theme.materialGrey600,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _vm.localeFormat.number(_vm.totalCount),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: theme.primary,
                            ),
                          ),
                          Text(
                            l10n.s('active'),
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.materialGrey600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.s('resolved'),
                            style: TextStyle(
                              color: theme.materialGrey600,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _vm.localeFormat.number(_vm.resolvedCount),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: theme.severityLow,
                            ),
                          ),
                          Text(
                            'In Ward 12',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.materialGrey600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_vm.isLoading)
              const _SkeletonRow()
            else if (_vm.issues.isEmpty)
              EmptyState(
                icon: Icons.assignment_outlined,
                title: l10n.s('no_issues'),
                subtitle: l10n.s('feed_title'),
              )
            else ...[
              _SectionHeader(title: l10n.s('nearby_issues'), onSeeAll: () {}),
              const SizedBox(height: 10),
              ..._vm.criticalNearby.map(
                (r) => IssueCard(
                  report: r,
                  onTap: () => context.push('/issue/${r.ticketId}'),
                ),
              ),
              const SizedBox(height: 24),
              _SectionHeader(title: l10n.s('community_feed'), onSeeAll: () {}),
              const SizedBox(height: 10),
              ..._vm.filteredIssues.map(
                (r) => IssueCard(
                  report: r,
                  onTap: () => context.push('/issue/${r.ticketId}'),
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: _vm.pendingSyncCount > 0
          ? FloatingActionButton.small(
              onPressed: _vm.refresh,
              backgroundColor: theme.ctaOrange,
              foregroundColor: Colors.white,
              elevation: 0,
              child: const Icon(Icons.sync, size: 18),
            )
          : null,
    );
  }

  void _showNotifications(BuildContext context, AppLocalizations l10n) {
    final critical = _vm.criticalNearby;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.s('notifications'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (critical.isEmpty)
                Text(l10n.s('notif_empty'))
              else
                ...critical.map(
                  (r) => ListTile(
                    leading: const Icon(Icons.engineering),
                    title: Text('${r.ticketId} • ${r.category.labelEn}'),
                    subtitle: Text(r.displayAddress),
                    onTap: () {
                      Navigator.pop(ctx);
                      context.push('/issue/${r.ticketId}');
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onSeeAll,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'See all',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 64, width: 64, color: theme.fill),
              const SizedBox(height: 12),
              Container(height: 14, width: 200, color: theme.fill),
              const SizedBox(height: 8),
              Container(height: 12, width: 120, color: theme.fill),
            ],
          ),
        ),
      ),
    );
  }
}
