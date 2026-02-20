/// Represents the current state of speech input
class SpeechInputState {
  /// Text recognized from speech input
  final String recognizedText;

  /// Whether speech recognition is currently active
  final bool isListening;

  SpeechInputState({required this.recognizedText, required this.isListening});

  /// Create a copy of this state with new values
  SpeechInputState copyWith({String? recognizedText, bool? isListening}) =>
      SpeechInputState(
        recognizedText: recognizedText ?? this.recognizedText,
        isListening: isListening ?? this.isListening,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SpeechInputState &&
        other.recognizedText == recognizedText &&
        other.isListening == isListening;
  }

  @override
  int get hashCode => Object.hash(recognizedText, isListening);
}
