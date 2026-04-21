import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/exercise_entity.dart';

abstract class ExerciseRepository {
  Future<Either<Failure, List<ExerciseEntity>>> getExercises({DocumentSnapshot? lastDoc, int limit = 20});
  Future<Either<Failure, List<ExerciseEntity>>> searchExercises(String query);
  Future<Either<Failure, List<ExerciseEntity>>> filterByMuscle(String muscleGroup);
  Future<Either<Failure, ExerciseEntity>> getExerciseById(String exerciseId);
}
