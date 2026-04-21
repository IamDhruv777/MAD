import 'package:equatable/equatable.dart';

class PrEntity extends Equatable {
  final String id;
  final String exerciseId;
  final String exerciseName;
  final double weightKg;
  final int reps;
  final DateTime achievedAt;

  const PrEntity({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.weightKg,
    required this.reps,
    required this.achievedAt,
  });

  @override
  List<Object?> get props => [id, exerciseId, weightKg, reps, achievedAt];
}
