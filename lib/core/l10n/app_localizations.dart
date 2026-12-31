// FixMyStreet — Localization delegate (EN / नेपाली / हिन्दी)
// ponytail: no intl/ARB, plain Dart map-based localization

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:fixmycity/core/l10n/strings_en.dart';
import 'package:fixmycity/core/l10n/strings_ne.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);
  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Map<String, String> get _strings {
    switch (locale.languageCode) {
      case 'ne':
        return stringsNe;
      case 'en':
      default:
        return stringsEn;
    }
  }

  String s(String key) => _strings[key] ?? stringsEn[key] ?? key;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'ne';

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
