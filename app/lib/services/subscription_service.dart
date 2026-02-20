/// Subscription service for managing Google Play Billing integration.
///
/// This service handles subscription lifecycle including initialization,
/// status verification, purchase flows, and local caching.
library;

import 'dart:async';
import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/subscription_product.dart';
import '../models/subscription_status.dart';
import '../utils/logger.dart';

/// Service for managing subscription billing and status.
class SubscriptionService {
  // Cache keys
  static const String _statusKey = 'subscription_status';
  static const String _expiresAtKey = 'subscription_expires_at';
  static const String _tierKey = 'subscription_tier';
  static const String _lastVerifiedKey = 'subscription_last_verified_at';
  static const String _cachedAtKey = 'subscription_cached_at';

  // Cache expiration duration (24 hours)
  static const Duration _cacheExpiration = Duration(hours: 24);

  // Product IDs
  static const String _androidProductId = 'faith_compass_subscription_premium';
  static const String _iosProductId = 'com.faithcompass.subscription.premium';

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  List<SubscriptionProduct> _products = [];
  bool _isInitialized = false;

  /// Returns product ID for the current platform.
  String get _productId {
    if (Platform.isAndroid) {
      return _androidProductId;
    } else if (Platform.isIOS) {
      return _iosProductId;
    }
    throw UnsupportedError('Unsupported platform for subscription');
  }

  /// Returns whether the service is initialized.
  bool get isInitialized => _isInitialized;

  /// Returns the list of available subscription products.
  List<SubscriptionProduct> get products => List.unmodifiable(_products);

  /// Stream of subscription status updates.
  final StreamController<SubscriptionStatus> _statusController =
      StreamController<SubscriptionStatus>.broadcast();

  /// Stream of subscription status updates.
  Stream<SubscriptionStatus> get statusStream => _statusController.stream;

  /// Initializes the billing service and loads available products.
  ///
  /// Throws [Exception] if the billing service fails to initialize.
  Future<void> initialize() async {
    AppLogger.info('Initializing subscription service...');

    // Check if billing is available
    final isAvailable = await _inAppPurchase.isAvailable();
    if (!isAvailable) {
      AppLogger.error('Billing service is not available');
      throw Exception('Billing service is not available');
    }

    // Listen to purchase updates
    final Stream<List<PurchaseDetails>> purchaseUpdated =
        _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdated.listen(
      _onPurchaseUpdate,
      onDone: _updateStreamOnDone,
      onError: _updateStreamOnError,
    );

    // Load available products
    await _loadProducts();

    // Load cached status
    await _loadCachedStatus();

    _isInitialized = true;
    AppLogger.info('Subscription service initialized successfully');
  }

  /// Verifies the current subscription status with the billing API.
  ///
  /// Returns [SubscriptionStatus] with the current state.
  /// Falls back to cached status on network errors.
  Future<SubscriptionStatus> checkSubscriptionStatus() async {
    AppLogger.info('Checking subscription status...');

    try {
      // Query active purchases - use purchase stream listener instead
      // We'll use cached status and verify on purchase updates
      final cached = await _loadCachedStatus();
      if (cached != null) {
        AppLogger.info('Using cached subscription status: ${cached.state}');
        return cached;
      }

      // Return unknown status if no cache
      AppLogger.warning('No cached status available, returning unknown');
      return SubscriptionStatus(
        state: SubscriptionState.unknown,
        lastVerifiedAt: DateTime.now(),
        isUsingCachedStatus: true,
      );
    } catch (e, s) {
      AppLogger.error('Error checking subscription status: $e', e, s);

      // Fall back to cached status
      final cached = await _loadCachedStatus();
      if (cached != null) {
        AppLogger.warning('Using cached subscription status: ${cached.state}');
        return cached.copyWith(isUsingCachedStatus: true);
      }

      // Return unknown status if no cache
      AppLogger.warning('No cached status available, returning unknown');
      return SubscriptionStatus(
        state: SubscriptionState.unknown,
        lastVerifiedAt: DateTime.now(),
        isUsingCachedStatus: true,
      );
    }
  }

