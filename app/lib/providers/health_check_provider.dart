/// Health check provider for managing health check state.
///
/// This provider uses the ChangeNotifier pattern to notify listeners
/// of health status changes.
library;

import 'package:flutter/foundation.dart';

import '../models/health_status.dart';
import '../services/health_check_service.dart';
import '../utils/logger.dart';

/// Provider for health check state management.
class HealthCheckProvider extends ChangeNotifier {
  final HealthCheckService _service;

  HealthStatus? _healthStatus;
  bool _isLoading = false;
  String? _errorMessage;

  /// Creates a new HealthCheckProvider.
  HealthCheckProvider(this._service) {
    _healthStatus = _service.currentStatus;
  }

  /// Current health status.
  HealthStatus? get healthStatus => _healthStatus;

  /// Whether a health check operation is in progress.
  bool get isLoading => _isLoading;

  /// Error message from the last operation.
  String? get errorMessage => _errorMessage;

  /// Whether the API is healthy.
  bool get isHealthy => _healthStatus?.isHealthy ?? false;

  /// Whether the API is unhealthy.
  bool get isUnhealthy => _healthStatus?.isUnhealthy ?? false;

  /// Whether the health status is unknown.
  bool get isUnknown => _healthStatus?.isUnknown ?? true;

  // /// Whether the status is from cache.
  // bool get isUsingCachedStatus => _healthStatus?.isUsingCachedStatus ?? false;

  /// Number of advice requests made (null if unknown).
  int? get adviceCount => _healthStatus?.adviceCount;

  /// Latest app version for the current OS (null if unknown).
  String? get lastAppVersionForCurrentOS =>
      _healthStatus?.lastAppVersionForCurrentOS;

  /// Checks the health of the API.
  ///
  /// Calls the service and notifies listeners of any changes.
  Future<void> checkHealth() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newStatus = await _service.checkHealth();
      if (newStatus != _healthStatus) {
        _healthStatus = newStatus;
        notifyListeners();
      }
    } catch (e, s) {
      _errorMessage = e.toString();
      AppLogger.error('Error checking health: $e', e, s);
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Manually retries the health check.
  ///
  /// Clears any cached status and performs a fresh health check.
  Future<void> retryHealthCheck() async {
    AppLogger.info('Manually retrying health check...');

    // Clear cache to force a fresh check
    // await _service.clearCache();

    // Perform health check
    await checkHealth();
  }

  /// Returns the current health status.
  ///
  /// If no status is available, performs a health check.
  Future<HealthStatus> getHealthStatus() async {
    if (_healthStatus != null) {
      return _healthStatus!;
    }

    await checkHealth();
    return _healthStatus!;
  }

  /// Checks if advice requests should be allowed.
  ///
  /// Returns true if:
  /// - Advice count is less than 3, OR
  /// - User has an active subscription
  Future<bool> shouldAllowAdviceRequests({
    required bool hasActiveSubscription,
  }) async => _service.shouldAllowAdviceRequests(
    hasActiveSubscription: hasActiveSubscription,
  );

  /// Clears the error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clears the cached health status.
  Future<void> clearCache() async {
    // await _service.clearCache();
    _healthStatus = null;
    notifyListeners();
  }

  /// Check if the version update notification was previously dismissed.
  Future<bool> isVersionUpdateDismissed() =>
      _service.isVersionUpdateDismissed();

  /// Handle dismissing the version update notification.
  Future<void> dismissVersionUpdate() => _service.dismissVersionUpdate();

  /// Localy increase adviceCount
  void increaseAdviceCount() {
    if (_healthStatus == null) {
      return;
    }

    _healthStatus = _healthStatus!.copyWith(
      adviceCount: (_healthStatus!.adviceCount ?? 0) + 1,
    );
  }
}
