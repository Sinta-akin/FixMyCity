// FixMyStreet — go_router with StatefulShellRoute (5 citizen tabs)
// ponytail: role guard reads profile role (server claim in prod).
// Officer branch added only when user is officer (server-validated).

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/views/home_view.dart';
import 'package:fixmycity/views/map_view.dart';
import 'package:fixmycity/views/my_reports_view.dart';
import 'package:fixmycity/views/profile_view.dart';
import 'package:fixmycity/views/report_issue_view.dart';
import 'package:fixmycity/views/issue_detail_view.dart';
import 'package:fixmycity/views/officer_dashboard_view.dart';
import 'package:fixmycity/views/ticket_confirmed_view.dart';
import 'package:fixmycity/widgets/app_bottom_nav.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';

final _rootKey = GlobalKey<NavigatorState>();

GoRouter buildRouter() {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    redirect: (context, state) {
      final isOfficer = AppDI.instance.authRepository.getProfile().isOfficer;
      final loc = state.matchedLocation;
      if (loc.startsWith('/officer') && !isOfficer) return '/';
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _ShellScaffold(
            navigationShell: navigationShell,
            isOfficer: AppDI.instance.authRepository.getProfile().isOfficer,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (context, state) => const HomeView()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (context, state) => const MapView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-reports',
                builder: (context, state) => const MyReportsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/officer',
                builder: (context, state) => const OfficerDashboardView(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/report',
        builder: (context, state) => const ReportIssueView(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/ticket-confirmed/:ticketId',
        builder: (context, state) => TicketConfirmedView(
          ticketId: state.pathParameters['ticketId'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/issue/:ticketId',
        builder: (context, state) =>
            IssueDetailView(ticketId: state.pathParameters['ticketId'] ?? ''),
      ),
    ],
  );
}

class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold({
    required this.navigationShell,
    required this.isOfficer,
  });
  final StatefulNavigationShell navigationShell;
  final bool isOfficer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final idx = navigationShell.currentIndex;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: idx == 4 ? 2 : idx,
        l10n: l10n,
        onTap: (i) {
          // AppBottomNav indices: 0 home,1 map,2 center(report),3 my,4 profile
          if (i == 2) {
            context.push('/report');
            return;
          }
          final branch = i >= 3 ? i - 1 : i;
          navigationShell.goBranch(
            branch,
            initialLocation: branch == navigationShell.currentIndex,
          );
        },
        showOfficerTab: isOfficer,
        onOfficerTap: () => navigationShell.goBranch(4),
      ),
      floatingActionButton: idx == 4
          ? null
          : FloatingActionButton(
              onPressed: () => context.push('/report'),
              backgroundColor: const Color(0xFFFF6B35),
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
