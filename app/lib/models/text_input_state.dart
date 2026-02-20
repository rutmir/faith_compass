/// Represents the current state of text input
class TextInputState {
  /// Current content of the text input
  final String content;

  /// Creates a new instance of [TextInputState].
  ///
  /// The [content] parameter is required and must not be null.
  TextInputState({required this.content});

  /// Create a copy of this state with new values
  TextInputState copyWith({String? content}) =>
      TextInputState(content: content ?? this.content);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TextInputState && other.content == content;
  }

  @override
  @override
  int get hashCode => content.hashCode;
}
