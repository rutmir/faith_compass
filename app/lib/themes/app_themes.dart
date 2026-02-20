import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/border_radius.dart';
import '../constants/opacity.dart';
import '../constants/spacing.dart';
// Import design system files
import 'app_colors.dart';
import 'app_typography.dart';

/// FaithVisuals ThemeExtension for Christian-themed UI elements.
///
/// This extension provides access to Christian symbol paths, glassmorphism settings,
/// and the new color palette for both light and dark themes.
///
/// Usage:
/// ```dart
/// final visuals = Theme.of(context).extension<FaithVisuals>();
/// final crossPath = visuals?.crossIconPath;
/// final glassOpacity = visuals?.glassOpacity;
/// ```
class FaithVisuals extends ThemeExtension<FaithVisuals> {
  // Christian Symbol Paths
  final String crossIconPath;
  final String doveIconPath;
  final String ichthysIconPath;
  final String anchorIconPath;
  final String crossCompassIconPath;

  // Glassmorphism Settings
  final Color symbolColor;
  final double glassOpacity;
  final double glassBlur;

  // Light Theme Color Palette
  final Color sanctuaryBrown;
  final Color parchmentBase;
  final Color antiqueGold;
  final Color morningLight;
  final Color candleGlow;
  final Color stainedGlass;

  // Dark Theme Color Palette
  final Color midnightStone;
  final Color warmStone;
  final Color softGold;
  final Color candlelight;
  final Color emberGlow;
  final Color twilightBlue;

  // Semantic Colors - Light Theme
  final Color graceGreen;
  final Color wisdomBlue;
  final Color compassionRed;
  final Color hopeAmber;

  // Semantic Colors - Dark Theme
  final Color moonlitGreen;
  final Color starlightBlue;
  final Color emberRed;
  final Color lanternAmber;

  // Custom Semantic Colors (mapped to Material 3 concepts)
  final Color success;
  final Color info;
  final Color warning;

  // Text Colors - Light Theme
  final Color inkBlack;
  final Color scriptureGray;
  final Color whisperGray;

  // Text Colors - Dark Theme
  final Color parchmentWhite;
  final Color candlelightGray;
  final Color shadowGray;

  FaithVisuals({
    required this.crossIconPath,
    required this.doveIconPath,
    required this.ichthysIconPath,
    required this.anchorIconPath,
    required this.crossCompassIconPath,
    required this.symbolColor,
    required this.glassOpacity,
    required this.glassBlur,
    required this.sanctuaryBrown,
    required this.parchmentBase,
    required this.antiqueGold,
    required this.morningLight,
    required this.candleGlow,
    required this.stainedGlass,
    required this.midnightStone,
    required this.warmStone,
    required this.softGold,
    required this.candlelight,
    required this.emberGlow,
    required this.twilightBlue,
    required this.graceGreen,
    required this.wisdomBlue,
    required this.compassionRed,
    required this.hopeAmber,
    required this.moonlitGreen,
    required this.starlightBlue,
    required this.emberRed,
    required this.lanternAmber,
    required this.inkBlack,
    required this.scriptureGray,
    required this.whisperGray,
    required this.parchmentWhite,
    required this.candlelightGray,
    required this.shadowGray,
    required this.success,
    required this.info,
    required this.warning,
  });

