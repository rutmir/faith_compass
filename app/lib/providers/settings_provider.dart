import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../services/preference_service.dart';

class SettingsProvider extends ChangeNotifier {
  late AppSettings _settings;
  AppSettings get settings => _settings;

  final PreferenceService _preferenceService = PreferenceService();

  Future<void> initialize() async {
    _settings = AppSettings(
      language: _preferenceService.language,
      themeMode: _preferenceService.getThemeMode(),
      currentInputMode: _preferenceService.loadInputMode(),
      fontSizePercentage: _preferenceService.getFontSizePercentage(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Update the language preference
  Future<void> updateLanguage(String language) async {
    _settings = _settings.copyWith(
      language: language,
      updatedAt: DateTime.now(),
    );
    await _preferenceService.setLanguage(language);
    notifyListeners();
  }

  /// Update the theme mode preference
  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode, updatedAt: DateTime.now());
    await _preferenceService.saveThemeMode(mode);
    notifyListeners();
  }

  /// Update the font size percentage preference
  Future<void> updateFontSizePercentage(double value) async {
    _settings = _settings.copyWith(
      fontSizePercentage: value,
      updatedAt: DateTime.now(),
    );
    await _preferenceService.setFontSizePercentage(value);
    notifyListeners();
  }
}
