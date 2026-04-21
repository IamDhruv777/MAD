import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/workout_entity.dart';
import '../../data/models/workout_model.dart';

abstract class WorkoutRepository {
  Future<Either<Failure, Unit>> createWorkout(WorkoutModel workout);
  Stream<List<WorkoutEntity>> getUserWorkouts(String userId);
  Future<Either<Failure, Unit>> updateWorkout(String workoutId, Map<String, dynamic> data);
  Future<Either<Failure, Unit>> deleteWorkout(String workoutId);
}