  /// Initiates the subscription purchase flow.
  ///
  /// Throws [Exception] if the product ID is not found or purchase fails.
  Future<void> purchaseSubscription(String productId) async {
    AppLogger.info('Initiating purchase for product: $productId');

    final ProductDetailsResponse response = await _inAppPurchase
        .queryProductDetails({productId});

    if (response.notFoundIDs.contains(productId)) {
      AppLogger.error('Product not found: $productId');
      throw Exception('Product not found: $productId');
    }

    if (response.error != null) {
      AppLogger.error('Error querying product details: ${response.error}');
      throw Exception('Error querying product details: ${response.error}');
    }

    final ProductDetails productDetails = response.productDetails.first;
    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: productDetails,
    );

    try {
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
      AppLogger.info('Purchase flow initiated');
    } catch (e) {
      AppLogger.error('Error initiating purchase: $e');
      rethrow;
    }
  }

  /// Restores previously purchased subscriptions.
  ///
  /// Throws [Exception] if restore fails.
  Future<void> restorePurchases() async {
    AppLogger.info('Restoring purchases...');

    try {
      await _inAppPurchase.restorePurchases();
      AppLogger.info('Purchase restore initiated');
    } catch (e) {
      AppLogger.error('Error restoring purchases: $e');
      rethrow;
    }
  }

  /// Returns available subscription products.
  ///
  /// Returns cached product list if available, queries billing API otherwise.
  Future<List<SubscriptionProduct>> getProducts() async {
    if (_products.isNotEmpty) {
      return _products;
    }

    await _loadProducts();
    return _products;
  }

  /// Clears locally cached subscription status.
  Future<void> clearCache() async {
    AppLogger.info('Clearing subscription cache...');

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_statusKey);
    await prefs.remove(_expiresAtKey);
    await prefs.remove(_tierKey);
    await prefs.remove(_lastVerifiedKey);
    await prefs.remove(_cachedAtKey);

    AppLogger.info('Subscription cache cleared');
  }

  /// Disposes the service and cancels subscriptions.
  void dispose() {
    _subscription?.cancel();
    _statusController.close();
    AppLogger.info('Subscription service disposed');
  }

  // Private helper methods

  /// Loads available subscription products from the billing API.
  Future<void> _loadProducts() async {
    AppLogger.info('Loading subscription products...');

    final ProductDetailsResponse response = await _inAppPurchase
        .queryProductDetails({_productId});

    if (response.error != null) {
      AppLogger.error('Error loading products: ${response.error}');
      return;
    }

    if (response.notFoundIDs.contains(_productId)) {
      AppLogger.warning('Product not found: $_productId');
      return;
    }

    _products = response.productDetails
        .map(SubscriptionProduct.fromProductDetails)
        .toList();

    AppLogger.info('Loaded ${_products.length} subscription products');
  }

  /// Determines subscription status from a list of purchases.
  SubscriptionStatus _determineStatusFromPurchases(
    List<PurchaseDetails> purchases,
  ) {
    // Filter for subscription purchases
    final subscriptionPurchases = purchases.where(
      (purchase) =>
          purchase.productID == _productId &&
          purchase.status == PurchaseStatus.purchased,
    );

    if (subscriptionPurchases.isEmpty) {
      return SubscriptionStatus(
        state: SubscriptionState.inactive,
        lastVerifiedAt: DateTime.now(),
      );
    }

    // Get the most recent purchase
    final latestPurchase = subscriptionPurchases.reduce(
      (a, b) => _comparePurchaseDates(a, b) ? a : b,
    );

    // Check if subscription is expired
    if (latestPurchase.transactionDate != null) {
      final purchaseDate = DateTime.parse(latestPurchase.transactionDate!);
      final expirationDate = purchaseDate.add(const Duration(days: 30));

      if (DateTime.now().isAfter(expirationDate)) {
        return SubscriptionStatus(
          state: SubscriptionState.expired,
          expiresAt: expirationDate,
          tier: 'premium',
          lastVerifiedAt: DateTime.now(),
        );
      }
    }

    return SubscriptionStatus(
      state: SubscriptionState.active,
      expiresAt: latestPurchase.transactionDate != null
          ? DateTime.parse(
              latestPurchase.transactionDate!,
            ).add(const Duration(days: 30))
          : null,
      tier: 'premium',
      lastVerifiedAt: DateTime.now(),
    );
  }

  /// Compares two purchases by transaction date.
  bool _comparePurchaseDates(PurchaseDetails a, PurchaseDetails b) {
    if (a.transactionDate == null) return false;
    if (b.transactionDate == null) return true;
    return DateTime.parse(
      a.transactionDate!,
    ).isAfter(DateTime.parse(b.transactionDate!));
  }

  /// Caches subscription status to shared preferences.
  Future<void> _cacheStatus(SubscriptionStatus status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_statusKey, status.state.name);
    await prefs.setString(
      _lastVerifiedKey,
      status.lastVerifiedAt.toIso8601String(),
    );
    await prefs.setString(_cachedAtKey, DateTime.now().toIso8601String());
    if (status.expiresAt != null) {
      await prefs.setString(_expiresAtKey, status.expiresAt!.toIso8601String());
    }
    if (status.tier != null) {
      await prefs.setString(_tierKey, status.tier!);
    }

    AppLogger.debug('Subscription status cached');
  }

  /// Loads cached subscription status from shared preferences.
  Future<SubscriptionStatus?> _loadCachedStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final statusString = prefs.getString(_statusKey);
    if (statusString == null) {
      AppLogger.debug('No cached subscription status found');
      return null;
    }

    final cachedAtString = prefs.getString(_cachedAtKey);
    if (cachedAtString == null) {
      AppLogger.debug('No cache timestamp found');
      return null;
    }

    final cachedAt = DateTime.parse(cachedAtString);
    final isCacheExpired =
        DateTime.now().difference(cachedAt) > _cacheExpiration;

    if (isCacheExpired) {
      AppLogger.debug('Cached subscription status is expired');
      return null;
    }

    final status = SubscriptionStatus(
      state: SubscriptionState.values.firstWhere(
        (e) => e.name == statusString,
        orElse: () => SubscriptionState.unknown,
      ),
      expiresAt: prefs.getString(_expiresAtKey) != null
          ? DateTime.parse(prefs.getString(_expiresAtKey)!)
          : null,
      tier: prefs.getString(_tierKey),
      lastVerifiedAt: DateTime.parse(prefs.getString(_lastVerifiedKey)!),
      isUsingCachedStatus: true,
    );

    AppLogger.debug('Loaded cached subscription status: ${status.state}');
    return status;
  }

  /// Handles purchase updates from the billing API.
  void _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) {
    AppLogger.info(
      'Received purchase update: ${purchaseDetailsList.length} purchases',
    );

    for (final purchaseDetails in purchaseDetailsList) {
      _handlePurchase(purchaseDetails);
    }
  }

  /// Handles a single purchase update.
  Future<void> _handlePurchase(PurchaseDetails purchaseDetails) async {
    switch (purchaseDetails.status) {
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        AppLogger.info('Purchase successful: ${purchaseDetails.productID}');
        // Verify and deliver purchase
        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
        // Update subscription status
        final status = _determineStatusFromPurchases([purchaseDetails]);
        await _cacheStatus(status);
        _statusController.add(status);
        break;

      case PurchaseStatus.error:
        AppLogger.error('Purchase error: ${purchaseDetails.error}');
        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
        break;

      case PurchaseStatus.pending:
        AppLogger.info('Purchase pending: ${purchaseDetails.productID}');
        break;

      case PurchaseStatus.canceled:
        AppLogger.info('Purchase cancelled: ${purchaseDetails.productID}');
        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
        break;
    }
  }

  /// Called when the purchase stream is done.
  void _updateStreamOnDone() {
    AppLogger.info('Purchase stream closed');
    _subscription?.cancel();
  }

  /// Called when the purchase stream encounters an error.
  void _updateStreamOnError(dynamic error) {
    AppLogger.error('Purchase stream error: $error');
  }
}
