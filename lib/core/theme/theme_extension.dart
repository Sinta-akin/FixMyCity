import 'package:flutter/material.dart';
import 'design_tokens.dart';

/// Flutter ThemeExtension for FixMyCity design system
/// Provides type-safe, IDE-autocomplete access to design tokens
class FixMyCityThemeExtension extends ThemeExtension<FixMyCityThemeExtension> {
  const FixMyCityThemeExtension({
    this.primary = FixMyCityTheme.primary,
    this.onPrimary = FixMyCityTheme.onPrimary,
    this.primaryContainer = FixMyCityTheme.primaryContainer,
    this.onPrimaryContainer = FixMyCityTheme.onPrimaryContainer,
    this.headerNavy = FixMyCityTheme.headerNavy,
    this.onHeaderNavy = FixMyCityTheme.onHeaderNavy,
    this.secondary = FixMyCityTheme.secondary,
    this.onSecondary = FixMyCityTheme.onSecondary,
    this.secondaryContainer = FixMyCityTheme.secondaryContainer,
    this.onSecondaryContainer = FixMyCityTheme.onSecondaryContainer,
    this.ctaOrange = FixMyCityTheme.ctaOrange,
    this.onCtaOrange = FixMyCityTheme.onCtaOrange,
    this.ctaOrangeContainer = FixMyCityTheme.ctaOrangeContainer,
    this.onCtaOrangeContainer = FixMyCityTheme.onCtaOrangeContainer,
    this.whatsapp = FixMyCityTheme.whatsapp,
    this.onWhatsapp = FixMyCityTheme.onWhatsapp,
    this.whatsappContainer = FixMyCityTheme.whatsappContainer,
    this.onWhatsappContainer = FixMyCityTheme.onWhatsappContainer,
    this.background = FixMyCityTheme.background,
    this.onBackground = FixMyCityTheme.onBackground,
    this.surface = FixMyCityTheme.surface,
    this.onSurface = FixMyCityTheme.onSurface,
    this.surfaceCard = FixMyCityTheme.surfaceCard,
    this.onSurfaceCard = FixMyCityTheme.onSurfaceCard,
    this.surfaceContainerLow = FixMyCityTheme.surfaceContainerLow,
    this.surfaceContainer = FixMyCityTheme.surfaceContainer,
    this.surfaceContainerHigh = FixMyCityTheme.surfaceContainerHigh,
    this.surfaceVariant = FixMyCityTheme.surfaceVariant,
    this.onSurfaceVariant = FixMyCityTheme.onSurfaceVariant,
    this.onSurfaceVariantLight = FixMyCityTheme.onSurfaceVariantLight,
    this.outline = FixMyCityTheme.outline,
    this.outlineVariant = FixMyCityTheme.outlineVariant,
    this.severityCritical = FixMyCityTheme.severityCritical,
    this.onSeverityCritical = FixMyCityTheme.onSeverityCritical,
    this.severityCriticalContainer = FixMyCityTheme.severityCriticalContainer,
    this.onSeverityCriticalContainer =
        FixMyCityTheme.onSeverityCriticalContainer,
    this.severityHigh = FixMyCityTheme.severityHigh,
    this.onSeverityHigh = FixMyCityTheme.onSeverityHigh,
    this.severityHighContainer = FixMyCityTheme.severityHighContainer,
    this.onSeverityHighContainer = FixMyCityTheme.onSeverityHighContainer,
    this.severityMedium = FixMyCityTheme.severityMedium,
    this.onSeverityMedium = FixMyCityTheme.onSeverityMedium,
    this.severityMediumContainer = FixMyCityTheme.severityMediumContainer,
    this.onSeverityMediumContainer = FixMyCityTheme.onSeverityMediumContainer,
    this.severityLow = FixMyCityTheme.severityLow,
    this.onSeverityLow = FixMyCityTheme.onSeverityLow,
    this.severityLowContainer = FixMyCityTheme.severityLowContainer,
    this.onSeverityLowContainer = FixMyCityTheme.onSeverityLowContainer,
    this.error = FixMyCityTheme.error,
    this.onError = FixMyCityTheme.onError,
    this.errorContainer = FixMyCityTheme.errorContainer,
    this.onErrorContainer = FixMyCityTheme.onErrorContainer,
    // Semantic aliases
    this.systemBlue = FixMyCityTheme.systemBlue,
    this.systemGreen = FixMyCityTheme.systemGreen,
    this.systemOrange = FixMyCityTheme.systemOrange,
    this.systemRed = FixMyCityTheme.systemRed,
    this.systemGray = FixMyCityTheme.systemGray,
    this.systemGrayDark = FixMyCityTheme.systemGrayDark,
    this.systemGrayLight = FixMyCityTheme.systemGrayLight,
    this.darkSurface = FixMyCityTheme.darkSurface,
    this.darkBackground = FixMyCityTheme.darkBackground,
    this.lightBackground = FixMyCityTheme.lightBackground,
    this.hairlineBorder = FixMyCityTheme.hairlineBorder,
    this.labelSecondary = FixMyCityTheme.labelSecondary,
    this.fill = FixMyCityTheme.fill,
    this.separator = FixMyCityTheme.separator,
    this.selectedFill = FixMyCityTheme.selectedFill,
    this.mapPlaceholder = FixMyCityTheme.mapPlaceholder,
    this.materialGrey600 = FixMyCityTheme.materialGrey600,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color headerNavy;
  final Color onHeaderNavy;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color ctaOrange;
  final Color onCtaOrange;
  final Color ctaOrangeContainer;
  final Color onCtaOrangeContainer;
  final Color whatsapp;
  final Color onWhatsapp;
  final Color whatsappContainer;
  final Color onWhatsappContainer;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color surfaceCard;
  final Color onSurfaceCard;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceVariant;
  final Color onSurfaceVariant;
  final Color onSurfaceVariantLight;
  final Color outline;
  final Color outlineVariant;
  final Color severityCritical;
  final Color onSeverityCritical;
  final Color severityCriticalContainer;
  final Color onSeverityCriticalContainer;
  final Color severityHigh;
  final Color onSeverityHigh;
  final Color severityHighContainer;
  final Color onSeverityHighContainer;
  final Color severityMedium;
  final Color onSeverityMedium;
  final Color severityMediumContainer;
  final Color onSeverityMediumContainer;
  final Color severityLow;
  final Color onSeverityLow;
  final Color severityLowContainer;
  final Color onSeverityLowContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  // Semantic aliases
  final Color systemBlue;
  final Color systemGreen;
  final Color systemOrange;
  final Color systemRed;
  final Color systemGray;
  final Color systemGrayDark;
  final Color systemGrayLight;
  final Color darkSurface;
  final Color darkBackground;
  final Color lightBackground;
  final Color hairlineBorder;
  final Color labelSecondary;
  final Color fill;
  final Color separator;
  final Color selectedFill;
  final Color mapPlaceholder;
  final Color materialGrey600;

  @override
  FixMyCityThemeExtension copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? headerNavy,
    Color? onHeaderNavy,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? ctaOrange,
    Color? onCtaOrange,
    Color? ctaOrangeContainer,
    Color? onCtaOrangeContainer,
    Color? whatsapp,
    Color? onWhatsapp,
    Color? whatsappContainer,
    Color? onWhatsappContainer,
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? onSurface,
    Color? surfaceCard,
    Color? onSurfaceCard,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceVariant,
    Color? onSurfaceVariant,
    Color? onSurfaceVariantLight,
    Color? outline,
    Color? outlineVariant,
    Color? severityCritical,
    Color? onSeverityCritical,
    Color? severityCriticalContainer,
    Color? onSeverityCriticalContainer,
    Color? severityHigh,
    Color? onSeverityHigh,
    Color? severityHighContainer,
    Color? onSeverityHighContainer,
    Color? severityMedium,
    Color? onSeverityMedium,
    Color? severityMediumContainer,
    Color? onSeverityMediumContainer,
    Color? severityLow,
    Color? onSeverityLow,
    Color? severityLowContainer,
    Color? onSeverityLowContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    // Semantic aliases
    Color? systemBlue,
    Color? systemGreen,
    Color? systemOrange,
    Color? systemRed,
    Color? systemGray,
    Color? systemGrayDark,
    Color? systemGrayLight,
    Color? darkSurface,
    Color? darkBackground,
    Color? lightBackground,
    Color? hairlineBorder,
    Color? labelSecondary,
    Color? fill,
    Color? separator,
    Color? selectedFill,
    Color? mapPlaceholder,
    Color? materialGrey600,
  }) {
    return FixMyCityThemeExtension(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      headerNavy: headerNavy ?? this.headerNavy,
      onHeaderNavy: onHeaderNavy ?? this.onHeaderNavy,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      ctaOrange: ctaOrange ?? this.ctaOrange,
      onCtaOrange: onCtaOrange ?? this.onCtaOrange,
      ctaOrangeContainer: ctaOrangeContainer ?? this.ctaOrangeContainer,
      onCtaOrangeContainer: onCtaOrangeContainer ?? this.onCtaOrangeContainer,
      whatsapp: whatsapp ?? this.whatsapp,
      onWhatsapp: onWhatsapp ?? this.onWhatsapp,
      whatsappContainer: whatsappContainer ?? this.whatsappContainer,
      onWhatsappContainer: onWhatsappContainer ?? this.onWhatsappContainer,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      onSurfaceCard: onSurfaceCard ?? this.onSurfaceCard,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      onSurfaceVariantLight:
          onSurfaceVariantLight ?? this.onSurfaceVariantLight,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      severityCritical: severityCritical ?? this.severityCritical,
      onSeverityCritical: onSeverityCritical ?? this.onSeverityCritical,
      severityCriticalContainer:
          severityCriticalContainer ?? this.severityCriticalContainer,
      onSeverityCriticalContainer:
          onSeverityCriticalContainer ?? this.onSeverityCriticalContainer,
      severityHigh: severityHigh ?? this.severityHigh,
      onSeverityHigh: onSeverityHigh ?? this.onSeverityHigh,
      severityHighContainer:
          severityHighContainer ?? this.severityHighContainer,
      onSeverityHighContainer:
          onSeverityHighContainer ?? this.onSeverityHighContainer,
      severityMedium: severityMedium ?? this.severityMedium,
      onSeverityMedium: onSeverityMedium ?? this.onSeverityMedium,
      severityMediumContainer:
          severityMediumContainer ?? this.severityMediumContainer,
      onSeverityMediumContainer:
          onSeverityMediumContainer ?? this.onSeverityMediumContainer,
      severityLow: severityLow ?? this.severityLow,
      onSeverityLow: onSeverityLow ?? this.onSeverityLow,
      severityLowContainer: severityLowContainer ?? this.severityLowContainer,
      onSeverityLowContainer:
          onSeverityLowContainer ?? this.onSeverityLowContainer,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      // Semantic aliases
      systemBlue: systemBlue ?? this.systemBlue,
      systemGreen: systemGreen ?? this.systemGreen,
      systemOrange: systemOrange ?? this.systemOrange,
      systemRed: systemRed ?? this.systemRed,
      systemGray: systemGray ?? this.systemGray,
      systemGrayDark: systemGrayDark ?? this.systemGrayDark,
      systemGrayLight: systemGrayLight ?? this.systemGrayLight,
      darkSurface: darkSurface ?? this.darkSurface,
      darkBackground: darkBackground ?? this.darkBackground,
      lightBackground: lightBackground ?? this.lightBackground,
      hairlineBorder: hairlineBorder ?? this.hairlineBorder,
      labelSecondary: labelSecondary ?? this.labelSecondary,
      fill: fill ?? this.fill,
      separator: separator ?? this.separator,
      selectedFill: selectedFill ?? this.selectedFill,
      mapPlaceholder: mapPlaceholder ?? this.mapPlaceholder,
      materialGrey600: materialGrey600 ?? this.materialGrey600,
    );
  }

