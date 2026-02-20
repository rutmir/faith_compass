/// Health banner widget for displaying API server availability warnings.
///
/// This widget displays a warning banner when the API server is unavailable.
library;

import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/border_radius.dart';
import '../constants/opacity.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../themes/app_themes.dart';

/// Banner widget for displaying health check warnings.
class HealthBanner extends StatelessWidget {
  /// Whether the banner should be visible.
  final bool isVisible;

  /// Optional callback when the dismiss button is tapped.
  final VoidCallback? onDismiss;

  /// Optional callback when the retry button is tapped.
  final VoidCallback? onRetry;

  const HealthBanner({
    super.key,
    required this.isVisible,
    this.onDismiss,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;

    // Only show banner if visible
    if (!isVisible) {
      return const SizedBox.shrink();
    }

    // Get appropriate colors based on theme
    final surfaceColor = isDark
        ? theme.colorScheme.surface
        : visuals.morningLight;
    final warningColor = isDark ? visuals.lanternAmber : visuals.hopeAmber;
    final glassOpacity = isDark ? opacityGlassDark : opacityGlassLight;
    final blurAmount = isDark ? 15.0 : 10.0;

    return Container(
      margin: const EdgeInsets.all(spacingS),
      decoration: BoxDecoration(
        color: surfaceColor.withValues(alpha: glassOpacity),
        borderRadius: BorderRadius.circular(radiusM),
        border: Border.all(
          color: warningColor.withValues(alpha: 0.5),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radiusM),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
          child: Padding(
            padding: const EdgeInsets.all(spacingS),
            child: Row(
              children: [
                Icon(Icons.warning, color: warningColor, size: 20),
                const SizedBox(width: spacingS),
                Expanded(
                  child: Text(
                    l10n.healthCheckServerUnavailable,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(width: spacingS),
                  Column(
                    children: [
                      IconButton(
                        onPressed: onDismiss,
                        icon: const Icon(Icons.close, size: 18),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        splashRadius: 16,
                        tooltip: l10n.dismiss,
                      ),
                      IconButton(
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh, size: 18),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        splashRadius: 16,
                        tooltip: l10n.dismiss,
                      ),
                    ],
                  ),
                ],
                if (onRetry == null) ...[
                  const SizedBox(width: spacingS),
                  IconButton(
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    splashRadius: 16,
                    tooltip: l10n.dismiss,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
