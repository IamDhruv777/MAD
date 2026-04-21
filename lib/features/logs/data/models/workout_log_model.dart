import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/workout_log_entity.dart';

class WorkoutLogModel extends WorkoutLogEntity {
  const WorkoutLogModel({
    required super.id,
    required super.userId,
    required super.workoutId,
    required super.workoutName,
    required super.date,
    required super.totalDuration,
    required super.totalVolume,
    required super.exercises,
    required super.notes,
    required super.rating,
  });

  factory WorkoutLogModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    return WorkoutLogModel(
      id: documentId,
      userId: data['userId'] ?? '',
      workoutId: data['workoutId'] ?? '',
      workoutName: data['workoutName'] ?? '',
      date: data['date'] != null ? (data['date'] as Timestamp).toDate() : DateTime.now(),
      totalDuration: data['totalDuration']?.toInt() ?? 0,
      totalVolume: data['totalVolume']?.toDouble() ?? 0.0,
      notes: data['notes'] ?? '',
      rating: data['rating']?.toInt() ?? 0,
      exercises: (data['exercises'] as List<dynamic>? ?? []).map((ex) {
        final exMap = ex as Map<String, dynamic>;
        return LogExerciseEntity(
          exerciseId: exMap['exerciseId'] ?? '',
          exerciseName: exMap['exerciseName'] ?? '',
          sets: (exMap['sets'] as List<dynamic>? ?? []).map((s) {
            final sMap = s as Map<String, dynamic>;
            return LogSetEntity(
              reps: sMap['reps']?.toInt() ?? 0,
              weight: sMap['weight']?.toDouble() ?? 0.0,
              isCompleted: sMap['isCompleted'] ?? false,
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'workoutId': workoutId,
      'workoutName': workoutName,
      'date': Timestamp.fromDate(date),
      'totalDuration': totalDuration,
      'totalVolume': totalVolume,
      'notes': notes,
      'rating': rating,
      'exercises': exercises.map((e) => {
        'exerciseId': e.exerciseId,
        'exerciseName': e.exerciseName,
        'sets': e.sets.map((s) => {
          'reps': s.reps,
          'weight': s.weight,
          'isCompleted': s.isCompleted,
        }).toList(),
      }).toList(),
    };
  }
}
