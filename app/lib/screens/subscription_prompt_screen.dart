/// Subscription prompt screen for displaying subscription purchase options.
///
/// This screen is shown to users without an active subscription,
/// providing information about subscription benefits and options to purchase.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../components/glass_card.dart';
import '../components/primary_button.dart';
import '../components/secondary_button.dart';
import '../components/symbol_background.dart';
import '../constants/border_radius.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../providers/subscription_provider.dart';
import '../utils/subscription_guard.dart';
import 'advice_history_list_screen.dart';
import 'settings_screen.dart';

/// Screen for prompting users to purchase a subscription.
class SubscriptionPromptScreen extends StatelessWidget {
  /// Route for navigating to this screen.
  static Route route() =>
      MaterialPageRoute(builder: (context) => const SubscriptionPromptScreen());

  const SubscriptionPromptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<SubscriptionProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.subscriptionPromptTitle,
          style: theme.textTheme.headlineMedium,
        ),
        leading: IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          },
        ),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.9),
      ),
      body: Stack(
        children: [
          // Background Symbol (Cross at top left)
          const Positioned.fill(
            child: SymbolBackground(
              symbol: SymbolType.cross,
              position: SymbolPosition.topLeft,
              size: 300,
              opacity: 0.04,
              offset: -50,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (SubscriptionGuard.shouldShowNetworkWarning(
                    provider.status,
                  ))
                    _buildNetworkWarning(context, l10n),
                  const SizedBox(height: spacingL),
                  _buildMessage(context, l10n),
                  const SizedBox(height: spacingL),
                  _buildBenefits(context, l10n),
                  const Spacer(),
                  _buildPurchaseButton(context, l10n, provider),
                  const SizedBox(height: spacingS),
                  _buildRestoreButton(context, l10n, provider),
                  const SizedBox(height: spacingS),
                  _buildHistoryButton(context, l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the network warning banner.
  Widget _buildNetworkWarning(BuildContext context, AppLocalizations l10n) =>
      Container(
        padding: const EdgeInsets.all(spacingS),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(radiusS),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange, size: 24),
            const SizedBox(width: spacingS),
            Expanded(child: Text(l10n.subscriptionNetworkWarning)),
          ],
        ),
      );

  /// Builds the subscription requirement message.
  Widget _buildMessage(BuildContext context, AppLocalizations l10n) =>
      GlassCard(
        padding: const EdgeInsets.all(spacingL),
        borderRadius: radiusM,
        child: Text(
          l10n.subscriptionPromptMessage,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      );

  /// Builds the benefits list section.
  Widget _buildBenefits(BuildContext context, AppLocalizations l10n) =>
      GlassCard(
        padding: const EdgeInsets.all(spacingL),
        borderRadius: radiusM,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.subscriptionPromptBenefits,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: spacingS),
            _buildBenefitItem(context, l10n.subscriptionPromptBenefit1),
            _buildBenefitItem(context, l10n.subscriptionPromptBenefit2),
          ],
        ),
      );

  /// Builds a single benefit item.
  Widget _buildBenefitItem(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        const Icon(Icons.check_circle, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );

  /// Builds the purchase subscription button.
  Widget _buildPurchaseButton(
    BuildContext context,
    AppLocalizations l10n,
    SubscriptionProvider provider,
  ) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeInOut,
    child: PrimaryButton(
      text: l10n.subscriptionPromptPurchaseButton,
      onPressed: provider.isLoading
          ? null
          : () => _handlePurchase(context, provider),
      height: 48,
      borderRadius: radiusS,
      isLoading: provider.isLoading,
    ),
  );

  /// Builds the restore purchases button.
  Widget _buildRestoreButton(
    BuildContext context,
    AppLocalizations l10n,
    SubscriptionProvider provider,
  ) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeInOut,
    child: SecondaryButton(
      text: l10n.subscriptionPromptRestoreButton,
      onPressed: provider.isLoading
          ? null
          : () => _handleRestore(context, provider),
      height: 48,
      borderRadius: radiusS,
    ),
  );

  /// Builds the view history button.
  Widget _buildHistoryButton(BuildContext context, AppLocalizations l10n) =>
      AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: SecondaryButton(
          text: l10n.subscriptionPromptViewHistoryButton,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AdviceHistoryListScreen(),
            ),
          ),
          height: 48,
          borderRadius: radiusS,
        ),
      );

  /// Handles the purchase button press.
  Future<void> _handlePurchase(
    BuildContext context,
    SubscriptionProvider provider,
  ) async {
    try {
      await provider.purchaseSubscription('faith_compass_subscription_premium');
      if (context.mounted && provider.isActive) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.subscriptionPurchaseFailed,
            ),
          ),
        );
      }
    }
  }

  /// Handles the restore purchases button press.
  Future<void> _handleRestore(
    BuildContext context,
    SubscriptionProvider provider,
  ) async {
    try {
      await provider.restorePurchases();
      if (context.mounted && provider.isActive) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.subscriptionRestoreFailed,
            ),
          ),
        );
      }
    }
  }
}
