import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityService with ChangeNotifier {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool _isConnected = true;
  bool _hasInitialized = false;

  bool get isConnected => _isConnected;
  bool get hasInitialized => _hasInitialized;

  /// Initialize the connectivity service and start listening for changes
  Future<void> initialize() async {
    // Get initial connectivity status
    try {
      final result = await _connectivity.checkConnectivity();
      _isConnected = !_isNone(result);
      _hasInitialized = true;
      notifyListeners();
    } catch (e) {
      // If we can't determine connectivity, assume connected to avoid blocking users
      _isConnected = true;
      _hasInitialized = true;
      notifyListeners();
    }

    // Start listening for connectivity changes
    _connectivitySubscription?.cancel();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> result,
    ) {
      _isConnected = !_isNone(result);
      _hasInitialized = true;
      notifyListeners();
    });
  }

  /// Helper method to check if connectivity result indicates no connection
  bool _isNone(List<ConnectivityResult> results) {
    // If the list contains only ConnectivityResult.none or is empty, we're offline
    if (results.isEmpty) return true;
    return results.length == 1 && results.first == ConnectivityResult.none;
  }

  /// Check current connectivity status
  Future<bool> checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return !_isNone(result);
    } catch (e) {
      // If we can't determine connectivity, assume connected to avoid blocking users
      return true;
    }
  }

  /// Dispose of resources
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
