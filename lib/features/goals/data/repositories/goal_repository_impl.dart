import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/goal_entity.dart';
import '../../domain/repositories/goal_repository.dart';
import '../datasources/goal_remote_datasource.dart';
import '../models/goal_model.dart';

class GoalRepositoryImpl implements GoalRepository {
  final GoalRemoteDataSource remoteDataSource;

  GoalRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Unit>> completeGoal(String goalId) async {
    try {
      await remoteDataSource.completeGoal(goalId);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> createGoal(GoalModel goal) async {
    try {
      await remoteDataSource.createGoal(goal);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteGoal(String goalId) async {
    try {
      await remoteDataSource.deleteGoal(goalId);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<GoalEntity>> getActiveGoals(String userId) {
    return remoteDataSource.getActiveGoals(userId);
  }

  @override
  Future<Either<Failure, Unit>> updateGoalProgress(String goalId, double currentValue) async {
    try {
      await remoteDataSource.updateGoalProgress(goalId, currentValue);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
