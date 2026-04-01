import 'plant_type.dart';

class PlantInstance {
  const PlantInstance({
    required this.id,
    required this.type,
    required this.plantedAt,
    required this.positionIndex,
  });

  final String id;
  final PlantType type;
  final DateTime plantedAt;
  final int positionIndex;

  PlantInstance copyWith({
    String? id,
    PlantType? type,
    DateTime? plantedAt,
    int? positionIndex,
  }) {
    return PlantInstance(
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

  factory PlantInstance.fromJson(Map<String, dynamic> json) {
    return PlantInstance(
      id: json['id'] as String,
      type: PlantType.values.byName(json['type'] as String),
      plantedAt: DateTime.parse(json['plantedAt'] as String),
      positionIndex: json['positionIndex'] as int? ?? 0,
    );
  }
}
