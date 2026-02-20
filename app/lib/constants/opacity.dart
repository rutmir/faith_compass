/// Opacity constants for the Faith Compass Christian UI design system.
///
/// This file defines the opacity values used throughout the application,
/// ensuring consistent transparency and creating visual depth.
///
/// Opacity is used strategically to create hierarchy, depth, and subtle
/// visual effects while maintaining readability and accessibility.

/// Symbol opacity (0.05 or 5%).
/// Used for Christian symbol background watermarks, such as:
/// - Cross, Dove, Ichthys, Anchor symbols as background elements
/// - Decorative accents in headers and footers
/// - Empty state illustrations
/// - Loading state backgrounds
///
/// This subtle opacity ensures symbols create atmosphere without
/// interfering with content readability.
const double opacitySymbol = 0.05;

/// Glass opacity for light theme (0.1 or 10%).
/// Used for glassmorphism effects in light theme, such as:
/// - Glass card backgrounds
/// - Elevated surface overlays
/// - Modal backdrops
/// - Navigation bar backgrounds
///
/// Creates a subtle, ethereal effect that feels reverent and sacred.
const double opacityGlassLight = 0.1;

/// Glass opacity for dark theme (0.2 or 20%).
/// Used for glassmorphism effects in dark theme, such as:
/// - Glass card backgrounds
/// - Elevated surface overlays
/// - Modal backdrops
/// - Navigation bar backgrounds
///
/// Higher opacity in dark theme ensures adequate contrast and visibility.
const double opacityGlassDark = 0.2;

/// Border opacity (0.1 or 10%).
/// Used for subtle borders and dividers, such as:
/// - Card borders
/// - Section dividers
/// - Input field borders
/// - Container outlines
///
/// Creates subtle separation without harsh visual lines.
const double opacityBorder = 0.1;

/// Disabled opacity (0.5 or 50%).
/// Used for disabled states and inactive elements, such as:
/// - Disabled buttons
/// - Inactive icons
/// - Disabled form fields
/// - Placeholder content
///
/// Provides clear visual feedback for non-interactive elements.
const double opacityDisabled = 0.5;
