import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/repositories/workout_repository.dart';
import '../datasources/workout_remote_datasource.dart';
import '../models/workout_model.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  final WorkoutRemoteDataSource remoteDataSource;

  WorkoutRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Unit>> createWorkout(WorkoutModel workout) async {
    try {
      await remoteDataSource.createWorkout(workout);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<WorkoutEntity>> getUserWorkouts(String userId) {
    return remoteDataSource.getUserWorkouts(userId);
  }

  @override
  Future<Either<Failure, Unit>> updateWorkout(String workoutId, Map<String, dynamic> data) async {
    try {
      await remoteDataSource.updateWorkout(workoutId, data);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteWorkout(String workoutId) async {
    try {
      await remoteDataSource.deleteWorkout(workoutId);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
