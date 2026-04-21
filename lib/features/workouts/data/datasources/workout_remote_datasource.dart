import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/workout_model.dart';

abstract class WorkoutRemoteDataSource {
  Future<void> createWorkout(WorkoutModel workout);
  Stream<List<WorkoutModel>> getUserWorkouts(String userId);
  Future<void> updateWorkout(String workoutId, Map<String, dynamic> data);
  Future<void> deleteWorkout(String workoutId);
}

class WorkoutRemoteDataSourceImpl implements WorkoutRemoteDataSource {
  final FirebaseFirestore firestore;

  WorkoutRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> createWorkout(WorkoutModel workout) async {
    final docRef = firestore.collection('workouts').doc();
    await docRef.set(workout.toMap());
  }

  @override
  Stream<List<WorkoutModel>> getUserWorkouts(String userId) {
    return firestore
        .collection('workouts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => WorkoutModel.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<void> updateWorkout(String workoutId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await firestore.collection('workouts').doc(workoutId).update(data);
  }

  @override
  Future<void> deleteWorkout(String workoutId) async {
    await firestore.collection('workouts').doc(workoutId).delete();
  }
}
