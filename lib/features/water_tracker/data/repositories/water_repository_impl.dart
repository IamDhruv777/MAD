import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/water_log_entity.dart';
import '../../domain/repositories/water_repository.dart';
import '../datasources/water_remote_datasource.dart';

class WaterRepositoryImpl implements WaterRepository {
  final WaterRemoteDataSource remoteDataSource;

  WaterRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Unit>> addWaterLog(String userId, int ml) async {
    try {
      await remoteDataSource.addWaterLog(userId, ml);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<WaterLogEntity?> getTodayWaterLog(String userId) {
    return remoteDataSource.getTodayWaterLog(userId);
  }

  @override
  Future<Either<Failure, List<WaterLogEntity>>> getWeeklyWaterLogs(String userId) async {
    try {
      final logs = await remoteDataSource.getWeeklyWaterLogs(userId);
      return Right(logs);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateDailyGoal(String userId, int goalMl) async {
    try {
      await remoteDataSource.updateDailyGoal(userId, goalMl);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
