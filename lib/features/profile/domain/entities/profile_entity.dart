import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String id;
  final String name;
  final int age;
  final String gender;
  final double height;
  final double weight;
  final String goal;
  final String profileImageUrl;
  final int streakCount;
  final int longestStreak;
  final int totalWorkouts;

  const ProfileEntity({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    required this.goal,
    required this.profileImageUrl,
    required this.streakCount,
    required this.longestStreak,
    required this.totalWorkouts,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        age,
        gender,
        height,
        weight,
        goal,
        profileImageUrl,
        streakCount,
        longestStreak,
        totalWorkouts,
      ];
}
