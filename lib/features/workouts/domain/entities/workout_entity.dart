import 'package:equatable/equatable.dart';

class WorkoutEntity extends Equatable {
  final String id;
  final String userId;
  final String workoutName;
  final String description;
  final List<String> exerciseIds;
  final int estimatedDuration;
  final List<String> targetMuscles;
  final DateTime createdAt;
  final DateTime updatedAt;

  const WorkoutEntity({
    required this.id,
    required this.userId,
    required this.workoutName,
    required this.description,
    required this.exerciseIds,
    required this.estimatedDuration,
    required this.targetMuscles,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        workoutName,
        description,
        exerciseIds,
        estimatedDuration,
        targetMuscles,
        createdAt,
        updatedAt,
      ];
}
