class TTSSettings {
  final bool enabled;
  final double speechRate;
  final double volume;
  final double pitch;
  final bool autoPlay;
  final String? preferredVoice;
  final DateTime updatedAt;

  TTSSettings({
    required this.enabled,
    required this.speechRate,
    required this.volume,
    required this.pitch,
    required this.autoPlay,
    this.preferredVoice,
    required this.updatedAt,
  });

  TTSSettings copyWith({
    bool? enabled,
    double? speechRate,
    double? volume,
    double? pitch,
    bool? autoPlay,
    String? preferredVoice,
    DateTime? updatedAt,
  }) {
    return TTSSettings(
      enabled: enabled ?? this.enabled,
      speechRate: speechRate ?? this.speechRate,
      volume: volume ?? this.volume,
      pitch: pitch ?? this.pitch,
      autoPlay: autoPlay ?? this.autoPlay,
      preferredVoice: preferredVoice ?? this.preferredVoice,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enabled': enabled ? 1 : 0,
      'speechRate': speechRate,
      'volume': volume,
      'pitch': pitch,
      'autoPlay': autoPlay ? 1 : 0,
      'preferredVoice': preferredVoice,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory TTSSettings.fromMap(Map<String, dynamic> map) {
    return TTSSettings(
      enabled: map['enabled'] == 1,
      speechRate: map['speechRate']?.toDouble() ?? 1.0,
      volume: map['volume']?.toDouble() ?? 1.0,
      pitch: map['pitch']?.toDouble() ?? 1.0,
      autoPlay: map['autoPlay'] == 1,
      preferredVoice: map['preferredVoice'],
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is TTSSettings &&
        other.enabled == enabled &&
        other.speechRate == speechRate &&
        other.volume == volume &&
        other.pitch == pitch &&
        other.autoPlay == autoPlay &&
        other.preferredVoice == preferredVoice &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return enabled.hashCode ^
        speechRate.hashCode ^
        volume.hashCode ^
        pitch.hashCode ^
        autoPlay.hashCode ^
        preferredVoice.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'TTSSettings(enabled: $enabled, speechRate: $speechRate, volume: $volume, pitch: $pitch, autoPlay: $autoPlay, preferredVoice: $preferredVoice, updatedAt: $updatedAt)';
  }
}
