/// Health check service for monitoring API health and reporting errors.
///
/// This service provides health check functionality for the API,
/// including checking the health endpoint, reporting errors to the support server,
/// and managing health status with exponential backoff for retries.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/health_status.dart';
import '../utils/health_guard.dart';
import '../utils/logger.dart';
import 'preference_service.dart';

/// Service for health checking and error reporting.
class HealthCheckService {
  // Singleton pattern
  static final HealthCheckService _instance = HealthCheckService._internal();
  factory HealthCheckService() => _instance;
  HealthCheckService._internal();

  // HTTP client
  final http.Client _client = http.Client();

  // Cache keys
  // static const String _healthStatusKey = 'health_status';
  // static const String _healthStatusCachedAtKey = 'health_status_cached_at';
  static const String _versionUpdateDismissedKey = 'version_update_dismissed';

  // Cache expiration duration (5 minutes)
  // static const Duration _cacheExpiration = Duration(minutes: 5);

  // Retry configuration
  static const int _maxRetries = 3;
  static const Duration _initialRetryDelay = Duration(seconds: 1);
  static const Duration _maxRetryDelay = Duration(seconds: 30);

  // Current health status
  HealthStatus? _currentStatus;

  // Retry delay for exponential backoff
  Duration _currentRetryDelay = _initialRetryDelay;

  // Whether the service is initialized
  // bool _isInitialized = false;

  /// Returns whether the service is initialized.
  // bool get isInitialized => _isInitialized;

  /// Returns the current health status.
  HealthStatus? get currentStatus => _currentStatus;

  /// Returns the API base URL from environment variables.
  static const String _apiBaseUrl = 'https://api.roex.pro';

  /// Returns the API key from environment variables.
  String get _apiKey => dotenv.env['ADVICE_API_KEY']!;

  // /// Initializes the health check service.
  // ///
  // /// Loads cached health status if available.
  // Future<void> initialize() async {
  //   AppLogger.info('Initializing health check service...');
  //
  //   try {
  //     await _loadCachedStatus();
  //     _isInitialized = true;
  //     AppLogger.info('Health check service initialized successfully');
  //   } catch (e, s) {
  //     AppLogger.error('Error initializing health check service: $e', e, s);
  //     rethrow;
  //   }
  // }

  /// Checks the health of the API.
  ///
  /// Makes a request to the health endpoint and returns the health status.
  /// Implements exponential backoff for retries on failure.
  Future<HealthStatus> checkHealth() async {
    try {
      final response = await _performHealthCheck();

      // Reset retry delay on success
      _currentRetryDelay = _initialRetryDelay;

      // Create health status
      final status = await _createHealthStatusFromResponse(response);

      // Cache the status
      // await _cacheStatus(status);

      _currentStatus = status;

      return status;
    } catch (e, s) {
      AppLogger.fatal('Error checking health: $e', e, s);

      // Fall back to cached status
      // final cached = await _loadCachedStatus();
      // if (cached != null) {
      //   AppLogger.warning('Using cached health status: ${cached.state}');
      //   _currentStatus = cached.copyWith(isUsingCachedStatus: true);
      //
      //   return _currentStatus!;
      // }

      // Return unknown status if no cache
      AppLogger.warning('No cached status available, returning unknown');
      final unknownStatus = HealthStatus(
        state: HealthState.unknown,
        lastCheckedAt: DateTime.now(),
        isUsingCachedStatus: true,
      );
      _currentStatus = unknownStatus;

      return unknownStatus;
    }
  }

  /// Returns the current health status.
  ///
  /// If no status is available, performs a health check.
  Future<HealthStatus> getHealthStatus() async {
    if (_currentStatus != null) {
      return _currentStatus!;
    }

    return await checkHealth();
  }

  /// Checks if advice requests should be allowed.
  ///
  /// Returns true if:
  /// - Advice count is less than freeLimit, OR
  /// - User has an active subscription
  Future<bool> shouldAllowAdviceRequests({
    required bool hasActiveSubscription,
  }) async {
    final status = await getHealthStatus();

    // Allow if subscription is active
    if (hasActiveSubscription) {
      return true;
    }

    // Allow if advice count is less than freeLimit
    if (status.adviceCount == null ||
        status.adviceCount! < HealthGuard.freeLimit) {
      return true;
    }

    return false;
  }

  /// Clears the cached health status.
  // Future<void> clearCache() async {
  //   AppLogger.info('Clearing health status cache...');
  //
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.remove(_healthStatusKey);
  //   await prefs.remove(_healthStatusCachedAtKey);
  //
  //   _currentStatus = null;
  //   AppLogger.info('Health status cache cleared');
  // }

  /// Disposes the service and closes the HTTP client.
  void dispose() {
    _client.close();
    AppLogger.info('Health check service disposed');
  }

