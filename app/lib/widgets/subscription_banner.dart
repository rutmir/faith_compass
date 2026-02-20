/// Subscription banner widget for displaying network warnings.
///
/// This widget displays a warning banner when subscription status
/// is being used from cache due to network issues.
library;

import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../models/subscription_status.dart';
import '../themes/app_themes.dart';
import '../utils/subscription_guard.dart';

/// Banner widget for displaying subscription-related warnings.
class SubscriptionBanner extends StatelessWidget {
  /// The subscription status to check.
  final SubscriptionStatus status;

  /// Optional callback when the retry button is tapped.
  final VoidCallback? onRetry;

  const SubscriptionBanner({super.key, required this.status, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;

    // Only show banner if network warning should be displayed
    if (!SubscriptionGuard.shouldShowNetworkWarning(status)) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: visuals.warning.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: visuals.warning.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: visuals.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.subscriptionNetworkWarning,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(48, 36),
              ),
              child: Text(l10n.subscriptionRetryButton),
            ),
          ],
        ],
      ),
    );
  }
}
