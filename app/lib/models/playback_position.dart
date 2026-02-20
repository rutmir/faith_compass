import 'package:flutter/foundation.dart';

/// Represents a position in text playback for TTS
@immutable
class PlaybackPosition {
  /// The index of the chunk being played
  final int chunkIndex;

  /// The character offset within the chunk
  final int charOffset;

  /// Creates a new PlaybackPosition instance
  const PlaybackPosition({required this.chunkIndex, required this.charOffset});

  @override
  String toString() =>
      'PlaybackPosition(chunkIndex: $chunkIndex, charOffset: $charOffset)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlaybackPosition &&
        other.chunkIndex == chunkIndex &&
        other.charOffset == charOffset;
  }

  @override
  int get hashCode => Object.hash(chunkIndex, charOffset);
}
