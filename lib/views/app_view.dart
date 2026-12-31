// FixMyStreet — App View (root shell + routing)
// ponytail: thin view, DI-wired, no business logic

import 'package:flutter/material.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/core/theme.dart';
import 'package:fixmycity/core/routes.dart';
import 'package:fixmycity/views/splash_view.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final storage = await LocalStorage.getInstance();
    final isDark = storage.getProfile().isDarkMode;
    if (mounted) setState(() => _isDarkMode = isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FixMyCity',
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? fixMyStreetDarkTheme : fixMyStreetLightTheme,
      localizationsDelegates: [
        AppLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ne')],
      onGenerateRoute: RouteGenerator.generateRoute,
      initialRoute: Routes.home,
      home: const SplashView(),
    );
  }
}