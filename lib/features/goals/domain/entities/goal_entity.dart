import 'package:equatable/equatable.dart';

class GoalEntity extends Equatable {
  final String id;
  final String userId;
  final String type;
  final String title;
  final double targetValue;
  final double currentValue;
  final String unit;
  final DateTime startDate;
  final DateTime deadline;
  final bool isCompleted;
  final DateTime? completedAt;

  const GoalEntity({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.startDate,
    required this.deadline,
    required this.isCompleted,
    this.completedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        title,
        targetValue,
        currentValue,
        unit,
        startDate,
        deadline,
        isCompleted,
        completedAt,
      ];
}
