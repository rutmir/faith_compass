import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../models/speech_input_state.dart';
import '../models/text_input_state.dart';
import '../models/user_input_mode.dart';
import '../services/preference_service.dart';
import '../utils/string.dart';

/// Service for managing input state between text and speech input modes
class InputStateManager extends ChangeNotifier {
  /// Current text input state
  TextInputState _textState;

  /// Current speech input state
  SpeechInputState _speechState;

  /// Current input mode
  late UserInputMode _currentMode;

  /// Speech recognition service
  final SpeechToText _speechToText = SpeechToText();

  /// Whether speech recognition is currently active
  bool _isListening = false;

  /// Last recognized words from speech
  String _lastWords = '';

  /// Accumulated text from speech recognition
  String _accumulatedText = '';

  /// Last error from speech recognition
  String _lastError = '';

  /// Last status from speech recognition
  String _lastStatus = '';

  /// Preference service for persisting settings
  final PreferenceService _preferenceService = PreferenceService();

  InputStateManager()
    : _textState = TextInputState(content: ''),
      _speechState = SpeechInputState(recognizedText: '', isListening: false) {
    // _currentMode will be set in initialize() method
  }

  /// Get current text input state
  TextInputState get textState => _textState;

  /// Set current text input state
  set textState(TextInputState value) {
    _textState = value;
    notifyListeners();
  }

  /// Get current speech input state
  SpeechInputState get speechState => _speechState;

  /// Set current speech input state
  set speechState(SpeechInputState value) {
    _speechState = value;
    notifyListeners();
  }

  /// Get current input mode
  UserInputMode get currentMode => _currentMode;

  /// Whether speech recognition is currently active
  bool get isListening => _isListening;

  /// Last recognized words from speech
  String get lastWords => _lastWords;

  /// Last error from speech recognition
  String get lastError => _lastError;

  /// Last status from speech recognition
  String get lastStatus => _lastStatus;

  /// Accumulated text from speech recognition
  String get accumulatedText => _accumulatedText;

  /// Switch to text input mode
  void switchToTextMode() {
    if (_currentMode == UserInputMode.text) return;

    if (_isListening) {
      _speechToText.stop();
      _isListening = false;
    }

    _currentMode = UserInputMode.text;
    _preferenceService.saveInputMode(_currentMode);

    // Minimize speech input
    _speechState = _speechState.copyWith(isListening: false);

    notifyListeners();
  }

  /// Switch to speech input mode
  void switchToSpeechMode() {
    if (_currentMode == UserInputMode.speech) return;

    _currentMode = UserInputMode.speech;
    _preferenceService.saveInputMode(_currentMode);
    _lastWords = '';
    _accumulatedText = '';
    _speechState = _speechState.copyWith(recognizedText: '');

    notifyListeners();
  }

  /// Update text input content
  void updateTextInputContent(String content) {
    _textState = _textState.copyWith(content: content);
    notifyListeners();
  }

  /// Update speech recognized text
  void updateSpeechRecognizedText(String text) {
    _speechState = _speechState.copyWith(recognizedText: text);
    notifyListeners();
  }

  /// Set speech listening state
  void setSpeechListening({required bool isListening}) {
    _speechState = _speechState.copyWith(isListening: isListening);
    notifyListeners();
  }

  /// Move speech text to text input
  void moveSpeechTextToTextInput() {
    final speechText = _speechState.recognizedText;
    if (speechText.isNotEmpty) {
      _textState = _textState.copyWith(
        content: _textState.content.isEmpty
            ? speechText
            : '${_textState.content} $speechText',
      );
      _speechState = _speechState.copyWith(recognizedText: '');
      notifyListeners();
    }
  }

  /// Clear speech text
  void clearSpeechText() {
    _accumulatedText = '';
    _speechState = _speechState.copyWith(recognizedText: '');
    notifyListeners();
  }

  /// Clear text input content
  void clearTextInputContent() {
    _textState = _textState.copyWith(content: '');
    notifyListeners();
  }

  /// Event handler for speech recognition errors
  void _onError(SpeechRecognitionError error) {
    _lastError = '${error.errorMsg} - ${error.permanent}';
    debugPrint('Speech recognition error: ${error.errorMsg}');
  }

  /// Event handler for speech recognition status changes
  void _onStatus(String status) {
    _lastStatus = status;
    debugPrint('--->>> Speech recognition status: $status');
    if (status == 'done') {
      _isListening = false;
      setSpeechListening(isListening: false);
    }
  }

  /// Initialize the speech service
  Future<bool> initialize() async {
    try {
      _currentMode = _preferenceService.loadInputMode();
      return await _speechToText.initialize(
        onError: _onError,
        onStatus: _onStatus,
      );
    } catch (e) {
      _lastError = 'Failed to initialize speech service: $e';
      return false;
    }
  }

  /// Start listening for speech
  void startListening({
    String? localeId,
    Function(String words)? onWordsChanged,
    Function(String error)? onError,
    Function(String status)? onStatus,
  }) {
    if (_isListening) return;

    _speechToText.listen(
      onResult: (result) {
        if (_lastStatus != 'listening') return;

        _lastWords = capitalize(result.recognizedWords.trim());
        onWordsChanged?.call(_lastWords);

        if (result.resultType == 1) {
          _accumulatedText +=
              (_accumulatedText.isEmpty ? '' : '. ') + _lastWords;
          updateSpeechRecognizedText(_accumulatedText);
        } else {
          updateSpeechRecognizedText(
            _accumulatedText +
                (_accumulatedText.isEmpty ? '' : '. ') +
                _lastWords,
          );
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        cancelOnError: true,
        partialResults: true,
        pauseFor: const Duration(seconds: 10),
        listenMode: ListenMode.dictation,
      ),
    );
    _isListening = true;
    // Notify listeners that speech recognition is active
    setSpeechListening(isListening: true);
  }

  /// Stop listening for speech
  void stopListening() {
    if (!_isListening) return;

    _speechToText.stop();
    _isListening = false;
    setSpeechListening(isListening: false);

    // // Ensure the last words are captured and added to accumulated text
    // if (_lastWords.isNotEmpty) {
    //   _accumulatedText += (_accumulatedText.isEmpty ? '' : '. ') + _lastWords;
    //   _lastWords = '';
    //   updateSpeechRecognizedText(_accumulatedText);
    // }
  }

  /// Cancel speech recognition
  void cancelListening() {
    if (!_isListening) return;

    _speechToText.cancel();
    _isListening = false;
    setSpeechListening(isListening: false);
  }

  /// Check if speech recognition is available
  Future<bool> isAvailable() async => _speechToText.hasPermission;

  /// Get available locales for speech recognition
  Future<List<LocaleName>> get locales async => _speechToText.locales();

  /// Dispose of the speech service
  @override
  void dispose() {
    if (_isListening) {
      _speechToText.cancel();
    }

    super.dispose();
  }
}
