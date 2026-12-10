// FixMyStreet — Home / Community Feed View
// ponytail: thin view, reactive to FeedViewModel

import 'package:flutter/material.dart';
import 'package:fixmycity/viewmodels/feed_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/issue_card.dart';
import 'package:fixmycity/widgets/empty_state.dart';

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
    _vm = FeedViewModel(AppDI.instance.issueRepository);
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
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D0D0F),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.s('app_title'),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.25,
              ),
            ),
            Text(
              'Ward No. 12 • Kathmandu',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6E6E73),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.translate, size: 20),
            onPressed: () {
              // Language toggle handled in Profile view
            },
            tooltip: l10n.s('language'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 22),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _vm.refresh,
        color: const Color(0xFF007AFF),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          children: [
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
                (r) => IssueCard(report: r, onTap: () {}),
              ),
              const SizedBox(height: 24),
              _SectionHeader(title: l10n.s('community_feed'), onSeeAll: () {}),
              const SizedBox(height: 10),
              ..._vm.filteredIssues.map(
                (r) => IssueCard(report: r, onTap: () {}),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: _vm.pendingSyncCount > 0
          ? FloatingActionButton.small(
              onPressed: _vm.refresh,
              backgroundColor: const Color(0xFFFF9F0A),
              foregroundColor: Colors.white,
              elevation: 0,
              child: const Icon(Icons.sync, size: 18),
            )
          : null,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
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
          child: const Text(
            'See all',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF007AFF),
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
              Container(height: 64, width: 64, color: const Color(0xFFF2F2F7)),
              const SizedBox(height: 12),
              Container(height: 14, width: 200, color: const Color(0xFFF2F2F7)),
              const SizedBox(height: 8),
              Container(height: 12, width: 120, color: const Color(0xFFF2F2F7)),
            ],
          ),
        ),
      ),
    );
  }
}
