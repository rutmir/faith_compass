import 'package:flutter/material.dart';

import '../constants/spacing.dart';
import '../themes/app_themes.dart';
import '../themes/app_typography.dart';

/// Reusable section header with optional icon.
///
/// This component displays a section header with an optional icon
/// and text, providing consistent styling for section titles
/// throughout the app.
///
/// Example usage:
/// ```dart
/// SectionHeader(
///   icon: Icons.palette_outlined,
///   title: 'Theme',
/// )
/// ```
class SectionHeader extends StatelessWidget {
  /// The optional icon to display before the title.
  final IconData? icon;

  /// The title text to display.
  final String title;

  /// The spacing between icon and text. Defaults to [spacingS] (8px).
  final double spacing;

  /// The left margin. Defaults to [spacingS] (8px).
  final double marginLeft;

  /// The bottom margin. Defaults to [spacingS] (8px).
  final double marginBottom;

  /// The icon size. Defaults to 20px.
  final double iconSize;

  /// The semantic label for accessibility.
  final String? semanticLabel;

  /// Creates a section header.
  const SectionHeader({
    super.key,
    this.icon,
    required this.title,
    this.spacing = spacingS,
    this.marginLeft = spacingS,
    this.marginBottom = spacingS,
    this.iconSize = 20.0,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;

    // Get appropriate colors based on theme
    final primaryColor = isDark ? visuals.warmStone : visuals.sanctuaryBrown;

    return Semantics(
      header: true,
      label: semanticLabel ?? title,
      excludeSemantics: true,
      child: Container(
        margin: EdgeInsets.only(left: marginLeft, bottom: marginBottom),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: iconSize, color: primaryColor),
              SizedBox(width: spacing),
            ],
            Text(
              title,
              style: titleMedium.copyWith(
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
