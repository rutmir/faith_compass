/// Health guard utility for checking health-based access control.
///
/// This utility provides static methods for checking whether the app
/// should show warnings, notifications, or block requests based on health status.
library;

import '../models/health_status.dart';

/// Utility class for health-based access control.
class HealthGuard {
  /// Private constructor to prevent instantiation.
  HealthGuard._();

  static int freeLimit = 15;

  /// Returns true if a health warning should be shown.
  ///
  /// Users with unhealthy status should see a warning.
  static bool shouldShowHealthWarning(HealthStatus? status) =>
      status == null || status.isUnhealthy || status.isUnhealthy;

  /// Returns true if an update notification should be shown.
  ///
  /// Returns true if:
  /// - The latest app version is available for the current OS, AND
  /// - The latest version is newer than the current version
  static bool shouldShowUpdateNotification(
    HealthStatus status,
    String currentVersion,
  ) {
    // No update available if we don't have the latest version info
    if (status.lastAppVersionForCurrentOS == null) {
      return false;
    }

    final latestVersion = status.lastAppVersionForCurrentOS!;

    // Check if latest version is newer than current version
    try {
      return latestVersion.isNewerThan(currentVersion);
    } catch (e) {
      // If version comparison fails, don't show update notification
      return false;
    }
  }

  /// Returns true if advice requests should be blocked.
  ///
  /// Returns true if:
  /// - Advice count is freeLimit or more, AND
  /// - User does not have an active subscription
  static bool shouldBlockAdviceRequests(
    HealthStatus status, {
    required bool hasActiveSubscription,
  }) {
    // Don't block if subscription is active
    if (hasActiveSubscription) {
      return false;
    }

    // Block if advice count is freeLimit or more
    if (status.adviceCount != null && status.adviceCount! >= freeLimit) {
      return true;
    }

    return false;
  }

  /// Returns true if a network warning should be shown.
  ///
  /// Users using cached status should see a network warning.
  static bool shouldShowNetworkWarning(HealthStatus status) =>
      status.isUsingCachedStatus;

  /// Returns true if a loading state should be shown.
  ///
  /// Users with unknown status should see a loading state.
  static bool shouldShowLoading(HealthStatus status) => status.isUnknown;

  /// Returns the number of remaining free advice requests.
  ///
  /// Returns the number of advice requests remaining before the limit is reached.
  /// Returns null if the advice count is unknown.
  static int? getRemainingFreeRequests(HealthStatus status) {
    if (status.adviceCount == null) {
      return null;
    }

    final remaining = freeLimit - status.adviceCount!;
    return remaining > 0 ? remaining : 0;
  }

  /// Returns true if the user has reached the free advice limit.
  ///
  /// Returns true if advice count is freeLimit or more.
  static bool hasReachedFreeLimit(HealthStatus status) =>
      status.adviceCount != null && status.adviceCount! >= freeLimit;
}
