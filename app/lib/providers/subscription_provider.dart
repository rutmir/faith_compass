/// Subscription provider for managing subscription state.
///
/// This provider uses the ChangeNotifier pattern to notify listeners
/// of subscription status changes.
library;

import 'package:flutter/foundation.dart';

import '../models/subscription_status.dart';
import '../services/subscription_service.dart';
import '../utils/logger.dart';

/// Provider for subscription state management.
class SubscriptionProvider extends ChangeNotifier {
  final SubscriptionService _service;

  SubscriptionStatus _status = SubscriptionStatus(
    state: SubscriptionState.unknown,
    lastVerifiedAt: DateTime.now(),
  );
  bool _isLoading = false;
  String? _errorMessage;

  /// Creates a new SubscriptionProvider.
  SubscriptionProvider(this._service);

  /// Current subscription status.
  SubscriptionStatus get status => _status;

  /// Whether subscription is active.
  bool get isActive => _status.isActive;

  /// Whether subscription is expired.
  bool get isExpired => _status.isExpired;

  /// Whether subscription is pending.
  bool get isPending => _status.isPending;

  /// Whether subscription is cancelled.
  bool get isCancelled => _status.isCancelled;

  /// Whether subscription status is unknown.
  bool get isUnknown => _status.isUnknown;

  /// Whether a loading operation is in progress.
  bool get isLoading => _isLoading;

  /// Error message from the last operation.
  String? get errorMessage => _errorMessage;

  /// Checks subscription status with the billing API.
  Future<void> checkStatus() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newStatus = await _service.checkSubscriptionStatus();
      if (newStatus != _status) {
        _status = newStatus;
        notifyListeners();
      }
    } catch (e, s) {
      _errorMessage = e.toString();
      AppLogger.error('Error checking subscription status: $e', e, s);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Initiates a subscription purchase.
  Future<void> purchaseSubscription(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.purchaseSubscription(productId);
      await checkStatus();
    } catch (e, s) {
      _errorMessage = e.toString();
      AppLogger.error('Error purchasing subscription: $e', e, s);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Restores previously purchased subscriptions.
  Future<void> restorePurchases() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.restorePurchases();
      await checkStatus();
    } catch (e, s) {
      _errorMessage = e.toString();
      AppLogger.error('Error restoring purchases: $e', e, s);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clears the error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Updates the subscription status directly (used by service).
  // void _updateStatus(SubscriptionStatus newStatus) {
  //   _status = newStatus;
  //   notifyListeners();
  // }
}
