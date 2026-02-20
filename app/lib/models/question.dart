// import 'package:flutter/foundation.dart';

class Question {
  final String id;
  final String content;
  final String language;
  final String inputMethod; // 'text' or 'speech'
  final DateTime createdAt;
  final DateTime? processedAt;

  Question({
    required this.id,
    required this.content,
    required this.language,
    required this.inputMethod,
    required this.createdAt,
    this.processedAt,
  });

  Question copyWith({
    String? id,
    String? content,
    String? language,
    String? inputMethod,
    DateTime? createdAt,
    DateTime? processedAt,
  }) {
    return Question(
      id: id ?? this.id,
      content: content ?? this.content,
      language: language ?? this.language,
      inputMethod: inputMethod ?? this.inputMethod,
      createdAt: createdAt ?? this.createdAt,
      processedAt: processedAt ?? this.processedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'language': language,
      'inputMethod': inputMethod,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'processedAt': processedAt?.millisecondsSinceEpoch,
    };
  }

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'] as String,
      content: map['content'] as String,
      language: map['language'] as String,
      inputMethod: map['inputMethod'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      processedAt: map['processedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['processedAt'] as int)
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Question &&
        other.id == id &&
        other.content == content &&
        other.language == language &&
        other.inputMethod == inputMethod &&
        other.createdAt == createdAt &&
        other.processedAt == processedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        content.hashCode ^
        language.hashCode ^
        inputMethod.hashCode ^
        createdAt.hashCode ^
        processedAt.hashCode;
  }

  @override
  String toString() {
    return 'Question(id: $id, content: $content, language: $language, inputMethod: $inputMethod, createdAt: $createdAt, processedAt: $processedAt)';
  }
}
