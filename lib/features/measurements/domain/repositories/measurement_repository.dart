import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/measurement_entity.dart';
import '../../data/models/measurement_model.dart';

abstract class MeasurementRepository {
  Future<Either<Failure, Unit>> addMeasurement(MeasurementModel measurement);
  Stream<List<MeasurementEntity>> getMeasurements(String userId);
  Future<Either<Failure, Unit>> deleteMeasurement(String measurementId);
}
