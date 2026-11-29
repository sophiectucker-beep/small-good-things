class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.text,
    required this.createdAt,
    this.lifeId,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final String? lifeId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'lifeId': lifeId,
      'plantId': lifeId,
    };
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lifeId: json['lifeId'] as String? ?? json['plantId'] as String?,
    );
  }

  JournalEntry copyWith({
    String? id,
    String? text,
    DateTime? createdAt,
    String? lifeId,
    bool clearLifeId = false,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      lifeId: clearLifeId ? null : (lifeId ?? this.lifeId),
    );
  }
}
