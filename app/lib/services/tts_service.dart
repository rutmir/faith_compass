import 'dart:async';

import 'package:faith_compass/models/playback_position.dart';
import 'package:faith_compass/models/text_chunk.dart';
import 'package:faith_compass/utils/logger.dart';
import 'package:faith_compass/utils/string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/voice.dart';

// Create a global navigator key to access context for localization
// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class TTSService {
  static TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  @visibleForTesting
  static void setMockInstance(TTSService mock) => _instance = mock;

  FlutterTts _flutterTts = FlutterTts();
  bool _isPlaying = false;
  bool _isPaused = false;
  bool _isInitialized = false;
  String _currentText = '';
  int _currentPosition = 0;
  int _initialOffset = 0;

  // Chunking related fields
  List<TextChunk> _chunkQueue = [];
  int _currentChunkIndex = 0;
  bool _isProcessingQueue = false;

  // Playback position tracking
  PlaybackPosition _currentPlaybackPosition = const PlaybackPosition(
    chunkIndex: 0,
    charOffset: 0,
  );

  final StreamController<double> _progressController =
      StreamController<double>.broadcast();
  final StreamController<bool> _completionController =
      StreamController<bool>.broadcast();

  bool get isPlaying => _isPlaying;
  bool get isPaused => _isPaused;
  bool get isInitialized => _isInitialized;
  String get currentText => _currentText;
  int get currentPosition => _currentPosition;
  Stream<double> get progressStream => _progressController.stream;
  Stream<bool> get completionStream => _completionController.stream;

  /// Get current playback position
  PlaybackPosition get currentPlaybackPosition => _currentPlaybackPosition;

  /// Initialize the TTS service
  Future<void> initialize() async {
    try {
      // Set default values
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Set language detection
      await _flutterTts.setLanguage('en-US');

      // Set up event handlers
      try {
        _flutterTts
          ..setStartHandler(() {
            _isPlaying = true;
            _isPaused = false;
          })
          ..setCompletionHandler(() async {
            // Update position to end of current chunk
            _updatePlaybackPosition(
              _currentChunkIndex,
              _chunkQueue[_currentChunkIndex].text.length,
            );

            _currentChunkIndex++;
            _currentPosition = 0; // Reset position for new chunk
            _initialOffset = 0; // Reset initial offset for new chunk

            if (_currentChunkIndex < _chunkQueue.length) {
              // Play next chunk
              final nextChunk = _chunkQueue[_currentChunkIndex];
              await _flutterTts.speak(nextChunk.text);
            } else {
              // All chunks completed
              _isPlaying = false;
              _isProcessingQueue = false;
              _currentPosition = 0;
              _completionController.add(true);
            }
          })
          ..setCancelHandler(() {
            _isPlaying = false;
            _isPaused = false;
            _currentPosition = 0;
          })
          ..setPauseHandler(() {
            _isPlaying = false;
            _isPaused = true;
          })
          ..setContinueHandler(() {
            _isPlaying = true;
            _isPaused = false;
          })
          ..setProgressHandler((
            String text,
            int startAt,
            int endAt,
            String word,
          ) {
            _currentPosition = endAt + _initialOffset;
            // Update playback position with current chunk index and character offset
            _updatePlaybackPosition(_currentChunkIndex, _currentPosition);

            // Calculate progress percentage based on overall text length
            if (_currentText.isNotEmpty) {
              // Calculate the absolute position in the overall text
              var absolutePosition = 0;
              // Add the length of all completed chunks
              for (var i = 0; i < _currentChunkIndex; i++) {
                absolutePosition += _chunkQueue[i].text.length;
              }
              // Add the current position within the current chunk
              absolutePosition += _currentPosition;

              // Calculate progress as a percentage (0.0 to 100.0)
              final progress = (absolutePosition / _currentText.length) * 100.0;
              _progressController.add(progress);
            }
          })
          ..setErrorHandler((msg) {
            _isPlaying = false;
            _isPaused = false;
            AppLogger.error('TTS error: $msg');
          });

        _isInitialized = true;
      } catch (e, s) {
        AppLogger.error('Error setting up TTS event handlers: $e', e, s);
        _isInitialized = false;
      }
    } catch (e, s) {
      AppLogger.error('Failed to initialize TTS service: $e', e, s);
      _isInitialized = false;
    }
  }

  /// Word-aware text splitting algorithm that prioritizes sentence boundaries
  /// and falls back to character-based splitting for very long sentences
  List<TextChunk> _chunkText(String text) {
    const maxChunkSize = 4000;

    // If text is short enough, return as single chunk
    if (text.length <= maxChunkSize) {
      return [TextChunk(text: text, index: 0)];
    }

    final List<TextChunk> chunks = [];
    var chunkIndex = 0;
    var position = 0;

    while (position < text.length) {
      // Determine the end position for this chunk
      final endPosition = position + maxChunkSize;
      if (endPosition >= text.length) {
        // Last chunk - take the rest of the text
        chunks.add(
          TextChunk(text: text.substring(position), index: chunkIndex),
        );
        break;
      }

      // Try to find a good breaking point (sentence boundary)
      var chunkText = text.substring(position, endPosition);
      final bestBreakPoint = _findBestBreakPoint(chunkText);

      if (bestBreakPoint > 0) {
        // Found a good breaking point
        chunkText = text.substring(position, position + bestBreakPoint);
        position += bestBreakPoint;
      } else {
        // No good breaking point found, use character-based splitting
        // but ensure we don't break in the middle of a word if possible
        position += maxChunkSize;
      }

      chunks.add(TextChunk(text: chunkText, index: chunkIndex));
      chunkIndex++;
    }

    return chunks;
  }

  /// Finds the best breaking point in a text chunk, prioritizing sentence boundaries
  int _findBestBreakPoint(String text) {
    const maxChunkSize = 4000;
    if (text.length <= maxChunkSize) return text.length;

    // Look for sentence boundaries (. ! ?) within a reasonable range
    const preferredMaxSize = 3800; // Leave some buffer
    const absoluteMaxSize = 4000;

    // First, try to find sentence boundaries
    for (var i = preferredMaxSize; i > 0; i--) {
      if (i < text.length && _isSentenceEnd(text[i - 1])) {
        return i; // Found a sentence boundary
      }
    }

    // If no sentence boundary found, look for word boundaries
    for (var i = absoluteMaxSize; i > 0 && i > preferredMaxSize; i--) {
      if (i < text.length && text[i] == ' ') {
        return i; // Found a word boundary
      }
    }

    // If we're at the absolute limit and still no good break point,
    // we'll have to break in the middle of a word
    return absoluteMaxSize < text.length ? absoluteMaxSize : text.length;
  }

  /// Checks if a character is a sentence ending punctuation
  bool _isSentenceEnd(String char) => char == '.' || char == '!' || char == '?';

  /// Processes the chunk queue, playing chunks sequentially
  Future<void> _processChunkQueue() async {
    if (_isProcessingQueue || _chunkQueue.isEmpty) return;

    _isProcessingQueue = true;
    _currentChunkIndex = 0;
    _currentPosition = 0;
    _initialOffset = 0;
    _updatePlaybackPosition(0, 0); // Reset playback position

    // Start playing the first chunk
    if (_chunkQueue.isNotEmpty) {
      final firstChunk = _chunkQueue[0];
      await _flutterTts.speak(firstChunk.text);

      /**
       *
       try {
        var chunkSize = 4000; // Adjust as needed
        for (int i = 0; i < text.length; i += chunkSize) {
          int end = (i + chunkSize < text.length) ? i + chunkSize : text.length;
          String chunk = text.substring(i, end);
          await _flutterTts.speak(chunk);
          // Wait for the current chunk to finish if needed
          await _flutterTts.awaitSpeakCompletion(true);
        }

        // await _flutterTts.speak(text);
        AppLogger.info('TTS speak method completed successfully');
      } catch (e, s) {
        AppLogger.error('Error in TTS speak method: $e', e, s);
        _isPlaying = false;
      }
       */
    }
  }

  /// Check if TTS is supported on this device
  Future<bool> isSupported() async {
    if (!_isInitialized) {
      await initialize();
    }
    if (!_isInitialized) return false;

    try {
      // Check if there are any available languages or voices
      final languages = await getLanguages();
      return languages.isNotEmpty;
    } catch (e, s) {
      AppLogger.error('Error checking TTS support: $e', e, s);
      return false;
    }
  }

  /// Set preferred voice for TTS
  Future<void> setPreferredVoice(String? voice) async {
    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize();
      // If still not initialized, return
      if (!_isInitialized) return;
    }

    if (voice != null) {
      try {
        await _flutterTts.setVoice({'name': voice});
      } catch (e, s) {
        AppLogger.error('Error setting voice: $e', e, s);
        _isInitialized = false;
      }
    }
  }

  /// Play text using TTS
  Future<void> speak(String text, {String? language}) async {
    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize();
      // If still not initialized, return
      if (!_isInitialized) return;
    }

    if (language != null) {
      final selectedVoiceIdentifier = await getSelectedVoice(language);
      if (selectedVoiceIdentifier != null) {
        final voices = await getVoices(language: language);
        final selectedVoice = voices.firstWhere(
          (v) => v.identifier == selectedVoiceIdentifier,
          orElse: () => voices.firstWhere(
            (v) => v.name == selectedVoiceIdentifier,
            orElse: () => voices.isNotEmpty ? voices.first : null as dynamic,
          ),
        );
        await setVoice(selectedVoice);
      }
    }

    // Strip Markdown syntax before speaking
    final plainText = stripMarkdown(text);
    await playLongText(plainText, language: language);
  }

  /// Play long text using TTS with chunking support
  Future<void> playLongText(String plainText, {String? language}) async {
    // // Strip Markdown syntax before processing
    // final plainText = stripMarkdown(text);

    // Handle edge case: empty or null input text
    if (plainText.isEmpty) {
      _completionController.add(true); // Signal immediate completion
      return;
    }

    if (!_isInitialized) {
      await initialize();
    }

    if (!_isInitialized) {
      return;
    }

    // Set language if provided
    if (language != null) {
      await _setLanguageForTTS(language);
    }

    _currentText = plainText;
    _currentPosition = 0;
    _initialOffset = 0;
    _isPlaying = true;
    _isPaused = false;

    // Chunk the text
    _chunkQueue = _chunkText(plainText);

    // Process the chunk queue
    await _processChunkQueue();
  }

  /// Update the current playback position
  void _updatePlaybackPosition(int chunkIndex, int charOffset) {
    _currentPlaybackPosition = PlaybackPosition(
      chunkIndex: chunkIndex,
      charOffset: charOffset,
    );
  }

  /// Stop TTS playback
  Future<void> stop() async {
    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize();
      // If still not initialized, return
      if (!_isInitialized) return;
    }

    try {
      // Implement 300ms linear fade out
      const fadeDuration = Duration(milliseconds: 300);
      const steps = 10;
      final stepDuration = Duration(
        milliseconds: fadeDuration.inMilliseconds ~/ steps,
      );
      final initialVolume = await _getVolume();

      for (var i = steps; i >= 0; i--) {
        final volume = initialVolume * (i / steps);
        await _flutterTts.setVolume(volume);
        await Future.delayed(stepDuration);
      }

      await _flutterTts.stop();
      // Restore volume for next playback
      await _flutterTts.setVolume(initialVolume);
    } catch (e, s) {
      AppLogger.error('Error stopping TTS: $e', e, s);
    }
    _isPlaying = false;
    _isPaused = false;
    _isProcessingQueue = false;
    _currentPosition = 0;
    _initialOffset = 0;
    _chunkQueue = [];
    _currentChunkIndex = 0;
    _updatePlaybackPosition(0, 0); // Reset playback position
    _currentText = ''; // Reset current text to ensure fresh start on next play
  }

  Future<double> _getVolume() async {
    // Since flutter_tts doesn't have a getVolume, we use the one from settings or default
    // In a real app, we might want to track the current volume in the service
    return 1.0;
  }

  /// Pause TTS playback
  Future<void> pause() async {
    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize();
      // If still not initialized, return
      if (!_isInitialized) return;
    }

    try {
      await _flutterTts.pause();
    } catch (e, s) {
      AppLogger.error('Error pausing TTS: $e', e, s);
    }
    _isPlaying = false;
    _isPaused = true;
    _isProcessingQueue = false; // Pause chunk processing
    // Save current playback position
    _updatePlaybackPosition(_currentChunkIndex, _currentPosition);
  }

  /// Resume TTS playback
  Future<void> resume() async {
    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize();
      // If still not initialized, return
      if (!_isInitialized) return;
    }

    // Resume chunk processing from saved position
    if (_chunkQueue.isNotEmpty && _currentChunkIndex < _chunkQueue.length) {
      try {
        _isPlaying = true;
        _isPaused = false;
        _isProcessingQueue = true;

        // Check if we're at the end of a chunk (boundary case)
        final currentChunk = _chunkQueue[_currentChunkIndex];
        if (_currentPosition >= currentChunk.text.length) {
          // We're at the end of the current chunk, move to next chunk
          _currentChunkIndex++;
          _currentPosition = 0;
          _initialOffset = 0;
          _updatePlaybackPosition(_currentChunkIndex, 0);

          if (_currentChunkIndex < _chunkQueue.length) {
            // Play next chunk from beginning
            final nextChunk = _chunkQueue[_currentChunkIndex];
            await _flutterTts.speak(nextChunk.text);
          } else {
            // All chunks completed
            _isPlaying = false;
            _isProcessingQueue = false;
            _completionController.add(true);
          }
        } else {
          // Resume from saved position within current chunk
          final remainingText = currentChunk.text.substring(_currentPosition);
          _initialOffset = _currentPosition;
          await _flutterTts.speak(remainingText);
        }
      } catch (e, s) {
        AppLogger.error('Error resuming TTS: $e', e, s);
        _isPlaying = false;
        _isPaused = false;
        _isProcessingQueue = false;
      }
    }
  }

  /// Set speech rate
  Future<void> setSpeechRate(double rate) async {
    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize();
      // If still not initialized, return
      if (!_isInitialized) return;
    }

    try {
      await _flutterTts.setSpeechRate(rate);
    } catch (e, s) {
      AppLogger.error('Error setting speech rate: $e', e, s);
    }
  }

  /// Set volume
  Future<void> setVolume(double volume) async {
    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize();
      // If still not initialized, return
      if (!_isInitialized) return;
    }

    try {
      await _flutterTts.setVolume(volume);
    } catch (e, s) {
      AppLogger.error('Error setting volume: $e', e, s);
    }
  }

  /// Set pitch
  Future<void> setPitch(double pitch) async {
    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize();
      // If still not initialized, return
      if (!_isInitialized) return;
    }

    try {
      await _flutterTts.setPitch(pitch);
    } catch (e, s) {
      AppLogger.error('Error setting pitch: $e', e, s);
    }
  }

  /// Check if TTS is available for a specific language
  Future<bool> isLanguageAvailable(String language) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (!_isInitialized) return false;

    try {
      return await _flutterTts.isLanguageAvailable(language);
    } catch (e, s) {
      AppLogger.error('Error checking language: $e', e, s);
      return false;
    }
  }

  /// Get available languages
  Future<List<String>> getLanguages() async {
    if (!_isInitialized) {
      await initialize();
    }

    if (!_isInitialized) return [];

    try {
      return await _flutterTts.getLanguages;
    } catch (e, s) {
      AppLogger.error('Error getting languages: $e', e, s);
      return [];
    }
  }

  /// Get available voices
  Future<List<Voice>> getVoices({String? language}) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (!_isInitialized) return [];

    try {
      final voices = await _flutterTts.getVoices;
      if (language != null) {
        return List<Voice>.from(
          voices
              .map((v) => Voice.fromMap(Map<String, dynamic>.from(v)))
              .where((v) => v.languageLocale.startsWith(language) as bool)
              .toList(),
        );
      }
      return List<Voice>.from(
        voices.map((v) => Voice.fromMap(Map<String, dynamic>.from(v))).toList(),
      );
    } catch (e, s) {
      AppLogger.error('Error getting voices: $e', e, s);
      return [];
    }
  }

  /// Set language for TTS based on app language with better language support
  Future<void> _setLanguageForTTS(String language) async {
    String ttsLanguage;

    // More comprehensive language mapping
    switch (language) {
      case 'es':
        ttsLanguage = 'es-ES';
        break;
      case 'fr':
        ttsLanguage = 'fr-FR';
        break;
      case 'ru':
        ttsLanguage = 'ru-RU';
        break;
      case 'en':
        ttsLanguage = 'en-US';
        break;
      default:
        // Try to use the language code directly
        ttsLanguage = '$language-${language.toUpperCase()}';
    }

    try {
      await _flutterTts.setLanguage(ttsLanguage);
    } catch (e, s) {
      AppLogger.error('Error setting language $ttsLanguage: $e', e, s);
      // Fall back to default language
      try {
        await _flutterTts.setLanguage('en-US');
      } catch (fallbackError, s) {
        AppLogger.error(
          'Error falling back to en-US: $fallbackError',
          fallbackError,
          s,
        );
      }
    }
  }

  /// Dispose of the TTS service
  void dispose() {
    _flutterTts.stop();
    _progressController.close();
    _completionController.close();
  }

  @visibleForTesting
  set flutterTts(FlutterTts value) => _flutterTts = value;

  Future<void> setVoice(Voice voice) async {
    try {
      // Verify voice availability before setting
      final availableVoices = await getVoices(
        language: voice.languageLocale.split('-')[0],
      );
      final isAvailable = availableVoices.any(
        (v) => v.identifier == voice.identifier || v.name == voice.name,
      );

      if (!isAvailable) {
        AppLogger.warning(
          'Voice ${voice.name} is not available, skipping setVoice',
        );
        return;
      }

      await _flutterTts.setVoice({
        'name': voice.name,
        'locale': voice.languageLocale,
        'identifier': voice.identifier,
      });
    } catch (e, s) {
      AppLogger.error('Error setting voice: $e', e, s);
    }
  }

  Future<void> saveSelectedVoice(String language, String identifier) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_voice_$language', identifier);
    } catch (e, s) {
      AppLogger.error('Error saving selected voice: $e', e, s);
    }
  }

  Future<String?> getSelectedVoice(String language) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('selected_voice_$language');
    } catch (e, s) {
      AppLogger.error('Error getting selected voice: $e', e, s);
      return null;
    }
  }
}
