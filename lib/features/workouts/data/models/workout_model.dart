import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/workout_entity.dart';

class WorkoutModel extends WorkoutEntity {
  const WorkoutModel({
    required super.id,
    required super.userId,
    required super.workoutName,
    required super.description,
    required super.exerciseIds,
    required super.estimatedDuration,
    required super.targetMuscles,
    required super.createdAt,
    required super.updatedAt,
  });

  factory WorkoutModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    return WorkoutModel(
      id: documentId,
      userId: data['userId'] ?? '',
      workoutName: data['workoutName'] ?? '',
      description: data['description'] ?? '',
      exerciseIds: List<String>.from(data['exerciseIds'] ?? []),
      estimatedDuration: data['estimatedDuration']?.toInt() ?? 0,
      targetMuscles: List<String>.from(data['targetMuscles'] ?? []),
      createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : DateTime.now(),
      updatedAt: data['updatedAt'] != null ? (data['updatedAt'] as Timestamp).toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'workoutName': workoutName,
      'description': description,
      'exerciseIds': exerciseIds,
      'estimatedDuration': estimatedDuration,
      'targetMuscles': targetMuscles,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
