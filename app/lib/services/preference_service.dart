import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../localization/app_localizations.dart';
import '../models/user_input_mode.dart';
import '../utils/device.dart' as device;
import '../utils/logger.dart';

class PreferenceService {
  static const String _keyLanguageCode = 'languageCode';
  static const String _keyLastQuestionRequest = 'lastQuestionRequest';
  static const String _themeModeKey = 'themeMode';
  static const String _keyInputMode = 'inputMode';
  static const String _keyDeviceId = 'deviceId';
  static const String _keyFontSizePercentage = 'font_size_percentage';

  static final PreferenceService _instance = PreferenceService._internal();
  factory PreferenceService() => _instance;
  PreferenceService._internal();

  late SharedPreferences _prefs;

  /// Initialize the preference service
  Future<void> initialize() async {
    try {
      AppLogger.info('Initializing preference service');
      _prefs = await SharedPreferences.getInstance();
      AppLogger.info('Preference service initialized successfully');
    } catch (e, s) {
      AppLogger.error('Error initializing preference service: $e', e, s);
      rethrow;
    }
  }

  /// Get the device ID, generating one if it doesn't exist
  Future<String> getDeviceId() async {
    try {
      AppLogger.info('Getting device ID');
      var deviceId = _prefs.getString(_keyDeviceId);

      if (deviceId == null) {
        AppLogger.info('No device ID found, fetch system device id');
        deviceId = await device.getUniqueDeviceId();

        if (deviceId != null) {
          await _prefs.setString(_keyDeviceId, deviceId);
        }
      }

      if (deviceId == null) {
        AppLogger.info('No device ID found, fetch system device id');
        deviceId = const Uuid().v4();
        await _prefs.setString(_keyDeviceId, deviceId);
      }

      return deviceId;
    } catch (e, s) {
      AppLogger.error('Error getting or generating device ID: $e', e, s);
      rethrow;
    }
  }

  /// Get a string value from preferences
  String? getString(String key) {
    try {
      AppLogger.info('Getting string value for key: $key');
      final value = _prefs.getString(key);
      AppLogger.info('Successfully got string value for key: $key');
      return value;
    } catch (e, s) {
      AppLogger.error(
        'Error getting string value for key: $key, error: $e',
        e,
        s,
      );
      rethrow;
    }
  }

  /// Get an integer value from preferences
  int? getInt(String key) {
    try {
      AppLogger.info('Getting int value for key: $key');
      final value = _prefs.getInt(key);
      AppLogger.info('Successfully got int value for key: $key');
      return value;
    } catch (e, s) {
      AppLogger.error('Error getting int value for key: $key, error: $e', e, s);
      rethrow;
    }
  }

  /// Set an integer value in preferences
  Future<bool> setInt(String key, int value) async {
    try {
      AppLogger.info('Setting int value for key: $key');
      final result = await _prefs.setInt(key, value);
      AppLogger.info('Successfully set int value for key: $key');
      return result;
    } catch (e, s) {
      AppLogger.error('Error setting int value for key: $key, error: $e', e, s);
      rethrow;
    }
  }

  /// Get a double value from preferences
  double? getDouble(String key) {
    try {
      AppLogger.info('Getting double value for key: $key');
      final value = _prefs.getDouble(key);
      AppLogger.info('Successfully got double value for key: $key');
      return value;
    } catch (e, s) {
      AppLogger.error(
        'Error getting double value for key: $key, error: $e',
        e,
        s,
      );
      rethrow;
    }
  }

  /// Set a double value in preferences
  Future<bool> setDouble(String key, double value) async {
    try {
      AppLogger.info('Setting double value for key: $key');
      final result = await _prefs.setDouble(key, value);
      AppLogger.info('Successfully set double value for key: $key');
      return result;
    } catch (e, s) {
      AppLogger.error(
        'Error setting double value for key: $key, error: $e',
        e,
        s,
      );
      rethrow;
    }
  }

  /// Get the timestamp of the last question request
  int? getLastQuestionRequestTimestamp() => getInt(_keyLastQuestionRequest);

  /// Set the timestamp of the last question request
  Future<bool> setLastQuestionRequestTimestamp(int timestamp) async =>
      setInt(_keyLastQuestionRequest, timestamp);

