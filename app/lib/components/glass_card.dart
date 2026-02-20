import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/border_radius.dart';
import '../constants/opacity.dart';
import '../constants/spacing.dart';
import '../themes/app_themes.dart';

/// A glassmorphism card component with a subtle, ethereal appearance.
///
/// This component creates a glass-like effect with a semi-transparent background,
/// subtle border, and blur effect. It's perfect for displaying content with
/// Christian symbol backgrounds, creating a reverent and sacred atmosphere.
///
/// Example usage:
/// ```dart
/// GlassCard(
///   child: YourContent(),
///   padding: EdgeInsets.all(20),
///   borderRadius: 24,
/// )
/// ```
class GlassCard extends StatelessWidget {
  /// The child widget to display inside the card.
  final Widget child;

  /// The padding inside the card. Defaults to [spacingM] (16px).
  final EdgeInsetsGeometry? padding;

  /// The border radius of the card. Defaults to [radiusXL] (24px).
  final double borderRadius;

  /// The margin around the card. Defaults to zero.
  final EdgeInsetsGeometry margin;

  /// The width of the card. If null, the card takes available width.
  final double? width;

  /// The height of the card. If null, the card takes available height.
  final double? height;

  /// Whether to apply elevation shadow. Defaults to true.
  final bool withElevation;

  /// Creates a glassmorphism card.
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = radiusXL,
    this.margin = EdgeInsets.zero,
    this.width,
    this.height,
    this.withElevation = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;

    // Get appropriate colors based on theme
    final surfaceColor = isDark
        ? theme.colorScheme.surface
        : visuals.morningLight;
    final primaryColor = isDark ? visuals.warmStone : visuals.sanctuaryBrown;
    final glassOpacity = isDark ? opacityGlassDark : opacityGlassLight;
    final blurAmount = isDark ? 15.0 : 10.0;

    return Container(
      margin: margin,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: surfaceColor.withValues(alpha: glassOpacity),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: primaryColor.withValues(alpha: opacityBorder * 1.5),
          width: 1.2,
        ),
        boxShadow: withElevation && !isDark
            ? [
                BoxShadow(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(spacingM),
            child: child,
          ),
        ),
      ),
    );
  }
}
