import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../personal_records/domain/entities/pr_entity.dart';
import '../../../logs/data/models/workout_log_model.dart';
import '../../data/models/progress_model.dart';

abstract class ProgressRepository {
  Future<Either<Failure, Map<String, int>>> getWeeklyFrequency(String userId, {int weeks = 4});
  Future<Either<Failure, List<Map<String, dynamic>>>> getVolumeProgress(String userId, {int days = 30});
  Future<Either<Failure, Map<String, int>>> getMuscleGroupFrequency(String userId, {int days = 30});
  Future<Either<Failure, List<PREntity>>> checkAndUpdatePRs(String userId, WorkoutLogModel log);
  Future<Either<Failure, Unit>> updateStreak(String userId);
  Future<Either<Failure, ProgressModel>> getDashboardSummary(String userId);
}
