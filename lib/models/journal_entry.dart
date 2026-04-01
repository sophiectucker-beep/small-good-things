class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.text,
    required this.createdAt,
    this.plantId,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final String? plantId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'plantId': plantId,
    };
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      plantId: json['plantId'] as String?,
    );
  }

  JournalEntry copyWith({
    String? id,
    String? text,
    DateTime? createdAt,
    String? plantId,
    bool clearPlantId = false,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      plantId: clearPlantId ? null : (plantId ?? this.plantId),
    );
  }
}
