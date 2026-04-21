import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/water_log_entity.dart';

class WaterLogModel extends WaterLogEntity {
  const WaterLogModel({
    required super.id,
    required super.userId,
    required super.date,
    required super.totalMl,
    required super.logs,
    required super.dailyGoalMl,
  });

  factory WaterLogModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    return WaterLogModel(
      id: documentId,
      userId: data['userId'] ?? '',
      date: data['date'] ?? '',
      totalMl: data['totalMl']?.toInt() ?? 0,
      dailyGoalMl: data['dailyGoalMl']?.toInt() ?? 2500,
      logs: (data['logs'] as List<dynamic>? ?? []).map((l) {
        final lMap = l as Map<String, dynamic>;
        return WaterIntakeEntry(
          ml: lMap['ml']?.toInt() ?? 0,
          time: lMap['time'] != null ? (lMap['time'] as Timestamp).toDate() : DateTime.now(),
        );
      }).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': date,
      'totalMl': totalMl,
      'dailyGoalMl': dailyGoalMl,
      'logs': logs.map((l) => {
        'ml': l.ml,
        'time': Timestamp.fromDate(l.time),
      }).toList(),
    };
  }
}