  @override
  ThemeExtension<FaithVisuals> copyWith({
    String? crossIconPath,
    String? doveIconPath,
    String? ichthysIconPath,
    String? anchorIconPath,
    String? crossCompassIconPath,
    Color? symbolColor,
    double? glassOpacity,
    double? glassBlur,
    Color? sanctuaryBrown,
    Color? parchmentBase,
    Color? antiqueGold,
    Color? morningLight,
    Color? candleGlow,
    Color? stainedGlass,
    Color? midnightStone,
    Color? warmStone,
    Color? softGold,
    Color? candlelight,
    Color? emberGlow,
    Color? twilightBlue,
    Color? graceGreen,
    Color? wisdomBlue,
    Color? compassionRed,
    Color? hopeAmber,
    Color? moonlitGreen,
    Color? starlightBlue,
    Color? emberRed,
    Color? lanternAmber,
    Color? inkBlack,
    Color? scriptureGray,
    Color? whisperGray,
    Color? parchmentWhite,
    Color? candlelightGray,
    Color? shadowGray,
    Color? success,
    Color? info,
    Color? warning,
  }) => FaithVisuals(
    crossIconPath: crossIconPath ?? this.crossIconPath,
    doveIconPath: doveIconPath ?? this.doveIconPath,
    ichthysIconPath: ichthysIconPath ?? this.ichthysIconPath,
    anchorIconPath: anchorIconPath ?? this.anchorIconPath,
    crossCompassIconPath: crossCompassIconPath ?? this.crossCompassIconPath,
    symbolColor: symbolColor ?? this.symbolColor,
    glassOpacity: glassOpacity ?? this.glassOpacity,
    glassBlur: glassBlur ?? this.glassBlur,
    sanctuaryBrown: sanctuaryBrown ?? this.sanctuaryBrown,
    parchmentBase: parchmentBase ?? this.parchmentBase,
    antiqueGold: antiqueGold ?? this.antiqueGold,
    morningLight: morningLight ?? this.morningLight,
    candleGlow: candleGlow ?? this.candleGlow,
    stainedGlass: stainedGlass ?? this.stainedGlass,
    midnightStone: midnightStone ?? this.midnightStone,
    warmStone: warmStone ?? this.warmStone,
    softGold: softGold ?? this.softGold,
    candlelight: candlelight ?? this.candlelight,
    emberGlow: emberGlow ?? this.emberGlow,
    twilightBlue: twilightBlue ?? this.twilightBlue,
    graceGreen: graceGreen ?? this.graceGreen,
    wisdomBlue: wisdomBlue ?? this.wisdomBlue,
    compassionRed: compassionRed ?? this.compassionRed,
    hopeAmber: hopeAmber ?? this.hopeAmber,
    moonlitGreen: moonlitGreen ?? this.moonlitGreen,
    starlightBlue: starlightBlue ?? this.starlightBlue,
    emberRed: emberRed ?? this.emberRed,
    lanternAmber: lanternAmber ?? this.lanternAmber,
    inkBlack: inkBlack ?? this.inkBlack,
    scriptureGray: scriptureGray ?? this.scriptureGray,
    whisperGray: whisperGray ?? this.whisperGray,
    parchmentWhite: parchmentWhite ?? this.parchmentWhite,
    candlelightGray: candlelightGray ?? this.candlelightGray,
    shadowGray: shadowGray ?? this.shadowGray,
    success: success ?? this.success,
    info: info ?? this.info,
    warning: warning ?? this.warning,
  );

