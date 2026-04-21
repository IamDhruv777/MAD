import '../../domain/entities/profile_entity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.id,
    required super.name,
    required super.age,
    required super.gender,
    required super.height,
    required super.weight,
    required super.goal,
    required super.profileImageUrl,
    required super.streakCount,
    required super.longestStreak,
    required super.totalWorkouts,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ProfileModel(
      id: documentId,
      name: map['name'] ?? '',
      age: map['age']?.toInt() ?? 0,
      gender: map['gender'] ?? '',
      height: map['height']?.toDouble() ?? 0.0,
      weight: map['weight']?.toDouble() ?? 0.0,
      goal: map['goal'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
      streakCount: map['streakCount']?.toInt() ?? 0,
      longestStreak: map['longestStreak']?.toInt() ?? 0,
      totalWorkouts: map['totalWorkouts']?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'height': height,
      'weight': weight,
      'goal': goal,
      'profileImageUrl': profileImageUrl,
      'streakCount': streakCount,
      'longestStreak': longestStreak,
      'totalWorkouts': totalWorkouts,
    };
  }
}