  /// Set a string value in preferences
  Future<bool> setString(String key, String value) async {
    try {
      AppLogger.info('Setting string value for key: $key');
      final result = await _prefs.setString(key, value);
      AppLogger.info('Successfully set string value for key: $key');
      return result;
    } catch (e, s) {
      AppLogger.error(
        'Error setting string value for key: $key, error: $e',
        e,
        s,
      );
      rethrow;
    }
  }

  String get language => _languageCode(
    _prefs.getString(_keyLanguageCode) ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode,
  );

  Future<void> setLanguage(String language) async {
    try {
      AppLogger.info('Setting language: $language');
      await _prefs.setString(_keyLanguageCode, language);
      AppLogger.info('Successfully set language: $language');
    } catch (e, s) {
      AppLogger.error('Error setting language: $e', e, s);
      rethrow;
    }
  }

  String _languageCode(String languageCode) =>
      AppLocalizations.isSupported(languageCode) ? languageCode : 'en';

  /// Save the theme mode preference
  Future<bool> saveThemeMode(ThemeMode mode) async {
    try {
      AppLogger.info('Saving theme mode: $mode');
      final modeValue = mode.index;
      final result = await _prefs.setInt(_themeModeKey, modeValue);
      AppLogger.info('Successfully saved theme mode: $mode');
      return result;
    } catch (e, s) {
      AppLogger.error('Error saving theme mode: $e', e, s);
      rethrow;
    }
  }

  /// Save the user input mode preference
  Future<bool> saveInputMode(UserInputMode mode) async {
    try {
      AppLogger.info('Saving input mode: $mode');
      final result = await setString(_keyInputMode, mode.name);
      AppLogger.info('Successfully saved input mode: $mode');
      return result;
    } catch (e, s) {
      AppLogger.error('Error saving input mode: $e', e, s);
      rethrow;
    }
  }

  /// Get the saved user input mode preference
  UserInputMode loadInputMode() {
    try {
      AppLogger.info('Getting input mode');
      final modeValue = _prefs.getString(_keyInputMode);
      if (modeValue == null) {
        AppLogger.info(
          'No input mode found, returning default: UserInputMode.text',
        );

        return UserInputMode.text;
      }

      final mode = UserInputMode.values.byName(modeValue);
      AppLogger.info('Successfully got input mode: $mode');
      return mode;
    } catch (e, s) {
      AppLogger.error(
        'Error getting input mode, returning default: UserInputMode.text',
        e,
        s,
      );

      return UserInputMode.text;
    }
  }

  /// Get the saved theme mode preference
  ThemeMode getThemeMode() {
    try {
      AppLogger.info('Getting theme mode');
      final int? modeValue = _prefs.getInt(_themeModeKey);
      if (modeValue == null) {
        AppLogger.info(
          'No theme mode found, returning default: ThemeMode.light',
        );
        return ThemeMode.light;
      }
      final themeMode = ThemeMode.values[modeValue];
      AppLogger.info('Successfully got theme mode: $themeMode');
      return themeMode;
    } catch (e, s) {
      AppLogger.error(
        'Error getting theme mode, returning default: ThemeMode.light',
        e,
        s,
      );
      return ThemeMode.light;
    }
  }

  /// Get the font size percentage (default: 1.0 = 100%)
  double getFontSizePercentage() {
    try {
      AppLogger.info('Getting font size percentage');
      final value = _prefs.getDouble(_keyFontSizePercentage);
      if (value == null) {
        AppLogger.info('No font size percentage found, returning default: 1.0');
        return 1.0;
      }
      // Clamp to valid range [0.2, 2.0]
      final clampedValue = value.clamp(0.2, 2.0);
      if (clampedValue != value) {
        AppLogger.warning(
          'Font size percentage $value clamped to $clampedValue',
        );
      }
      AppLogger.info('Successfully got font size percentage: $clampedValue');
      return clampedValue;
    } catch (e, s) {
      AppLogger.error(
        'Error getting font size percentage, returning default: 1.0',
        e,
        s,
      );
      return 1.0;
    }
  }

  /// Save the font size percentage
  Future<bool> setFontSizePercentage(double value) async {
    try {
      AppLogger.info('Saving font size percentage: $value');
      // Clamp to valid range before saving
      final clampedValue = value.clamp(0.2, 2.0);
      final result = await setDouble(_keyFontSizePercentage, clampedValue);
      AppLogger.info('Successfully saved font size percentage: $clampedValue');
      return result;
    } catch (e, s) {
      AppLogger.error('Error saving font size percentage: $e', e, s);
      rethrow;
    }
  }
}
