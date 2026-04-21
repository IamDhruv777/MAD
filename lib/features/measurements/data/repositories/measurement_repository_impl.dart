import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/measurement_entity.dart';
import '../../domain/repositories/measurement_repository.dart';
import '../datasources/measurement_remote_datasource.dart';
import '../models/measurement_model.dart';

class MeasurementRepositoryImpl implements MeasurementRepository {
  final MeasurementRemoteDataSource remoteDataSource;

  MeasurementRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Unit>> addMeasurement(MeasurementModel measurement) async {
    try {
      await remoteDataSource.addMeasurement(measurement);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteMeasurement(String measurementId) async {
    try {
      await remoteDataSource.deleteMeasurement(measurementId);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<MeasurementEntity>> getMeasurements(String userId) {
    return remoteDataSource.getMeasurements(userId);
  }
}
