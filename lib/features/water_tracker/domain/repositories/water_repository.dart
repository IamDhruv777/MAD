import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/water_log_entity.dart';

abstract class WaterRepository {
  Future<Either<Failure, Unit>> addWaterLog(String userId, int ml);
  Stream<WaterLogEntity?> getTodayWaterLog(String userId);
  Future<Either<Failure, Unit>> updateDailyGoal(String userId, int goalMl);
  Future<Either<Failure, List<WaterLogEntity>>> getWeeklyWaterLogs(String userId);
}
