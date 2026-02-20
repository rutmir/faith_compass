class Response {
  final String id;
  final String questionId;
  final String title;

  /// The advice text formatted in Markdown
  final String content;
  final String language;
  final DateTime createdAt;
  final int generationTimeMs;
  final bool theologicallyReviewed;
  // final List<BiblicalCitation> biblicalCitations;
  // final List<TheologicalCitation> theologicalCitations;

  Response({
    required this.id,
    required this.questionId,
    required this.title,
    required this.content,
    required this.language,
    required this.createdAt,
    required this.generationTimeMs,
    required this.theologicallyReviewed,
    // required this.biblicalCitations,
    // required this.theologicalCitations,
  });

  Response copyWith({
    String? id,
    String? questionId,
    String? title,
    String? content,
    String? language,
    DateTime? createdAt,
    int? generationTimeMs,
    bool? theologicallyReviewed,
    // List<BiblicalCitation>? biblicalCitations,
    // List<TheologicalCitation>? theologicalCitations,
  }) => Response(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    title: title ?? this.title,
    content: content ?? this.content,
    language: language ?? this.language,
    createdAt: createdAt ?? this.createdAt,
    generationTimeMs: generationTimeMs ?? this.generationTimeMs,
    theologicallyReviewed: theologicallyReviewed ?? this.theologicallyReviewed,
    /* biblicalCitations: biblicalCitations ?? this.biblicalCitations,
      theologicalCitations: theologicalCitations ?? this.theologicalCitations,*/
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'questionId': questionId,
    'title': title,
    'content': content,
    'language': language,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'generationTimeMs': generationTimeMs,
    'theologicallyReviewed': theologicallyReviewed ? 1 : 0,
    // 'biblicalCitations': biblicalCitations
    //     .map((citation) => citation.toMap())
    //     .toList(),
    // 'theologicalCitations': theologicalCitations
    //     .map((citation) => citation.toMap())
    //     .toList(),
  };

  static String _fetchTitle(String content) {
    final contentLines = content.trim().split('\n');
    String title;
    if (contentLines.isNotEmpty) {
      String firstLine = contentLines.first.trim();
      // Remove leading markdown heading markers if present
      firstLine = firstLine.replaceAll(RegExp(r'^\s*#+\s*'), '');
      if (firstLine.length > 100) {
        title = '${firstLine.substring(0, 97)}...';
      } else {
        title = firstLine;
      }
    } else {
      title = 'Untitled Advice';
    }

    return title;
  }

  factory Response.fromMap(Map<String, dynamic> map) {
    var title = map['title'] as String?;
    final content = map['content'] as String;

    if (title == null || title.isEmpty) {
      title = _fetchTitle(content);
    }

    return Response(
      id: map['id'] as String,
      questionId: map['questionId'] as String,
      title: title,
      content: content,
      language: map['language'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      generationTimeMs: map['generationTimeMs'] as int,
      theologicallyReviewed: map['theologicallyReviewed'] == 1,
      // biblicalCitations: List<BiblicalCitation>.from(
      //   map['biblicalCitations']?.map((x) => BiblicalCitation.fromMap(x)) ??
      //       const [],
      // ),
      // theologicalCitations: List<TheologicalCitation>.from(
      //   map['theologicalCitations']?.map(
      //         (x) => TheologicalCitation.fromMap(x),
      //       ) ??
      //       const [],
      // ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Response &&
        other.id == id &&
        other.questionId == questionId &&
        other.content == content &&
        other.language == language &&
        other.createdAt == createdAt &&
        other.generationTimeMs == generationTimeMs &&
        other.theologicallyReviewed == theologicallyReviewed; // &&
    // listEquals(other.biblicalCitations, biblicalCitations) &&
    // listEquals(other.theologicalCitations, theologicalCitations);
  }

  @override
  int get hashCode =>
      id.hashCode ^
      questionId.hashCode ^
      content.hashCode ^
      language.hashCode ^
      createdAt.hashCode ^
      generationTimeMs.hashCode ^
      theologicallyReviewed.hashCode; // ^
  // biblicalCitations.hashCode ^
  // theologicalCitations.hashCode;

  @override
  String toString() =>
      'Response(id: $id, questionId: $questionId, content: $content, '
      'language: $language, createdAt: $createdAt, generationTimeMs: '
      '$generationTimeMs, theologicallyReviewed: $theologicallyReviewed)';
}

class BiblicalCitation {
  final String id;
  final String adviceId;
  final String biblicalTextId;
  final String book;
  final int chapter;
  final int verse;
  final String contentExcerpt;

  BiblicalCitation({
    required this.id,
    required this.adviceId,
    required this.biblicalTextId,
    required this.book,
    required this.chapter,
    required this.verse,
    required this.contentExcerpt,
  });

  BiblicalCitation copyWith({
    String? id,
    String? adviceId,
    String? biblicalTextId,
    String? book,
    int? chapter,
    int? verse,
    String? contentExcerpt,
  }) => BiblicalCitation(
    id: id ?? this.id,
    adviceId: adviceId ?? this.adviceId,
    biblicalTextId: biblicalTextId ?? this.biblicalTextId,
    book: book ?? this.book,
    chapter: chapter ?? this.chapter,
    verse: verse ?? this.verse,
    contentExcerpt: contentExcerpt ?? this.contentExcerpt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'adviceId': adviceId,
    'biblicalTextId': biblicalTextId,
    'book': book,
    'chapter': chapter,
    'verse': verse,
    'contentExcerpt': contentExcerpt,
  };

  factory BiblicalCitation.fromMap(Map<String, dynamic> map) =>
      BiblicalCitation(
        id: map['id'] as String,
        adviceId: map['adviceId'] as String,
        biblicalTextId: map['biblicalTextId'] as String,
        book: map['book'] as String,
        chapter: map['chapter'] as int,
        verse: map['verse'] as int,
        contentExcerpt: map['contentExcerpt'] as String,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BiblicalCitation &&
        other.id == id &&
        other.adviceId == adviceId &&
        other.biblicalTextId == biblicalTextId &&
        other.book == book &&
        other.chapter == chapter &&
        other.verse == verse &&
        other.contentExcerpt == contentExcerpt;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      adviceId.hashCode ^
      biblicalTextId.hashCode ^
      book.hashCode ^
      chapter.hashCode ^
      verse.hashCode ^
      contentExcerpt.hashCode;

  @override
  String toString() =>
      'BiblicalCitation(id: $id, adviceId: $adviceId, biblicalTextId: '
      '$biblicalTextId, book: $book, chapter: $chapter, verse: $verse, '
      'contentExcerpt: $contentExcerpt)';
}

class TheologicalCitation {
  final String id;
  final String adviceId;
  final String theologicalWorkId;
  final String workTitle;
  final String author;
  final String section;
  final String contentExcerpt;

  TheologicalCitation({
    required this.id,
    required this.adviceId,
    required this.theologicalWorkId,
    required this.workTitle,
    required this.author,
    required this.section,
    required this.contentExcerpt,
  });

  TheologicalCitation copyWith({
    String? id,
    String? adviceId,
    String? theologicalWorkId,
    String? workTitle,
    String? author,
    String? section,
    String? contentExcerpt,
  }) => TheologicalCitation(
    id: id ?? this.id,
    adviceId: adviceId ?? this.adviceId,
    theologicalWorkId: theologicalWorkId ?? this.theologicalWorkId,
    workTitle: workTitle ?? this.workTitle,
    author: author ?? this.author,
    section: section ?? this.section,
    contentExcerpt: contentExcerpt ?? this.contentExcerpt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'adviceId': adviceId,
    'theologicalWorkId': theologicalWorkId,
    'workTitle': workTitle,
    'author': author,
    'section': section,
    'contentExcerpt': contentExcerpt,
  };

  factory TheologicalCitation.fromMap(Map<String, dynamic> map) =>
      TheologicalCitation(
        id: map['id'] as String,
        adviceId: map['adviceId'] as String,
        theologicalWorkId: map['theologicalWorkId'] as String,
        workTitle: map['workTitle'] as String,
        author: map['author'] as String,
        section: map['section'] as String,
        contentExcerpt: map['contentExcerpt'] as String,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is TheologicalCitation &&
        other.id == id &&
        other.adviceId == adviceId &&
        other.theologicalWorkId == theologicalWorkId &&
        other.workTitle == workTitle &&
        other.author == author &&
        other.section == section &&
        other.contentExcerpt == contentExcerpt;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      adviceId.hashCode ^
      theologicalWorkId.hashCode ^
      workTitle.hashCode ^
      author.hashCode ^
      section.hashCode ^
      contentExcerpt.hashCode;

  @override
  String toString() =>
      'TheologicalCitation(id: $id, adviceId: $adviceId, '
      'theologicalWorkId: $theologicalWorkId, workTitle: $workTitle, author: '
      '$author, section: $section, contentExcerpt: $contentExcerpt)';
}
