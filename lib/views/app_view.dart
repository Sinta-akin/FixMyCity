// FixMyStreet — App View (root shell + go_router)
// ponytail: Riverpod scope + go_router; splash shown first then shell.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/core/theme.dart';
import 'package:fixmycity/core/router.dart';
import 'package:fixmycity/views/splash_view.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  bool _isDarkMode = false;
  bool _splashDone = false;
  late final _router = buildRouter();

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
    return MaterialApp.router(
      title: 'FixMyCity',
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? fixMyStreetDarkTheme : fixMyStreetLightTheme,
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        AppLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ne')],
      routerConfig: _router,
      builder: (context, child) {
        if (!_splashDone) {
          return SplashView(onDone: () => setState(() => _splashDone = true));
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
