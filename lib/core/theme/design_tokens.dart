import 'package:flutter/material.dart';

/// Design tokens extracted from HTML design specs
/// Based on Tailwind config in docs/designs/design.html
class FixMyCityTheme {
  FixMyCityTheme._();

  // Color Palette
  static const Color primary = Color(0xFF137547);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFC1FFD4);
  static const Color onPrimaryContainer = Color(0xFF002110);
  static const Color headerNavy = Color(0xFF0B2C4A);
  static const Color onHeaderNavy = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF456081);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFEAF1FF);
  static const Color onSecondaryContainer = Color(0xFF001D36);
  static const Color ctaOrange = Color(0xFFFF6B35);
  static const Color onCtaOrange = Color(0xFF0B2C4A);
  static const Color ctaOrangeContainer = Color(0xFFFFEDE8);
  static const Color onCtaOrangeContainer = Color(0xFF390C00);
  static const Color whatsapp = Color(0xFF25D366);
  static const Color onWhatsapp = Color(0xFF002109);
  static const Color whatsappContainer = Color(0xFFC5FFC9);
  static const Color onWhatsappContainer = Color(0xFF002109);
  static const Color background = Color(0xFFF6F8F7);
  static const Color onBackground = Color(0xFF181D19);
  static const Color surface = Color(0xFFF6F8F7);
  static const Color onSurface = Color(0xFF181D19);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color onSurfaceCard = Color(0xFF181D19);
  static const Color surfaceContainerLow = Color(0xFFF1F5EE);
  static const Color surfaceContainer = Color(0xFFEBEFE8);
  static const Color surfaceContainerHigh = Color(0xFFE5E9E3);
  static const Color surfaceVariant = Color(0xFFDAE5DA);
  static const Color onSurfaceVariant = Color(0xFF3F4941);
  static const Color onSurfaceVariantLight = Color(0xFF8E8E93);
  static const Color outline = Color(0xFF6F7A70);
  static const Color outlineVariant = Color(0xFFBEC9BF);
  static const Color severityCritical = Color(0xFFE53935);
  static const Color onSeverityCritical = Color(0xFF101010);
  static const Color severityCriticalContainer = Color(0xFFFFDAD6);
  static const Color onSeverityCriticalContainer = Color(0xFF690006);
  static const Color severityHigh = Color(0xFFFB8C00);
  static const Color onSeverityHigh = Color(0xFF2E1500);
  static const Color severityHighContainer = Color(0xFFFFEDE2);
  static const Color onSeverityHighContainer = Color(0xFF4C2700);
  static const Color severityMedium = Color(0xFFF5C400);
  static const Color onSeverityMedium = Color(0xFF241A00);
  static const Color severityMediumContainer = Color(0xFFFFEFCD);
  static const Color onSeverityMediumContainer = Color(0xFF3D2F00);
  static const Color severityLow = Color(0xFF43A047);
  static const Color onSeverityLow = Color(0xFF002204);
  static const Color severityLowContainer = Color(0xFFC8FFC0);
  static const Color onSeverityLowContainer = Color(0xFF00390A);
  static const Color error = Color(0xFFBB171C);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF690006);

  // Semantic aliases for common iOS-style colors used in code.
  // Values match the exact hexes previously inlined in views/widgets,
  // so tokenization preserves visuals 1:1.
  static const Color systemBlue = Color(0xFF007AFF); // iOS blue (accent)
  static const Color systemGreen = Color(0xFF34C759); // iOS green (resolved)
  static const Color systemOrange = Color(
    0xFFFF9F0A,
  ); // iOS orange (in progress)
  static const Color systemRed = Color(0xFFFF3B30); // iOS red (destructive)
  static const Color systemGray = Color(0xFF8E8E93); // iOS label tertiary
  static const Color systemGrayDark = onSurfaceVariant; // #3F4941
  static const Color systemGrayLight = Color(0xFFD1D1D6); // iOS disabled fill
  static const Color labelSecondary = Color(0xFF6E6E73); // iOS label secondary
  static const Color fill = Color(0xFFF2F2F7); // iOS grouped background fill
  static const Color separator = Color(0xFFE5E5EA); // iOS separator
  static const Color selectedFill = Color(0xFFE5F1FF); // selected chip fill
  static const Color mapPlaceholder = Color(
    0xFFE8ECEF,
  ); // map offline placeholder
  static const Color materialGrey600 = Color(0xFF757575); // = Colors.grey[600]
  static const Color darkSurface = Color(0xFF1C1C1E); // iOS dark card
  static const Color darkBackground = Color(0xFF0D0D0F); // iOS dark bg
  static const Color lightBackground = Color(0xFFF5F5F7); // iOS light bg
  static const Color hairlineBorder = Color(0x0D000000); // 5% black

  // Border Radius
  static const double borderRadiusSm = 8.0;
  static const double borderRadiusDefault = 12.0;
  static const double borderRadiusMd = 16.0;
  static const double borderRadiusLg = 20.0;
  static const double borderRadiusXl = 24.0;
  static const double borderRadiusFull = 9999.0;

  // Spacing (gutter system)
  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 12.0;
  static const double gutterLg = 16.0;
  static const double gutterXl = 24.0;
  static const double section = 24.0;
  static const double pageMargin = 16.0;

  // Typography - Font Families
  static const String fontFamilyDisplay = 'Poppins';
  static const String fontFamilyHeadline = 'Poppins';
  static const String fontFamilyTitle = 'Poppins';
  static const String fontFamilyBody = 'Inter';
  static const String fontFamilyLabel = 'Inter';

  // Typography - Font Sizes
  static const double displayLg = 36.0;
  static const double displayLgMobile = 28.0;
  static const double headlineLg = 24.0;
  static const double headlineMd = 20.0;
  static const double titleLg = 18.0;
  static const double titleMd = 16.0;
  static const double bodyLg = 16.0;
  static const double bodyMd = 14.0;
  static const double bodySm = 12.0;
  static const double labelLg = 15.0;
  static const double labelMd = 13.0;
  static const double labelSm = 11.0;

  // Typography - Line Heights (approximate, based on Tailwind)
  static const double lineHeightDisplayLg = 44.0;
  static const double lineHeightDisplayLgMobile = 34.0;
  static const double lineHeightHeadlineLg = 32.0;
  static const double lineHeightHeadlineMd = 28.0;
  static const double lineHeightTitleLg = 24.0;
  static const double lineHeightTitleMd = 22.0;
  static const double lineHeightBodyLg = 24.0;
  static const double lineHeightBodyMd = 20.0;
  static const double lineHeightBodySm = 16.0;
  static const double lineHeightLabelLg = 20.0;
  static const double lineHeightLabelMd = 18.0;
  static const double lineHeightLabelSm = 14.0;

  // Typography - Letter Spacings
  static const double letterSpacingDisplayLg = -0.5;
  static const double letterSpacingDisplayLgMobile = -0.25;
  static const double letterSpacingHeadlineLg = -0.2;
  static const double letterSpacingHeadlineMd = 0.0;
  static const double letterSpacingTitleLg = 0.0;
  static const double letterSpacingTitleMd = 0.0;
  static const double letterSpacingBodyLg = 0.0;
  static const double letterSpacingBodyMd = 0.0;
  static const double letterSpacingBodySm = 0.1;
  static const double letterSpacingLabelLg = 0.1;
  static const double letterSpacingLabelMd = 0.2;
  static const double letterSpacingLabelSm = 0.3;

  // Typography - Weights
  static const FontWeight fontWeightDisplay = FontWeight.w700;
  static const FontWeight fontWeightHeadline = FontWeight.w700;
  static const FontWeight fontWeightTitle = FontWeight.w600;
  static const FontWeight fontWeightBody = FontWeight.w400;
  static const FontWeight fontWeightLabel = FontWeight.w600;

  // Transitions
  static const Duration stateChangeDuration = Duration(milliseconds: 120);
  static const Duration surfaceEnterDuration = Duration(milliseconds: 220);
  static const Duration surfaceExitDuration = Duration(milliseconds: 150);

  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Curves.easeOut;
  static const Curve surfaceExitCurve = Curves.easeOut;

  // Status Colors for Chips
  static const Map<String, Color> statusColors = {
    'Critical': severityCritical,
    'High': severityHigh,
    'Medium': severityMedium,
    'Low': severityLow,
    'Active': primary,
    'Resolved': severityLow,
    'Pending': secondary,
    'Assigned': secondaryContainer,
    'In Progress': severityMedium,
    'SLA Breach': error,
  };

  // Category Icons
  static const Map<String, String> categoryIcons = {
    'Pothole': 'warning',
    'Garbage': 'delete',
    'Streetlight': 'lightbulb',
    'Water Leakage': 'water_drop',
    'Damaged Road': 'add_road',
    'Public Toilet': 'wc',
    'Stray Animal': 'pets',
    'Other': 'more_horiz',
  };
}

/// Extension for easy color usage with opacity
extension ThemeColorX on Color {
  Color withOpacity(double opacity) => withAlpha((opacity * 255).round());
}
