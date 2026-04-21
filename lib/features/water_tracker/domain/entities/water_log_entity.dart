import 'package:equatable/equatable.dart';

class WaterIntakeEntry extends Equatable {
  final int ml;
  final DateTime time;

  const WaterIntakeEntry({required this.ml, required this.time});

  @override
  List<Object?> get props => [ml, time];
}

class WaterLogEntity extends Equatable {
  final String id;
  final String userId;
  final String date; // "YYYY-MM-DD"
  final int totalMl;
  final List<WaterIntakeEntry> logs;
  final int dailyGoalMl;

  const WaterLogEntity({
    required this.id,
    required this.userId,
    required this.date,
    required this.totalMl,
    required this.logs,
    required this.dailyGoalMl,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        totalMl,
        logs,
        dailyGoalMl,
      ];
}
