import 'package:equatable/equatable.dart';

class LogSetEntity extends Equatable {
  final int reps;
  final double weight;
  final bool isCompleted;

  const LogSetEntity({
    required this.reps,
    required this.weight,
    required this.isCompleted,
  });

  @override
  List<Object?> get props => [reps, weight, isCompleted];
}

class LogExerciseEntity extends Equatable {
  final String exerciseId;
  final String exerciseName;
  final List<LogSetEntity> sets;

  const LogExerciseEntity({
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
  });

  @override
  List<Object?> get props => [exerciseId, exerciseName, sets];
}

class WorkoutLogEntity extends Equatable {
  final String id;
  final String userId;
  final String workoutId;
  final String workoutName;
  final DateTime date;
  final int totalDuration;
  final double totalVolume;
  final List<LogExerciseEntity> exercises;
  final String notes;
  final int rating;

  const WorkoutLogEntity({
    required this.id,
    required this.userId,
    required this.workoutId,
    required this.workoutName,
    required this.date,
    required this.totalDuration,
    required this.totalVolume,
    required this.exercises,
    required this.notes,
    required this.rating,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        workoutId,
        workoutName,
        date,
        totalDuration,
        totalVolume,
        exercises,
        notes,
        rating,
      ];
}
