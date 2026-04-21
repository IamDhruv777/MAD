import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/goal_entity.dart';
import '../../data/models/goal_model.dart';

abstract class GoalRepository {
  Future<Either<Failure, Unit>> createGoal(GoalModel goal);
  Stream<List<GoalEntity>> getActiveGoals(String userId);
  Future<Either<Failure, Unit>> updateGoalProgress(String goalId, double currentValue);
  Future<Either<Failure, Unit>> completeGoal(String goalId);
  Future<Either<Failure, Unit>> deleteGoal(String goalId);
}
