import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.age,
    required super.gender,
    required super.height,
    required super.weight,
    required super.goal,
    required super.profileImageUrl,
    required super.streakCount,
    required super.longestStreak,
    super.lastWorkoutDate,
    required super.totalWorkouts,
    required super.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      id: documentId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      age: map['age']?.toInt() ?? 0,
      gender: map['gender'] ?? '',
      height: map['height']?.toDouble() ?? 0.0,
      weight: map['weight']?.toDouble() ?? 0.0,
      goal: map['goal'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
      streakCount: map['streakCount']?.toInt() ?? 0,
      longestStreak: map['longestStreak']?.toInt() ?? 0,
      lastWorkoutDate: map['lastWorkoutDate'] != null 
          ? (map['lastWorkoutDate'] as Timestamp).toDate() 
          : null,
      totalWorkouts: map['totalWorkouts']?.toInt() ?? 0,
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'age': age,
      'gender': gender,
      'height': height,
      'weight': weight,
      'goal': goal,
      'profileImageUrl': profileImageUrl,
      'streakCount': streakCount,
      'longestStreak': longestStreak,
      'lastWorkoutDate': lastWorkoutDate != null ? Timestamp.fromDate(lastWorkoutDate!) : null,
      'totalWorkouts': totalWorkouts,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
