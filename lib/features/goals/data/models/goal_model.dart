import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/goal_entity.dart';

class GoalModel extends GoalEntity {
  const GoalModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.title,
    required super.targetValue,
    required super.currentValue,
    required super.unit,
    required super.startDate,
    required super.deadline,
    required super.isCompleted,
    super.completedAt,
  });

  factory GoalModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    return GoalModel(
      id: documentId,
      userId: data['userId'] ?? '',
      type: data['type'] ?? '',
      title: data['title'] ?? '',
      targetValue: data['targetValue']?.toDouble() ?? 0.0,
      currentValue: data['currentValue']?.toDouble() ?? 0.0,
      unit: data['unit'] ?? '',
      startDate: data['startDate'] != null ? (data['startDate'] as Timestamp).toDate() : DateTime.now(),
      deadline: data['deadline'] != null ? (data['deadline'] as Timestamp).toDate() : DateTime.now().add(const Duration(days: 30)),
      isCompleted: data['isCompleted'] ?? false,
      completedAt: data['completedAt'] != null ? (data['completedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'title': title,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'unit': unit,
      'startDate': Timestamp.fromDate(startDate),
      'deadline': Timestamp.fromDate(deadline),
      'isCompleted': isCompleted,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }
}
