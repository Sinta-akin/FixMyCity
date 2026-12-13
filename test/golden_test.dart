// Golden + widget smoke tests (en/ne light/dark key screens).
// Goldens: update with `flutter test --update-goldens test/golden_test.dart`.
// Captures also land in test/goldens/ (referenced by the user guides).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixmycity/core/theme.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/core/utils/locale_format.dart';
import 'package:fixmycity/widgets/issue_card.dart';
import 'package:fixmycity/widgets/status_timeline.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/location.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';

Widget _wrap(
  Widget child, {
  Locale locale = const Locale('en'),
  bool dark = false,
}) {
  return MaterialApp(
    theme: dark ? fixMyStreetDarkTheme : fixMyStreetLightTheme,
    locale: locale,
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      AppLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('ne')],
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  final report = IssueReport(
    ticketId: 'FMS-2841',
    category: IssueCategory.roadFootpath,
    location: Location(
      latitude: 27.7145,
      longitude: 85.3205,
      address: 'Durbar Marg, Kathmandu',
      landmark: 'Near Bhatbhateni',
    ),
    description: 'Deep pothole',
    status: ReportStatus.inProgress,
    severityLevel: SeverityLevel.critical,
    severityScore: 92,
    confirmations: 12,
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ward: demoWard,
  );

  testWidgets('IssueCard renders EN light', (tester) async {
    await tester.pumpWidget(_wrap(IssueCard(report: report, onTap: () {})));
    expect(find.text('Road & Footpath'), findsOneWidget);
    expect(find.text('2841'), findsOneWidget);
    await expectLater(
      find.byType(IssueCard),
      matchesGoldenFile('goldens/issue_card_en_light.png'),
    );
  });

  testWidgets('IssueCard renders NE dark', (tester) async {
    await tester.pumpWidget(
      _wrap(
        IssueCard(report: report, onTap: () {}),
        locale: const Locale('ne'),
        dark: true,
      ),
    );
    // Category label is localized in ne; assert the dark card renders.
    expect(find.byType(IssueCard), findsOneWidget);
    await expectLater(
      find.byType(IssueCard),
      matchesGoldenFile('goldens/issue_card_ne_dark.png'),
    );
  });

  testWidgets('IssueCard tap fires', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(IssueCard(report: report, onTap: () => tapped = true)),
    );
    await tester.tap(find.byType(IssueCard));
    expect(tapped, isTrue);
  });

  // Phase 8: StatusTimeline is the absolute-date surface. Golden it in
  // en/ne × light/dark with Nepali numerals + BS dates ON, so the
  // formatter is visually pinned, not just unit-tested.
  const bsFormat = LocaleFormat(useNepaliNumerals: true, useBsDates: true);

  testWidgets('StatusTimeline EN light BS+numerals', (tester) async {
    final l10n = AppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      _wrap(
        StatusTimeline(report: report, l10n: l10n, format: bsFormat),
        dark: false,
      ),
    );
    await expectLater(
      find.byType(StatusTimeline),
      matchesGoldenFile('goldens/timeline_en_light_bs.png'),
    );
  });

  testWidgets('StatusTimeline NE dark BS+numerals', (tester) async {
    final l10n = AppLocalizations(const Locale('ne'));
    await tester.pumpWidget(
      _wrap(
        StatusTimeline(report: report, l10n: l10n, format: bsFormat),
        locale: const Locale('ne'),
        dark: true,
      ),
    );
    await expectLater(
      find.byType(StatusTimeline),
      matchesGoldenFile('goldens/timeline_ne_dark_bs.png'),
    );
  });

  testWidgets('StatusTimeline EN dark gregorian', (tester) async {
    final l10n = AppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      _wrap(StatusTimeline(report: report, l10n: l10n), dark: true),
    );
    await expectLater(
      find.byType(StatusTimeline),
      matchesGoldenFile('goldens/timeline_en_dark_gregorian.png'),
    );
  });
}
