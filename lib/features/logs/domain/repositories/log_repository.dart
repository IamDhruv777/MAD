import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/workout_log_entity.dart';
import '../../data/models/workout_log_model.dart';

abstract class LogRepository {
  Future<Either<Failure, Unit>> logWorkout(WorkoutLogModel log);
  Stream<List<WorkoutLogEntity>> getUserLogs(String userId, {int limit = 20});
  Future<Either<Failure, List<WorkoutLogEntity>>> getLogsInRange(String userId, DateTime start, DateTime end);
  Future<Either<Failure, WorkoutLogEntity>> getLogById(String logId);
}
