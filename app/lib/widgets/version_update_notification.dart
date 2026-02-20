/// Version update notification widget for displaying app update alerts.
///
/// This widget displays a notification when a new app version is available.
library;

import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/border_radius.dart';
import '../constants/opacity.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../themes/app_themes.dart';

/// Notification widget for displaying version update alerts.
class VersionUpdateNotification extends StatelessWidget {
  /// Whether the notification should be visible.
  final bool isVisible;

  /// The current app version.
  final String currentVersion;

  /// The new available version.
  final String newVersion;

  /// Optional callback when the dismiss button is tapped.
  final VoidCallback? onDismiss;

  /// Optional callback when the update button is tapped.
  final VoidCallback? onUpdate;

  const VersionUpdateNotification({
    super.key,
    required this.isVisible,
    required this.currentVersion,
    required this.newVersion,
    this.onDismiss,
    this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;

    // Only show notification if visible
    if (!isVisible) {
      return const SizedBox.shrink();
    }

    // Get appropriate colors based on theme
    final surfaceColor = isDark
        ? theme.colorScheme.surface
        : visuals.morningLight;
    final infoColor = isDark ? visuals.starlightBlue : visuals.wisdomBlue;
    final glassOpacity = isDark ? opacityGlassDark : opacityGlassLight;
    final blurAmount = isDark ? 15.0 : 10.0;

    return Container(
      margin: const EdgeInsets.all(spacingS),
      decoration: BoxDecoration(
        color: surfaceColor.withValues(alpha: glassOpacity),
        borderRadius: BorderRadius.circular(radiusM),
        border: Border.all(color: infoColor.withValues(alpha: 0.5), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radiusM),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
          child: Padding(
            padding: const EdgeInsets.all(spacingS),
            child: Row(
              children: [
                Icon(Icons.system_update, color: infoColor, size: 20),
                const SizedBox(width: spacingS),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.versionUpdateAvailable,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.versionUpdateDetails(currentVersion, newVersion),
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onUpdate != null) ...[
                  const SizedBox(width: spacingS),
                  TextButton(
                    onPressed: onUpdate,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: spacingS),
                      minimumSize: const Size(48, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(l10n.versionUpdateButton),
                  ),
                ],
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
            ),
          ),
        ),
      ),
    );
  }
}
