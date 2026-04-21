import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/repositories/workout_repository.dart';
import '../models/workout_model.dart';

class DemoWorkoutRepositoryImpl implements WorkoutRepository {
  final List<WorkoutModel> _demoWorkouts = [
    WorkoutModel(
      id: 'demo_w1',
      userId: 'test_user',
      workoutName: 'Upper Body Power',
      description: 'Heavy compound movements for upper body.',
      exerciseIds: ['chest_1', 'back_4', 'shoulders_1'],
      estimatedDuration: 60,
      targetMuscles: ['Chest', 'Back', 'Shoulders'],
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    WorkoutModel(
      id: 'demo_w2',
      userId: 'test_user',
      workoutName: 'Leg Day Killer',
      description: 'Intense lower body session.',
      exerciseIds: ['legs_1', 'legs_2', 'legs_3'],
      estimatedDuration: 75,
      targetMuscles: ['Legs', 'Glutes'],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      updatedAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  @override
  Future<Either<Failure, Unit>> createWorkout(WorkoutModel workout) async {
    _demoWorkouts.insert(0, workout);
    return const Right(unit);
  }

  @override
  Stream<List<WorkoutEntity>> getUserWorkouts(String userId) {
    return Stream.value(_demoWorkouts);
  }

  @override
  Future<Either<Failure, Unit>> updateWorkout(String workoutId, Map<String, dynamic> data) async {
    final index = _demoWorkouts.indexWhere((w) => w.id == workoutId);
    if (index != -1) {
      final old = _demoWorkouts[index];
      _demoWorkouts[index] = WorkoutModel(
        id: old.id,
        userId: old.userId,
        workoutName: data['workoutName'] ?? old.workoutName,
        description: data['description'] ?? old.description,
        exerciseIds: data['exerciseIds'] != null ? List<String>.from(data['exerciseIds']) : old.exerciseIds,
        estimatedDuration: data['estimatedDuration'] != null ? data['estimatedDuration'].toInt() : old.estimatedDuration,
        targetMuscles: data['targetMuscles'] != null ? List<String>.from(data['targetMuscles']) : old.targetMuscles,
        createdAt: old.createdAt,
        updatedAt: DateTime.now(),
      );
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteWorkout(String workoutId) async {
    _demoWorkouts.removeWhere((w) => w.id == workoutId);
    return const Right(unit);
  }
}
