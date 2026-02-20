/// Subscription guard utility for checking subscription-based access control.
///
/// This utility provides static methods for checking whether a user
/// has permission to perform certain actions based on their subscription status.
library;

import '../models/subscription_status.dart';

/// Utility class for subscription-based access control.
class SubscriptionGuard {
  /// Private constructor to prevent instantiation.
  SubscriptionGuard._();

  /// Returns true if the user can create a new question.
  ///
  /// Users with an active subscription can create questions.
  static bool canCreateQuestion(SubscriptionStatus status) => status.isActive;

  /// Returns true if the user can view advice history.
  ///
  /// All users can view their advice history regardless of subscription status.
  static bool canViewAdviceHistory(SubscriptionStatus status) => true;

  /// Returns true if the user can view detailed advice.
  ///
  /// All users can view detailed advice regardless of subscription status.
  static bool canViewDetailedAdvice(SubscriptionStatus status) => true;

  /// Returns true if the user should be shown the subscription prompt.
  ///
  /// Users without an active subscription should be shown the prompt.
  static bool shouldShowSubscriptionPrompt(SubscriptionStatus status) =>
      !status.isActive && !status.isPending;

  /// Returns true if the user should be shown a loading state.
  ///
  /// Users with unknown status should see a loading state.
  static bool shouldShowLoading(SubscriptionStatus status) => status.isUnknown;

  /// Returns true if the user should be shown a network warning.
  ///
  /// Users using cached status should see a network warning.
  static bool shouldShowNetworkWarning(SubscriptionStatus status) =>
      status.isUsingCachedStatus;
}
