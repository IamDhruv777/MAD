import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/workout_log_entity.dart';
import '../../domain/repositories/log_repository.dart';
import '../datasources/log_remote_datasource.dart';
import '../models/workout_log_model.dart';

class LogRepositoryImpl implements LogRepository {
  final LogRemoteDataSource remoteDataSource;

  LogRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, WorkoutLogEntity>> getLogById(String logId) async {
    try {
      final log = await remoteDataSource.getLogById(logId);
      return Right(log);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<WorkoutLogEntity>>> getLogsInRange(String userId, DateTime start, DateTime end) async {
    try {
      final logs = await remoteDataSource.getLogsInRange(userId, start, end);
      return Right(logs);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<WorkoutLogEntity>> getUserLogs(String userId, {int limit = 20}) {
    return remoteDataSource.getUserLogs(userId, limit: limit);
  }

  @override
  Future<Either<Failure, Unit>> logWorkout(WorkoutLogModel log) async {
    try {
      await remoteDataSource.logWorkout(log);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