  @override
  FixMyCityThemeExtension lerp(FixMyCityThemeExtension? other, double t) {
    if (other == null) return this;
    return FixMyCityThemeExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      headerNavy: Color.lerp(headerNavy, other.headerNavy, t)!,
      onHeaderNavy: Color.lerp(onHeaderNavy, other.onHeaderNavy, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      secondaryContainer: Color.lerp(
        secondaryContainer,
        other.secondaryContainer,
        t,
      )!,
      onSecondaryContainer: Color.lerp(
        onSecondaryContainer,
        other.onSecondaryContainer,
        t,
      )!,
      ctaOrange: Color.lerp(ctaOrange, other.ctaOrange, t)!,
      onCtaOrange: Color.lerp(onCtaOrange, other.onCtaOrange, t)!,
      ctaOrangeContainer: Color.lerp(
        ctaOrangeContainer,
        other.ctaOrangeContainer,
        t,
      )!,
      onCtaOrangeContainer: Color.lerp(
        onCtaOrangeContainer,
        other.onCtaOrangeContainer,
        t,
      )!,
      whatsapp: Color.lerp(whatsapp, other.whatsapp, t)!,
      onWhatsapp: Color.lerp(onWhatsapp, other.onWhatsapp, t)!,
      whatsappContainer: Color.lerp(
        whatsappContainer,
        other.whatsappContainer,
        t,
      )!,
      onWhatsappContainer: Color.lerp(
        onWhatsappContainer,
        other.onWhatsappContainer,
        t,
      )!,
      background: Color.lerp(background, other.background, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      onSurfaceCard: Color.lerp(onSurfaceCard, other.onSurfaceCard, t)!,
      surfaceContainerLow: Color.lerp(
        surfaceContainerLow,
        other.surfaceContainerLow,
        t,
      )!,
      surfaceContainer: Color.lerp(
        surfaceContainer,
        other.surfaceContainer,
        t,
      )!,
      surfaceContainerHigh: Color.lerp(
        surfaceContainerHigh,
        other.surfaceContainerHigh,
        t,
      )!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      onSurfaceVariantLight: Color.lerp(
        onSurfaceVariantLight,
        other.onSurfaceVariantLight,
        t,
      )!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      severityCritical: Color.lerp(
        severityCritical,
        other.severityCritical,
        t,
      )!,
      onSeverityCritical: Color.lerp(
        onSeverityCritical,
        other.onSeverityCritical,
        t,
      )!,
      severityCriticalContainer: Color.lerp(
        severityCriticalContainer,
        other.severityCriticalContainer,
        t,
      )!,
      onSeverityCriticalContainer: Color.lerp(
        onSeverityCriticalContainer,
        other.onSeverityCriticalContainer,
        t,
      )!,
      severityHigh: Color.lerp(severityHigh, other.severityHigh, t)!,
      onSeverityHigh: Color.lerp(onSeverityHigh, other.onSeverityHigh, t)!,
      severityHighContainer: Color.lerp(
        severityHighContainer,
        other.severityHighContainer,
        t,
      )!,
      onSeverityHighContainer: Color.lerp(
        onSeverityHighContainer,
        other.onSeverityHighContainer,
        t,
      )!,
      severityMedium: Color.lerp(severityMedium, other.severityMedium, t)!,
      onSeverityMedium: Color.lerp(
        onSeverityMedium,
        other.onSeverityMedium,
        t,
      )!,
      severityMediumContainer: Color.lerp(
        severityMediumContainer,
        other.severityMediumContainer,
        t,
      )!,
      onSeverityMediumContainer: Color.lerp(
        onSeverityMediumContainer,
        other.onSeverityMediumContainer,
        t,
      )!,
      severityLow: Color.lerp(severityLow, other.severityLow, t)!,
      onSeverityLow: Color.lerp(onSeverityLow, other.onSeverityLow, t)!,
      severityLowContainer: Color.lerp(
        severityLowContainer,
        other.severityLowContainer,
        t,
      )!,
      onSeverityLowContainer: Color.lerp(
        onSeverityLowContainer,
        other.onSeverityLowContainer,
        t,
      )!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onErrorContainer: Color.lerp(
        onErrorContainer,
        other.onErrorContainer,
        t,
      )!,
      // Semantic aliases
      systemBlue: Color.lerp(systemBlue, other.systemBlue, t)!,
      systemGreen: Color.lerp(systemGreen, other.systemGreen, t)!,
      systemOrange: Color.lerp(systemOrange, other.systemOrange, t)!,
      systemRed: Color.lerp(systemRed, other.systemRed, t)!,
      systemGray: Color.lerp(systemGray, other.systemGray, t)!,
      systemGrayDark: Color.lerp(systemGrayDark, other.systemGrayDark, t)!,
      systemGrayLight: Color.lerp(systemGrayLight, other.systemGrayLight, t)!,
      darkSurface: Color.lerp(darkSurface, other.darkSurface, t)!,
      darkBackground: Color.lerp(darkBackground, other.darkBackground, t)!,
      lightBackground: Color.lerp(lightBackground, other.lightBackground, t)!,
      hairlineBorder: Color.lerp(hairlineBorder, other.hairlineBorder, t)!,
      labelSecondary: Color.lerp(labelSecondary, other.labelSecondary, t)!,
      fill: Color.lerp(fill, other.fill, t)!,
      separator: Color.lerp(separator, other.separator, t)!,
      selectedFill: Color.lerp(selectedFill, other.selectedFill, t)!,
      mapPlaceholder: Color.lerp(mapPlaceholder, other.mapPlaceholder, t)!,
      materialGrey600: Color.lerp(materialGrey600, other.materialGrey600, t)!,
    );
  }
}

extension ThemeExtensionX on BuildContext {
  FixMyCityThemeExtension get fixTheme =>
      Theme.of(this).extension<FixMyCityThemeExtension>() ??
      const FixMyCityThemeExtension();
}
