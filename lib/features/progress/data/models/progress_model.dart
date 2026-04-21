import 'package:equatable/equatable.dart';

class ProgressModel extends Equatable {
  final int currentStreak;
  final int longestStreak;
  final int workoutsThisWeek;
  final double volumeThisWeek;
  final int durationThisWeek;

  const ProgressModel({
    required this.currentStreak,
    required this.longestStreak,
    required this.workoutsThisWeek,
    required this.volumeThisWeek,
    required this.durationThisWeek,
  });

  @override
  List<Object?> get props => [
        currentStreak,
        longestStreak,
        workoutsThisWeek,
        volumeThisWeek,
        durationThisWeek,
      ];
}
