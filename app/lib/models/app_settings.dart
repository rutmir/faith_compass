import 'package:flutter/material.dart';
import 'user_input_mode.dart';

class AppSettings {
  final String language;
  final ThemeMode themeMode;
  final UserInputMode currentInputMode;
  final double fontSizePercentage;

  final DateTime createdAt;
  final DateTime updatedAt;

  AppSettings({
    required this.language,
    this.themeMode = ThemeMode.light,
    required this.currentInputMode,
    this.fontSizePercentage = 1.0,
    required this.createdAt,
    required this.updatedAt,
  });

  AppSettings copyWith({
    String? language,
    ThemeMode? themeMode,
    UserInputMode? currentInputMode,
    double? fontSizePercentage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => AppSettings(
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    currentInputMode: currentInputMode ?? this.currentInputMode,
    fontSizePercentage: fontSizePercentage ?? this.fontSizePercentage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    var inputMode = UserInputMode.text;
    try {
      if (json['currentInputMode'] != null) {
        inputMode = UserInputMode.values.byName(
          json['currentInputMode'] as String,
        );
      }
    } catch (e) {
      // Default to text mode if parsing fails
      inputMode = UserInputMode.text;
    }

    return AppSettings(
      language: json['language'] as String,
      themeMode: ThemeMode.values.byName(json['themeMode'] as String),
      currentInputMode: inputMode,
      fontSizePercentage:
          (json['fontSizePercentage'] as num?)?.toDouble() ?? 1.0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'language': language,
    'themeMode': themeMode.name,
    'currentInputMode': currentInputMode.name,
    'fontSizePercentage': fontSizePercentage,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  @override
  String toString() =>
      'AppSettings(language: $language, themeMode: $themeMode, currentInputMode: $currentInputMode, fontSizePercentage: $fontSizePercentage, createdAt: $createdAt, updatedAt: $updatedAt)';

  // String get languageCode =>
  // AppLocalizations.supportedLocales.any(
  // (locale) => locale.languageCode == _languageCode,
  // )
  // ? _languageCode
  // : 'en';
}
