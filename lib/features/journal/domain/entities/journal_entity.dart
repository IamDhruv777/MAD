import 'package:equatable/equatable.dart';

class JournalEntity extends Equatable {
  final String id;
  final String userId;
  final DateTime date;
  final String title;
  final String content;
  final String mood; // great/good/okay/tired/bad
  final String? workoutLogId;

  const JournalEntity({
    required this.id,
    required this.userId,
    required this.date,
    required this.title,
    required this.content,
    required this.mood,
    this.workoutLogId,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        title,
        content,
        mood,
        workoutLogId,
      ];
}
