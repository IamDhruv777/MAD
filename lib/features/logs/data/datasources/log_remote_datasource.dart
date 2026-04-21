import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/workout_log_model.dart';

abstract class LogRemoteDataSource {
  Future<void> logWorkout(WorkoutLogModel log);
  Stream<List<WorkoutLogModel>> getUserLogs(String userId, {int limit = 20});
  Future<List<WorkoutLogModel>> getLogsInRange(String userId, DateTime start, DateTime end);
  Future<WorkoutLogModel> getLogById(String logId);
}

class LogRemoteDataSourceImpl implements LogRemoteDataSource {
  final FirebaseFirestore firestore;

  LogRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> logWorkout(WorkoutLogModel log) async {
    final docRef = firestore.collection('workout_logs').doc();
    await docRef.set(log.toMap());

    // Update the user's total workouts count and last workout date
    final userRef = firestore.collection('users').doc(log.userId);
    await userRef.update({
      'totalWorkouts': FieldValue.increment(1),
      'lastWorkoutDate': Timestamp.fromDate(log.date),
    });
  }

  @override
  Future<WorkoutLogModel> getLogById(String logId) async {
    final doc = await firestore.collection('workout_logs').doc(logId).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('Workout log not found');
    }
    return WorkoutLogModel.fromFirestore(doc.data()!, doc.id);
  }

  @override
  Future<List<WorkoutLogModel>> getLogsInRange(String userId, DateTime start, DateTime end) async {
    final snapshot = await firestore.collection('workout_logs')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .get();
        
    return snapshot.docs.map((doc) => WorkoutLogModel.fromFirestore(doc.data(), doc.id)).toList();
  }

  @override
  Stream<List<WorkoutLogModel>> getUserLogs(String userId, {int limit = 20}) {
    return firestore.collection('workout_logs')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => WorkoutLogModel.fromFirestore(doc.data(), doc.id)).toList());
  }
}
