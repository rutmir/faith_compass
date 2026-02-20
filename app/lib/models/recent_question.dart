class RecentQuestion {
  final String id;
  final String content;
  final DateTime createdAt;

  RecentQuestion({
    required this.id,
    required this.content,
    required this.createdAt,
  });

  RecentQuestion copyWith({String? id, String? content, DateTime? createdAt}) =>
      RecentQuestion(
        id: id ?? this.id,
        content: content ?? this.content,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'content': content,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  factory RecentQuestion.fromMap(Map<String, dynamic> map) => RecentQuestion(
    id: map['id'] as String,
    content: map['content'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is RecentQuestion &&
        other.id == id &&
        other.content == content &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => id.hashCode ^ content.hashCode ^ createdAt.hashCode;

  @override
  String toString() =>
      'RecentQuestion(id: $id, content: $content, createdAt: $createdAt)';
}
