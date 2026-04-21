import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/water_log_model.dart';
import '../../domain/entities/water_log_entity.dart';

abstract class WaterRemoteDataSource {
  Future<void> addWaterLog(String userId, int ml);
  Stream<WaterLogModel?> getTodayWaterLog(String userId);
  Future<void> updateDailyGoal(String userId, int goalMl);
  Future<List<WaterLogModel>> getWeeklyWaterLogs(String userId);
}

class WaterRemoteDataSourceImpl implements WaterRemoteDataSource {
  final FirebaseFirestore firestore;

  WaterRemoteDataSourceImpl({required this.firestore});

  String _getTodayString() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  @override
  Future<void> addWaterLog(String userId, int ml) async {
    final todayStr = _getTodayString();
    
    final query = await firestore.collection('water_logs')
        .where('userId', isEqualTo: userId)
        .where('date', isEqualTo: todayStr)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      // Create new doc for today
      final newDocRef = firestore.collection('water_logs').doc();
      final newLog = WaterLogModel(
        id: newDocRef.id,
        userId: userId,
        date: todayStr,
        totalMl: ml,
        logs: [WaterIntakeEntry(ml: ml, time: DateTime.now())],
        dailyGoalMl: 2500, // Default goal
      );
      await newDocRef.set(newLog.toMap());
    } else {
      // Update existing doc
      final docRef = query.docs.first.reference;
      await docRef.update({
        'totalMl': FieldValue.increment(ml),
        'logs': FieldValue.arrayUnion([{
          'ml': ml,
          'time': Timestamp.now(),
        }])
      });
    }
  }

  @override
  Stream<WaterLogModel?> getTodayWaterLog(String userId) {
    final todayStr = _getTodayString();
    return firestore.collection('water_logs')
        .where('userId', isEqualTo: userId)
        .where('date', isEqualTo: todayStr)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            return WaterLogModel.fromFirestore(snapshot.docs.first.data(), snapshot.docs.first.id);
          }
          return null;
        });
  }

  @override
  Future<List<WaterLogModel>> getWeeklyWaterLogs(String userId) async {
    final lastWeek = DateTime.now().subtract(const Duration(days: 7));
    // Complex query by date string or switch to Timestamp logic if required for range lookup.
    // Assuming simple range query on date string ("YYYY-MM-DD" is lexically sortable)
    final lastWeekStr = "${lastWeek.year}-${lastWeek.month.toString().padLeft(2, '0')}-${lastWeek.day.toString().padLeft(2, '0')}";
    
    final snapshot = await firestore.collection('water_logs')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: lastWeekStr)
        .orderBy('date', descending: true)
        .get();
        
    return snapshot.docs.map((doc) => WaterLogModel.fromFirestore(doc.data(), doc.id)).toList();
  }

  @override
  Future<void> updateDailyGoal(String userId, int goalMl) async {
    final todayStr = _getTodayString();
    final query = await firestore.collection('water_logs')
        .where('userId', isEqualTo: userId)
        .where('date', isEqualTo: todayStr)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update({'dailyGoalMl': goalMl});
    }
  }
}
