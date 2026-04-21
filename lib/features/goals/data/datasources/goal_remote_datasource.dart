import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/goal_model.dart';

abstract class GoalRemoteDataSource {
  Future<void> createGoal(GoalModel goal);
  Stream<List<GoalModel>> getActiveGoals(String userId);
  Future<void> updateGoalProgress(String goalId, double currentValue);
  Future<void> completeGoal(String goalId);
  Future<void> deleteGoal(String goalId);
}

class GoalRemoteDataSourceImpl implements GoalRemoteDataSource {
  final FirebaseFirestore firestore;

  GoalRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> completeGoal(String goalId) async {
    await firestore.collection('goals').doc(goalId).update({
      'isCompleted': true,
      'completedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> createGoal(GoalModel goal) async {
    final docRef = firestore.collection('goals').doc();
    await docRef.set(goal.toMap());
  }

  @override
  Future<void> deleteGoal(String goalId) async {
    await firestore.collection('goals').doc(goalId).delete();
  }

  @override
  Stream<List<GoalModel>> getActiveGoals(String userId) {
    return firestore.collection('goals')
        .where('userId', isEqualTo: userId)
        .where('isCompleted', isEqualTo: false)
        .orderBy('deadline', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => GoalModel.fromFirestore(doc.data(), doc.id)).toList());
  }

  @override
  Future<void> updateGoalProgress(String goalId, double currentValue) async {
    await firestore.collection('goals').doc(goalId).update({
      'currentValue': currentValue,
    });
  }
}
