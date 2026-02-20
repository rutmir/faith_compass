import 'package:flutter/material.dart';

/// Typography scale for the Faith Compass Christian UI design system.
///
/// This file defines the typography system using Source Serif 4 font family,
/// which provides classic elegance evoking traditional scripture typography
/// while maintaining excellent readability on digital screens.
///
/// The typography scale follows Material Design 3 guidelines with custom
/// adjustments to support the Christian aesthetic and multi-language support
/// (English, Spanish, French, Russian).

// ============================================================================
// DISPLAY TYPOGRAPHY - Sacred Text
// ============================================================================

/// Display Large - Largest display text for sacred passages and hero content.
/// Used for prominent scripture quotes or inspirational messages.
///
/// - Font Size: 57px
/// - Weight: Regular (400)
/// - Letter Spacing: -0.25
/// - Height: 1.12
const TextStyle displayLarge = TextStyle(
  fontSize: 57,
  fontWeight: FontWeight.w400,
  letterSpacing: -0.25,
  height: 1.12,
);

/// Display Medium - Medium display text for section headers.
/// Used for major section titles and featured content.
///
/// - Font Size: 45px
/// - Weight: Regular (400)
/// - Height: 1.16
const TextStyle displayMedium = TextStyle(
  fontSize: 45,
  fontWeight: FontWeight.w400,
  height: 1.16,
);

/// Display Small - Small display text for card headers.
/// Used for card titles and prominent labels.
///
/// - Font Size: 36px
/// - Weight: Regular (400)
/// - Height: 1.22
const TextStyle displaySmall = TextStyle(
  fontSize: 36,
  fontWeight: FontWeight.w400,
  height: 1.22,
);

// ============================================================================
// HEADLINE TYPOGRAPHY - Section Titles
// ============================================================================

/// Headline Large - Largest headline for app bar and main headers.
/// Used for the app title and primary navigation headers.
///
/// - Font Size: 32px
/// - Weight: Bold (700)
/// - Height: 1.25
const TextStyle headlineLarge = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.bold,
  height: 1.25,
);

/// Headline Medium - Medium headline for page titles.
/// Used for screen titles and major section headers.
///
/// - Font Size: 24px
/// - Weight: Bold (700)
/// - Height: 1.30
const TextStyle headlineMedium = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.bold,
  height: 1.30,
);

/// Headline Small - Small headline for card headers.
/// Used for card headers, section titles, and subsections.
///
/// - Font Size: 20px
/// - Weight: SemiBold (600)
/// - Height: 1.35
const TextStyle headlineSmall = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w600,
  height: 1.35,
);

// ============================================================================
// TITLE TYPOGRAPHY - Card Titles, Navigation
// ============================================================================

/// Title Large - Large title for prominent labels.
/// Used for navigation items and prominent card titles.
///
/// - Font Size: 22px
/// - Weight: SemiBold (600)
/// - Height: 1.40
const TextStyle titleLarge = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.w600,
  height: 1.40,
);

/// Title Medium - Medium title for list items and cards.
/// Used for list item titles, card titles, and navigation labels.
///
/// - Font Size: 16px
/// - Weight: Medium (500)
/// - Letter Spacing: 0.15
/// - Height: 1.50
const TextStyle titleMedium = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.15,
  height: 1.50,
);

/// Title Small - Small title for secondary labels.
/// Used for secondary labels, tags, and small card titles.
///
/// - Font Size: 14px
/// - Weight: Medium (500)
/// - Letter Spacing: 0.10
/// - Height: 1.43
const TextStyle titleSmall = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.10,
  height: 1.43,
);

// ============================================================================
// BODY TYPOGRAPHY - Content Text
// ============================================================================

/// Body Large - Large body text for main content.
/// Used for advice content, descriptions, and primary body text.
///
/// - Font Size: 18px
/// - Weight: Regular (400)
/// - Letter Spacing: 0.50
/// - Height: 1.50
const TextStyle bodyLarge = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.50,
  height: 1.50,
);

/// Body Medium - Medium body text for standard content.
/// Used for descriptions, content, and standard body text.
///
/// - Font Size: 16px
/// - Weight: Regular (400)
/// - Letter Spacing: 0.25
/// - Height: 1.50
const TextStyle bodyMedium = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.25,
  height: 1.50,
);

/// Body Small - Small body text for captions.
/// Used for metadata, timestamps, and tertiary information.
///
/// - Font Size: 14px
/// - Weight: Regular (400)
/// - Letter Spacing: 0.40
/// - Height: 1.40
const TextStyle bodySmall = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.40,
  height: 1.40,
);

// ============================================================================
// LABEL TYPOGRAPHY - Buttons, Tags
// ============================================================================

/// Label Large - Large label for primary buttons.
/// Used for button text and prominent labels.
///
/// - Font Size: 14px
/// - Weight: Medium (500)
/// - Letter Spacing: 0.10
/// - Height: 1.43
const TextStyle labelLarge = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.10,
  height: 1.43,
);

/// Label Medium - Medium label for secondary buttons.
/// Used for secondary button text and medium labels.
///
/// - Font Size: 12px
/// - Weight: Medium (500)
/// - Letter Spacing: 0.50
/// - Height: 1.33
const TextStyle labelMedium = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.50,
  height: 1.33,
);

/// Label Small - Small label for tags and status indicators.
/// Used for status indicators, tags, and small labels.
///
/// - Font Size: 11px
/// - Weight: Medium (500)
/// - Letter Spacing: 0.50
/// - Height: 1.45
const TextStyle labelSmall = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.50,
  height: 1.45,
);
