import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/diet_log_model.dart';
import 'package:dartz/dartz.dart';

class Failure {
  final String message;
  Failure(this.message);
}

class DietRepository {
  final FirebaseFirestore firestore;

  DietRepository({required this.firestore});

  String _getDateId(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Stream<DietLogModel?> getTodayDietLog(String userId) {
    final now = DateTime.now();
    final docId = '${userId}_${_getDateId(now)}';
    
    return firestore
        .collection('diet_logs')
        .doc(docId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return DietLogModel.fromJson(snapshot.data()!, snapshot.id);
      }
      return null;
    });
  }

  Future<Either<Failure, void>> updateDietLog(DietLogModel log) async {
    try {
      final docId = '${log.userId}_${_getDateId(log.date)}';
      await firestore
          .collection('diet_logs')
          .doc(docId)
          .set(log.toJson(), SetOptions(merge: true));
      return const Right(null);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  Future<Either<Failure, void>> addMealCalories(String userId, String mealType, int caloriesToAdd, int protein, int carbs, int fats) async {
    try {
      final now = DateTime.now();
      final docId = '${userId}_${_getDateId(now)}';
      
      final docRef = firestore.collection('diet_logs').doc(docId);
      final snapshot = await docRef.get();
      
      if (snapshot.exists) {
        // Update existing
        Map<String, dynamic> updates = {
          'caloriesConsumed': FieldValue.increment(caloriesToAdd),
          'proteinConsumed': FieldValue.increment(protein),
          'carbsConsumed': FieldValue.increment(carbs),
          'fatsConsumed': FieldValue.increment(fats),
        };
        
        switch(mealType.toLowerCase()) {
          case 'breakfast': updates['breakfastCalories'] = FieldValue.increment(caloriesToAdd); break;
          case 'lunch': updates['lunchCalories'] = FieldValue.increment(caloriesToAdd); break;
          case 'dinner': updates['dinnerCalories'] = FieldValue.increment(caloriesToAdd); break;
          case 'snacks': updates['snacksCalories'] = FieldValue.increment(caloriesToAdd); break;
        }
        
        await docRef.update(updates);
      } else {
        // Create new
        final newLog = DietLogModel(
          id: docId,
          userId: userId,
          date: now,
          caloriesConsumed: caloriesToAdd,
          proteinConsumed: protein,
          carbsConsumed: carbs,
          fatsConsumed: fats,
          breakfastCalories: mealType.toLowerCase() == 'breakfast' ? caloriesToAdd : 0,
          lunchCalories: mealType.toLowerCase() == 'lunch' ? caloriesToAdd : 0,
          dinnerCalories: mealType.toLowerCase() == 'dinner' ? caloriesToAdd : 0,
          snacksCalories: mealType.toLowerCase() == 'snacks' ? caloriesToAdd : 0,
        );
        await docRef.set(newLog.toJson());
      }
      return const Right(null);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }
}
