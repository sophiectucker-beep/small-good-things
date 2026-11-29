import 'life_type.dart';

class LifeInstance {
  const LifeInstance({
    required this.id,
    required this.type,
    required this.plantedAt,
    required this.positionIndex,
  });

  final String id;
  final LifeType type;
  final DateTime plantedAt;
  final int positionIndex;

  LifeInstance copyWith({
    String? id,
    LifeType? type,
    DateTime? plantedAt,
    int? positionIndex,
  }) {
    return LifeInstance(
      id: id ?? this.id,
      type: type ?? this.type,
      plantedAt: plantedAt ?? this.plantedAt,
      positionIndex: positionIndex ?? this.positionIndex,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'plantedAt': plantedAt.toIso8601String(),
      'positionIndex': positionIndex,
    };
  }

  factory LifeInstance.fromJson(Map<String, dynamic> json) {
    return LifeInstance(
      id: json['id'] as String,
      type: LifeType.values.byName(json['type'] as String),
      plantedAt: DateTime.parse(json['plantedAt'] as String),
      positionIndex: json['positionIndex'] as int? ?? 0,
    );
  }
}