  // Private helper methods

  /// Performs the actual health check with exponential backoff.
  Future<HealthCheckResponse> _performHealthCheck() async {
    int attempt = 0;

    while (attempt < _maxRetries) {
      try {
        final url = Uri.parse('$_apiBaseUrl/api/v1/bible/health');
        final appVersion = await _getAppVersion();
        final deviceId = await PreferenceService().getDeviceId();

        AppLogger.info(
          'Health check attempt ${attempt + 1}/$_maxRetries with device ID: $deviceId',
        );

        final response = await _client.get(
          url,
          headers: {
            'Content-Type': 'application/json',
            'x-api-key': _apiKey,
            'x-app-version': appVersion,
            'x-device-id': deviceId,
          },
        );

        if (response.statusCode == 200) {
          final data = _parseJsonResponse(response.body);
          return HealthCheckResponse.fromJson(data);
        } else {
          throw Exception(
            'Health check failed with status code: ${response.statusCode}',
          );
        }
      } catch (e) {
        attempt++;
        AppLogger.warning('Health check attempt $attempt failed: $e');

        if (attempt >= _maxRetries) {
          rethrow;
        }

        // Exponential backoff
        AppLogger.info('Retrying health check in $_currentRetryDelay...');
        await Future.delayed(_currentRetryDelay);

        // Increase delay for next retry (exponential backoff)
        _currentRetryDelay = Duration(
          milliseconds: (_currentRetryDelay.inMilliseconds * 2).clamp(
            _initialRetryDelay.inMilliseconds,
            _maxRetryDelay.inMilliseconds,
          ),
        );
      }
    }

    throw Exception('Health check failed after $_maxRetries attempts');
  }

  /// Creates a HealthStatus from a HealthCheckResponse.
  Future<HealthStatus> _createHealthStatusFromResponse(
    HealthCheckResponse response,
  ) async {
    String? lastAppVersionForCurrentOS;

    if (Platform.isAndroid && response.lastAppVersion.android != null) {
      lastAppVersionForCurrentOS = response.lastAppVersion.android;
    } else if (Platform.isIOS && response.lastAppVersion.ios != null) {
      lastAppVersionForCurrentOS = response.lastAppVersion.ios;
    }

    return HealthStatus(
      state: HealthState.healthy,
      lastCheckedAt: DateTime.now(),
      adviceCount: response.adviceCount,
      lastAppVersionForCurrentOS: lastAppVersionForCurrentOS,
      isUsingCachedStatus: false,
    );
  }

  /// Gets the current app version using package_info_plus.
  Future<String> _getAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e, s) {
      AppLogger.error('Error getting app version: $e', e, s);
      return 'unknown';
    }
  }

  /// Parses JSON response safely.
  Map<String, dynamic> _parseJsonResponse(String body) {
    try {
      return jsonDecode(body) as Map<String, dynamic>;
    } catch (e, s) {
      AppLogger.error('Error parsing JSON response: $e', e, s);
      rethrow;
    }
  }

  // /// Caches the health status to shared preferences.
  // Future<void> _cacheStatus(HealthStatus status) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setString(_healthStatusKey, status.toJson().toString());
  //   await prefs.setString(
  //     _healthStatusCachedAtKey,
  //     DateTime.now().toIso8601String(),
  //   );
  //
  //   AppLogger.debug('Health status cached');
  // }

  // /// Loads cached health status from shared preferences.
  // Future<HealthStatus?> _loadCachedStatus() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final statusString = prefs.getString(_healthStatusKey);
  //   if (statusString == null) {
  //     AppLogger.debug('No cached health status found');
  //     return null;
  //   }
  //
  //   final cachedAtString = prefs.getString(_healthStatusCachedAtKey);
  //   if (cachedAtString == null) {
  //     AppLogger.debug('No cache timestamp found');
  //     return null;
  //   }
  //
  //   final cachedAt = DateTime.parse(cachedAtString);
  //   final isCacheExpired =
  //       DateTime.now().difference(cachedAt) > _cacheExpiration;
  //
  //   if (isCacheExpired) {
  //     AppLogger.debug('Cached health status is expired');
  //     return null;
  //   }
  //
  //   // Parse the cached status
  //   // Note: This is a simplified implementation
  //   // In a real implementation, we'd properly parse the JSON
  //   AppLogger.debug('Loaded cached health status');
  //   return null;
  // }

  /// Check if the version update notification was previously dismissed.
  Future<bool> isVersionUpdateDismissed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_versionUpdateDismissedKey) ?? false;
  }

  /// Handle dismissing the version update notification.
  Future<void> dismissVersionUpdate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_versionUpdateDismissedKey, true);
  }

  /// Handle removing the version update notification.
  Future<void> removeVersionUpdateDismissed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_versionUpdateDismissedKey);
  }
}
