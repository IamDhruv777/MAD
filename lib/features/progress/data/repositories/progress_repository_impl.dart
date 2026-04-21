import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/progress_remote_datasource.dart';
import '../models/progress_model.dart';
import '../../../logs/data/models/workout_log_model.dart';
import '../../../personal_records/domain/entities/pr_entity.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  final ProgressRemoteDataSource remoteDataSource;

  ProgressRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<PREntity>>> checkAndUpdatePRs(String userId, WorkoutLogModel log) async {
    try {
      final prs = await remoteDataSource.checkAndUpdatePRs(userId, log);
      return Right(prs);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProgressModel>> getDashboardSummary(String userId) async {
    try {
      final summary = await remoteDataSource.getDashboardSummary(userId);
      return Right(summary);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getMuscleGroupFrequency(String userId, {int days = 30}) async {
    try {
      final freq = await remoteDataSource.getMuscleGroupFrequency(userId, days: days);
      return Right(freq);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getVolumeProgress(String userId, {int days = 30}) async {
    try {
      final prog = await remoteDataSource.getVolumeProgress(userId, days: days);
      return Right(prog);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getWeeklyFrequency(String userId, {int weeks = 4}) async {
    try {
      final freq = await remoteDataSource.getWeeklyFrequency(userId, weeks: weeks);
      return Right(freq);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateStreak(String userId) async {
    try {
      await remoteDataSource.updateStreak(userId);
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
