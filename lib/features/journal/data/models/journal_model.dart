import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/journal_entity.dart';

class JournalModel extends JournalEntity {
  const JournalModel({
    required super.id,
    required super.userId,
    required super.date,
    required super.title,
    required super.content,
    required super.mood,
    super.workoutLogId,
  });

  factory JournalModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    return JournalModel(
      id: documentId,
      userId: data['userId'] ?? '',
      date: data['date'] != null ? (data['date'] as Timestamp).toDate() : DateTime.now(),
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      mood: data['mood'] ?? '',
      workoutLogId: data['workoutLogId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'title': title,
      'content': content,
      'mood': mood,
      'workoutLogId': workoutLogId,
    };
  }
}