  @override
  ThemeExtension<FaithVisuals> lerp(
    ThemeExtension<FaithVisuals>? other,
    double t,
  ) {
    if (other is! FaithVisuals) return this;
    return FaithVisuals(
      crossIconPath: other.crossIconPath, // No lerp for paths
      doveIconPath: other.doveIconPath,
      ichthysIconPath: other.ichthysIconPath,
      anchorIconPath: other.anchorIconPath,
      crossCompassIconPath: other.crossCompassIconPath,
      symbolColor: Color.lerp(symbolColor, other.symbolColor, t)!,
      glassOpacity: lerpDouble(glassOpacity, other.glassOpacity, t)!,
      glassBlur: lerpDouble(glassBlur, other.glassBlur, t)!,
      sanctuaryBrown: Color.lerp(sanctuaryBrown, other.sanctuaryBrown, t)!,
      parchmentBase: Color.lerp(parchmentBase, other.parchmentBase, t)!,
      antiqueGold: Color.lerp(antiqueGold, other.antiqueGold, t)!,
      morningLight: Color.lerp(morningLight, other.morningLight, t)!,
      candleGlow: Color.lerp(candleGlow, other.candleGlow, t)!,
      stainedGlass: Color.lerp(stainedGlass, other.stainedGlass, t)!,
      midnightStone: Color.lerp(midnightStone, other.midnightStone, t)!,
      warmStone: Color.lerp(warmStone, other.warmStone, t)!,
      softGold: Color.lerp(softGold, other.softGold, t)!,
      candlelight: Color.lerp(candlelight, other.candlelight, t)!,
      emberGlow: Color.lerp(emberGlow, other.emberGlow, t)!,
      twilightBlue: Color.lerp(twilightBlue, other.twilightBlue, t)!,
      graceGreen: Color.lerp(graceGreen, other.graceGreen, t)!,
      wisdomBlue: Color.lerp(wisdomBlue, other.wisdomBlue, t)!,
      compassionRed: Color.lerp(compassionRed, other.compassionRed, t)!,
      hopeAmber: Color.lerp(hopeAmber, other.hopeAmber, t)!,
      moonlitGreen: Color.lerp(moonlitGreen, other.moonlitGreen, t)!,
      starlightBlue: Color.lerp(starlightBlue, other.starlightBlue, t)!,
      emberRed: Color.lerp(emberRed, other.emberRed, t)!,
      lanternAmber: Color.lerp(lanternAmber, other.lanternAmber, t)!,
      inkBlack: Color.lerp(inkBlack, other.inkBlack, t)!,
      scriptureGray: Color.lerp(scriptureGray, other.scriptureGray, t)!,
      whisperGray: Color.lerp(whisperGray, other.whisperGray, t)!,
      parchmentWhite: Color.lerp(parchmentWhite, other.parchmentWhite, t)!,
      candlelightGray: Color.lerp(candlelightGray, other.candlelightGray, t)!,
      shadowGray: Color.lerp(shadowGray, other.shadowGray, t)!,
      success: Color.lerp(success, other.success, t)!,
      info: Color.lerp(info, other.info, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

/// AppThemes provides the light and dark theme configurations for Faith Compass.
///
/// The themes are designed with a Christian aesthetic, using earth tones and gold
/// accents to evoke warmth and spirituality. The light theme "Sanctuary Dawn" is
/// inspired by morning light streaming through cathedral windows, while the dark
/// theme "Midnight Vigil" is inspired by candlelight in a darkened sanctuary.
class AppThemes {
  /// Light theme - "Sanctuary Dawn"
  ///
  /// Inspired by morning light streaming through cathedral windows, evoking
  /// hope, clarity, and new beginnings.
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: sanctuaryBrown,
    scaffoldBackgroundColor: parchmentBase,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: sanctuaryBrown,
      onPrimary: parchmentBase,
      secondary: antiqueGold,
      onSecondary: inkBlack,
      error: compassionRed,
      onError: parchmentBase,
      surface: morningLight,
      onSurface: inkBlack,
      background: parchmentBase,
      onBackground: inkBlack,
      outline: sanctuaryBrown,
      outlineVariant: sanctuaryBrown,
    ),
    textTheme: GoogleFonts.sourceSerif4TextTheme(
      TextTheme(
        displayLarge: displayLarge.copyWith(color: inkBlack),
        displayMedium: displayMedium.copyWith(color: inkBlack),
        displaySmall: displaySmall.copyWith(color: inkBlack),
        headlineLarge: headlineLarge.copyWith(color: inkBlack),
        headlineMedium: headlineMedium.copyWith(color: inkBlack),
        headlineSmall: headlineSmall.copyWith(color: inkBlack),
        titleLarge: titleLarge.copyWith(color: inkBlack),
        titleMedium: titleMedium.copyWith(color: inkBlack),
        titleSmall: titleSmall.copyWith(color: inkBlack),
        bodyLarge: bodyLarge.copyWith(color: inkBlack),
        bodyMedium: bodyMedium.copyWith(color: inkBlack),
        bodySmall: bodySmall.copyWith(color: scriptureGray),
        labelLarge: labelLarge.copyWith(color: inkBlack),
        labelMedium: labelMedium.copyWith(color: inkBlack),
        labelSmall: labelSmall.copyWith(color: scriptureGray),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: parchmentBase,
      foregroundColor: sanctuaryBrown,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: headlineMedium.copyWith(color: sanctuaryBrown),
    ),
    cardTheme: CardThemeData(
      color: morningLight.withValues(alpha: opacityGlassLight),
      elevation: 2,
      shadowColor: sanctuaryBrown.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: sanctuaryBrown,
        foregroundColor: parchmentBase,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        padding: const EdgeInsets.symmetric(horizontal: spacingL, vertical: 14),
        elevation: 2,
        textStyle: labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: sanctuaryBrown,
        side: BorderSide(
          color: sanctuaryBrown.withValues(alpha: 0.3),
          width: 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        padding: const EdgeInsets.symmetric(horizontal: spacingL, vertical: 14),
        textStyle: labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: sanctuaryBrown,
        textStyle: labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: morningLight.withValues(alpha: 0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: BorderSide(color: sanctuaryBrown.withValues(alpha: 0.2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: BorderSide(color: sanctuaryBrown.withValues(alpha: 0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: const BorderSide(color: antiqueGold, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingM,
        vertical: spacingM,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: sanctuaryBrown,
      contentTextStyle: labelLarge.copyWith(color: parchmentBase),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusM),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingM,
        vertical: spacingS,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
    ),
    extensions: [
      FaithVisuals(
        // Christian Symbol Paths
        crossIconPath: 'assets/symbols/cross.svg',
        doveIconPath: 'assets/symbols/dove.svg',
        ichthysIconPath: 'assets/symbols/ichthys.svg',
        anchorIconPath: 'assets/symbols/anchor.svg',
        crossCompassIconPath: 'assets/symbols/cross_comp.svg',
        // Glassmorphism Settings
        symbolColor: sanctuaryBrown.withValues(alpha: opacitySymbol),
        glassOpacity: opacityGlassLight,
        glassBlur: 10.0,
        // Light Theme Color Palette
        sanctuaryBrown: sanctuaryBrown,
        parchmentBase: parchmentBase,
        antiqueGold: antiqueGold,
        morningLight: morningLight,
        candleGlow: candleGlow,
        stainedGlass: stainedGlass,
        // Dark Theme Color Palette (placeholder values for light theme)
        midnightStone: midnightStone,
        warmStone: warmStone,
        softGold: softGold,
        candlelight: candlelight,
        emberGlow: emberGlow,
        twilightBlue: twilightBlue,
        // Semantic Colors - Light Theme
        graceGreen: graceGreen,
        wisdomBlue: wisdomBlue,
        compassionRed: compassionRed,
        hopeAmber: hopeAmber,
        // Semantic Colors - Dark Theme (placeholder values for light theme)
        moonlitGreen: moonlitGreen,
        starlightBlue: starlightBlue,
        emberRed: emberRed,
        lanternAmber: lanternAmber,
        // Text Colors - Light Theme
        inkBlack: inkBlack,
        scriptureGray: scriptureGray,
        whisperGray: whisperGray,
        // Text Colors - Dark Theme (placeholder values for light theme)
        parchmentWhite: parchmentWhite,
        candlelightGray: candlelightGray,
        shadowGray: shadowGray,
        // Custom Semantic Colors (mapped to Material 3 concepts)
        success: graceGreen,
        info: wisdomBlue,
        warning: hopeAmber,
      ),
    ],
  );

  /// Dark theme - "Midnight Vigil"
  ///
  /// Inspired by candlelight in a darkened sanctuary, providing comfort for
  /// evening use while maintaining spiritual warmth.
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: warmStone,
    scaffoldBackgroundColor: midnightStone,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: warmStone,
      onPrimary: midnightStone,
      secondary: softGold,
      onSecondary: midnightStone,
      error: emberRed,
      onError: midnightStone,
      surface: candlelight,
      onSurface: parchmentWhite,
      background: midnightStone,
      onBackground: parchmentWhite,
      outline: warmStone,
      outlineVariant: warmStone,
    ),
    textTheme: GoogleFonts.sourceSerif4TextTheme(
      TextTheme(
        displayLarge: displayLarge.copyWith(color: parchmentWhite),
        displayMedium: displayMedium.copyWith(color: parchmentWhite),
        displaySmall: displaySmall.copyWith(color: parchmentWhite),
        headlineLarge: headlineLarge.copyWith(color: parchmentWhite),
        headlineMedium: headlineMedium.copyWith(color: parchmentWhite),
        headlineSmall: headlineSmall.copyWith(color: parchmentWhite),
        titleLarge: titleLarge.copyWith(color: parchmentWhite),
        titleMedium: titleMedium.copyWith(color: parchmentWhite),
        titleSmall: titleSmall.copyWith(color: parchmentWhite),
        bodyLarge: bodyLarge.copyWith(color: parchmentWhite),
        bodyMedium: bodyMedium.copyWith(color: parchmentWhite),
        bodySmall: bodySmall.copyWith(color: candlelightGray),
        labelLarge: labelLarge.copyWith(color: parchmentWhite),
        labelMedium: labelMedium.copyWith(color: parchmentWhite),
        labelSmall: labelSmall.copyWith(color: candlelightGray),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: midnightStone,
      foregroundColor: warmStone,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: headlineMedium.copyWith(color: warmStone),
    ),
    cardTheme: CardThemeData(
      color: candlelight.withValues(alpha: opacityGlassDark),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: warmStone,
        foregroundColor: midnightStone,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        padding: const EdgeInsets.symmetric(horizontal: spacingL, vertical: 14),
        textStyle: labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: warmStone,
        side: BorderSide(color: warmStone.withValues(alpha: 0.3), width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        padding: const EdgeInsets.symmetric(horizontal: spacingL, vertical: 14),
        textStyle: labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: warmStone,
        textStyle: labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: candlelight.withValues(alpha: 0.4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: BorderSide(color: warmStone.withValues(alpha: 0.2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: BorderSide(color: warmStone.withValues(alpha: 0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: const BorderSide(color: softGold, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingM,
        vertical: spacingM,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: warmStone,
      contentTextStyle: labelLarge.copyWith(color: midnightStone),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusM),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingM,
        vertical: spacingS,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
    ),
    extensions: [
      FaithVisuals(
        // Christian Symbol Paths
        crossIconPath: 'assets/symbols/cross.svg',
        doveIconPath: 'assets/symbols/dove.svg',
        ichthysIconPath: 'assets/symbols/ichthys.svg',
        anchorIconPath: 'assets/symbols/anchor.svg',
        crossCompassIconPath: 'assets/symbols/cross_comp.svg',
        // Glassmorphism Settings
        symbolColor: warmStone.withValues(alpha: opacitySymbol),
        glassOpacity: opacityGlassDark,
        glassBlur: 15.0,
        // Light Theme Color Palette (placeholder values for dark theme)
        sanctuaryBrown: sanctuaryBrown,
        parchmentBase: parchmentBase,
        antiqueGold: antiqueGold,
        morningLight: morningLight,
        candleGlow: candleGlow,
        stainedGlass: stainedGlass,
        // Dark Theme Color Palette
        midnightStone: midnightStone,
        warmStone: warmStone,
        softGold: softGold,
        candlelight: candlelight,
        emberGlow: emberGlow,
        twilightBlue: twilightBlue,
        // Semantic Colors - Light Theme (placeholder values for dark theme)
        graceGreen: graceGreen,
        wisdomBlue: wisdomBlue,
        compassionRed: compassionRed,
        hopeAmber: hopeAmber,
        // Semantic Colors - Dark Theme
        moonlitGreen: moonlitGreen,
        starlightBlue: starlightBlue,
        emberRed: emberRed,
        lanternAmber: lanternAmber,
        // Text Colors - Light Theme (placeholder values for dark theme)
        inkBlack: inkBlack,
        scriptureGray: scriptureGray,
        whisperGray: whisperGray,
        // Text Colors - Dark Theme
        parchmentWhite: parchmentWhite,
        candlelightGray: candlelightGray,
        shadowGray: shadowGray,
        // Custom Semantic Colors (mapped to Material 3 concepts)
        success: moonlitGreen,
        info: starlightBlue,
        warning: lanternAmber,
      ),
    ],
  );
}
