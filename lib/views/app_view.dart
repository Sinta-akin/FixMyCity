// FixMyStreet — App View (root shell + routing)
// ponytail: thin view, DI-wired, no business logic

import 'package:flutter/material.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/core/theme.dart';
import 'package:fixmycity/views/home_view.dart';
import 'package:fixmycity/views/map_view.dart';
import 'package:fixmycity/views/report_issue_view.dart';
import 'package:fixmycity/views/my_reports_view.dart';
import 'package:fixmycity/views/profile_view.dart';
import 'package:fixmycity/widgets/app_bottom_nav.dart';

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MaterialApp(
      title: 'FixMyCity',
      debugShowCheckedModeBanner: false,
      theme: fixMyStreetLightTheme,
      localizationsDelegates: [
        AppLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ne')],
      home: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: const [
            HomeView(),
            MapView(),
            SizedBox(), // + Report FAB handled in nav
            MyReportsView(),
            ProfileView(),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: _tab,
          onTap: (i) {
            if (i == 2) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReportIssueView()),
              );
            } else {
              setState(() => _tab = i);
            }
          },
          l10n: l10n,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ReportIssueView()),
            );
          },
          backgroundColor: const Color(0xFF007AFF),
          foregroundColor: Colors.white,
          elevation: 0,
          icon: const Icon(Icons.add, size: 20),
          label: Text(
            l10n.s('report_issue'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      ),
    );
  }
}
