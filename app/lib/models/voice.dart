class Voice {
  final String identifier;
  final String name;
  final String languageLocale;
  final String gender;

  Voice({
    required this.identifier,
    required this.name,
    required this.languageLocale,
    required this.gender,
  });

  factory Voice.fromMap(Map<String, dynamic> map) => Voice(
    identifier: map['identifier'] as String? ?? map['name'] as String,
    name: map['name'] as String,
    languageLocale: map['locale'] as String,
    gender: map['gender'] as String? ?? '',
  );
}
