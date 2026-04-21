import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final int age;
  final String gender;
  final double height;
  final double weight;
  final String goal;
  final String profileImageUrl;
  final int streakCount;
  final int longestStreak;
  final DateTime? lastWorkoutDate;
  final int totalWorkouts;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    required this.goal,
    required this.profileImageUrl,
    required this.streakCount,
    required this.longestStreak,
    this.lastWorkoutDate,
    required this.totalWorkouts,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        age,
        gender,
        height,
        weight,
        goal,
        profileImageUrl,
        streakCount,
        longestStreak,
        lastWorkoutDate,
        totalWorkouts,
        createdAt,
      ];
}
