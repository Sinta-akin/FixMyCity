// FixMyStreet — go_router with StatefulShellRoute (5 citizen tabs)
// ponytail: role guard reads profile role (server claim in prod).
// Officer branch added only when user is officer (server-validated).
// Sign-in guard: when Firebase is configured and the user is signed out
// (and hasn't tapped "Continue without account" this session), redirect
// to /sign-in. Demo mode never redirects.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fixmycity/core/config.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/views/home_view.dart';
import 'package:fixmycity/views/map_view.dart';
import 'package:fixmycity/views/my_reports_view.dart';
import 'package:fixmycity/views/profile_view.dart';
import 'package:fixmycity/views/report_issue_view.dart';
import 'package:fixmycity/views/issue_detail_view.dart';
import 'package:fixmycity/views/officer_dashboard_view.dart';
import 'package:fixmycity/views/sign_in_view.dart';
import 'package:fixmycity/views/ticket_confirmed_view.dart';
import 'package:fixmycity/widgets/app_bottom_nav.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';

final _rootKey = GlobalKey<NavigatorState>();

bool _needsSignIn() {
  if (!hasFirebaseConfig) return false;
  if (AppDI.instance.skipSignInThisSession) return false;
  try {
    return FirebaseAuth.instance.currentUser == null;
  } catch (_) {
    return false; // Firebase not initialized (tests): never block.
  }
}

GoRouter buildRouter() {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    refreshListenable: _AuthRefresh(),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isSignIn = loc == '/sign-in';
      if (_needsSignIn() && !isSignIn) return '/sign-in';
      if (!_needsSignIn() && isSignIn) return '/';
      final isOfficer = AppDI.instance.authRepository.getProfile().isOfficer;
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
        path: '/sign-in',
        builder: (context, state) => const SignInView(),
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

/// Bridges Firebase auth state into go_router's refreshListenable so the
/// sign-in guard re-runs on sign-in/sign-out without a manual push.
/// Falls back to a no-op listenable when Firebase is uninitialized (tests).
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh() {
    try {
      _sub = FirebaseAuth.instance.authStateChanges().listen((_) {
        notifyListeners();
      });
    } catch (_) {
      _sub = null;
    }
  }

  dynamic _sub;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
