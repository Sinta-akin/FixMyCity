// FixMyStreet — App View (root shell + routing)
// ponytail: thin view, DI-wired, no business logic

import 'package:flutter/material.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/core/theme.dart';
import 'package:fixmycity/views/splash_view.dart';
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
    return MaterialApp(
      title: 'FixMyCity',
      debugShowCheckedModeBanner: false,
      theme: fixMyStreetLightTheme,
      localizationsDelegates: [
        AppLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ne')],
      home: const SplashView(),
    );
  }
}
