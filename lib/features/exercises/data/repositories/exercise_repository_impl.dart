import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/exercise_entity.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../datasources/exercise_remote_datasource.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  final ExerciseRemoteDataSource remoteDataSource;
  // TODO: Add local caching with Hive (exercise_local_datasource.dart)

  ExerciseRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ExerciseEntity>>> filterByMuscle(String muscleGroup) async {
    try {
      final models = await remoteDataSource.filterByMuscle(muscleGroup);
      return Right(models);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ExerciseEntity>> getExerciseById(String exerciseId) async {
    try {
      final model = await remoteDataSource.getExerciseById(exerciseId);
      return Right(model);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ExerciseEntity>>> getExercises({DocumentSnapshot? lastDoc, int limit = 20}) async {
    try {
      final models = await remoteDataSource.getExercises(lastDoc: lastDoc, limit: limit);
      return Right(models);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ExerciseEntity>>> searchExercises(String query) async {
    try {
      final models = await remoteDataSource.searchExercises(query);
      return Right(models);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
