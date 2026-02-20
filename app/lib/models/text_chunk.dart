import 'package:flutter/foundation.dart';

/// Represents a chunk of text for TTS processing
@immutable
class TextChunk {
  /// The text content of this chunk (max 4000 characters)
  final String text;

  /// The index of this chunk in the sequence
  final int index;

  /// Creates a new TextChunk instance
  const TextChunk({required this.text, required this.index})
    : assert(text.length <= 4000, 'Text must be 4000 characters or less');

  @override
  String toString() => 'TextChunk(text: $text, index: $index)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TextChunk && other.text == text && other.index == index;
  }

  @override
  int get hashCode => Object.hash(text, index);
}
