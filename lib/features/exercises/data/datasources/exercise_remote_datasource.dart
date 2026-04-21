import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/exercise_model.dart';

abstract class ExerciseRemoteDataSource {
  Future<List<ExerciseModel>> getExercises({DocumentSnapshot? lastDoc, int limit = 20});
  Future<List<ExerciseModel>> searchExercises(String query);
  Future<List<ExerciseModel>> filterByMuscle(String muscleGroup);
  Future<ExerciseModel> getExerciseById(String exerciseId);
}

class ExerciseRemoteDataSourceImpl implements ExerciseRemoteDataSource {
  final FirebaseFirestore firestore;

  ExerciseRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<ExerciseModel>> getExercises({DocumentSnapshot? lastDoc, int limit = 20}) async {
    Query query = firestore.collection('exercises').orderBy('name').limit(limit);
    
    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }
    
    final snapshot = await query.get();
    return snapshot.docs.map((doc) => ExerciseModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id)).toList();
  }

  @override
  Future<ExerciseModel> getExerciseById(String exerciseId) async {
    final doc = await firestore.collection('exercises').doc(exerciseId).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('Exercise not found');
    }
    return ExerciseModel.fromFirestore(doc.data()!, doc.id);
  }

  @override
  Future<List<ExerciseModel>> filterByMuscle(String muscleGroup) async {
    final snapshot = await firestore.collection('exercises').where('muscleGroup', isEqualTo: muscleGroup).get();
    return snapshot.docs.map((doc) => ExerciseModel.fromFirestore(doc.data(), doc.id)).toList();
  }

  @override
  Future<List<ExerciseModel>> searchExercises(String queryStr) async {
    // Simple query approach since full-text search requires Algolia/Elasticsearch
    // Filtering on client side is needed if exact match isn't available
    final snapshot = await firestore.collection('exercises')
        .where('name', isGreaterThanOrEqualTo: queryStr)
        .where('name', isLessThanOrEqualTo: '$queryStr\uf8ff')
        .get();
    return snapshot.docs.map((doc) => ExerciseModel.fromFirestore(doc.data(), doc.id)).toList();
  }
}
