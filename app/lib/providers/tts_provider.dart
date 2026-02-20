import 'package:flutter/material.dart';
import 'package:markdown/markdown.dart' as md;
import '../services/tts_service.dart';
import '../models/tts_settings.dart';
import '../utils/logger.dart';

// Helper function to convert markdown to plain text
String markdownToText(String markdown) {
  final document = md.Document(inlineSyntaxes: [md.InlineHtmlSyntax()]);
  final nodes = document.parseLines(markdown.split('\n'));
  return nodes.map((node) => node.textContent).join('\n');
}

class TTSProvider with ChangeNotifier {
  final TTSService _ttsService = TTSService();
  TTSSettings _settings = TTSSettings(
    enabled: true,
    speechRate: 1.0,
    volume: 1.0,
    pitch: 1.0,
    autoPlay: false,
    updatedAt: DateTime.now(),
  );
  bool _isPlaying = false;
  String _currentText = '';

  TTSService get ttsService => _ttsService;
  TTSSettings get settings => _settings;
  bool get isPlaying => _isPlaying;
  String get currentText => _currentText;

  Future<void> initialize() async {
    // Load settings from preferences
    // For now, we'll use default settings
    _applySettings();
  }

  /// Update TTS settings
  void updateSettings(TTSSettings newSettings) {
    _settings = newSettings;
    _applySettings();
    notifyListeners();
  }

  /// Apply settings to the TTS service
  void _applySettings() {
    // Ensure TTS service is initialized before applying settings
    if (!_ttsService.isInitialized) {
      // Initialize in background without waiting
      _ttsService
          .initialize()
          .then((_) async {
            // Apply settings after initialization
            await _ttsService.setSpeechRate(_settings.speechRate / 2.0);
            await _ttsService.setVolume(_settings.volume);
            await _ttsService.setPitch(_settings.pitch);
            await _ttsService.setPreferredVoice(_settings.preferredVoice);
          })
          .catchError((error) {
            AppLogger.error('Failed to initialize TTS service: $error');
          });
    } else {
      _ttsService.setSpeechRate(_settings.speechRate / 2.0);
      _ttsService.setVolume(_settings.volume);
      _ttsService.setPitch(_settings.pitch);
      _ttsService.setPreferredVoice(_settings.preferredVoice);
    }
  }

  /// Play text using TTS
  Future<void> speak(String text, {String? language}) async {
    if (!_settings.enabled) {
      AppLogger.info('TTS is disabled in settings');
      return;
    }

    // Convert Markdown to plain text
    final plainText = markdownToText(text);

    AppLogger.info(
      'TTSProvider.speak called with text: ${plainText.substring(0, plainText.length > 50 ? 50 : plainText.length)}...',
    );
    _currentText = text;
    _isPlaying = true;
    notifyListeners();

    await _ttsService.speak(plainText, language: language);
  }

  /// Stop TTS playback
  Future<void> stop() async {
    await _ttsService.stop();
    _isPlaying = false;
    _currentText = '';
    notifyListeners();
  }

  /// Pause TTS playback
  Future<void> pause() async {
    await _ttsService.pause();
    _isPlaying = false;
    notifyListeners();
  }

  /// Resume TTS playback
  Future<void> resume() async {
    await _ttsService.resume();
    _isPlaying = true;
    notifyListeners();
  }

  /// Toggle play/pause state
  Future<void> togglePlayPause(String text, {String? language}) async {
    if (_isPlaying) {
      await pause();
    } else {
      if (_currentText == text) {
        await resume();
      } else {
        await speak(text, language: language);
      }
    }
  }

  /// Check if TTS is available for a specific language
  Future<bool> isLanguageAvailable(String language) async =>
      _ttsService.isLanguageAvailable(language);

  @override
  void dispose() {
    _ttsService.dispose();
    super.dispose();
  }
}
