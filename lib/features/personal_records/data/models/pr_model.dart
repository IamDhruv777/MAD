import '../../../personal_records/domain/entities/pr_entity.dart';

class PrModel extends PrEntity {
  const PrModel({
    required super.id,
    required super.exerciseId,
    required super.exerciseName,
    required super.weightKg,
    required super.reps,
    required super.achievedAt,
  });

  factory PrModel.fromJson(Map<String, dynamic> json) {
    return PrModel(
      id: json['id'] as String,
      exerciseId: json['exerciseId'] as String,
      exerciseName: json['exerciseName'] as String? ?? '',
      weightKg: (json['weightKg'] as num).toDouble(),
      reps: json['reps'] as int,
      achievedAt: DateTime.parse(json['achievedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'exerciseId': exerciseId,
        'exerciseName': exerciseName,
        'weightKg': weightKg,
        'reps': reps,
        'achievedAt': achievedAt.toIso8601String(),
      };
}
