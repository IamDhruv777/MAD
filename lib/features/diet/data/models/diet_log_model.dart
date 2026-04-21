import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class DietLogModel extends Equatable {
  final String id;
  final String userId;
  final DateTime date;
  
  final int calorieGoal;
  final int proteinGoal;
  final int carbsGoal;
  final int fatsGoal;
  
  final int caloriesConsumed;
  final int proteinConsumed;
  final int carbsConsumed;
  final int fatsConsumed;
  
  final int breakfastCalories;
  final int lunchCalories;
  final int dinnerCalories;
  final int snacksCalories;

  const DietLogModel({
    required this.id,
    required this.userId,
    required this.date,
    this.calorieGoal = 2000,
    this.proteinGoal = 120,
    this.carbsGoal = 200,
    this.fatsGoal = 65,
    this.caloriesConsumed = 0,
    this.proteinConsumed = 0,
    this.carbsConsumed = 0,
    this.fatsConsumed = 0,
    this.breakfastCalories = 0,
    this.lunchCalories = 0,
    this.dinnerCalories = 0,
    this.snacksCalories = 0,
  });

  factory DietLogModel.fromJson(Map<String, dynamic> json, String documentId) {
    return DietLogModel(
      id: documentId,
      userId: json['userId'] as String? ?? '',
      date: (json['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      calorieGoal: json['calorieGoal'] as int? ?? 2000,
      proteinGoal: json['proteinGoal'] as int? ?? 120,
      carbsGoal: json['carbsGoal'] as int? ?? 200,
      fatsGoal: json['fatsGoal'] as int? ?? 65,
      caloriesConsumed: json['caloriesConsumed'] as int? ?? 0,
      proteinConsumed: json['proteinConsumed'] as int? ?? 0,
      carbsConsumed: json['carbsConsumed'] as int? ?? 0,
      fatsConsumed: json['fatsConsumed'] as int? ?? 0,
      breakfastCalories: json['breakfastCalories'] as int? ?? 0,
      lunchCalories: json['lunchCalories'] as int? ?? 0,
      dinnerCalories: json['dinnerCalories'] as int? ?? 0,
      snacksCalories: json['snacksCalories'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'calorieGoal': calorieGoal,
      'proteinGoal': proteinGoal,
      'carbsGoal': carbsGoal,
      'fatsGoal': fatsGoal,
      'caloriesConsumed': caloriesConsumed,
      'proteinConsumed': proteinConsumed,
      'carbsConsumed': carbsConsumed,
      'fatsConsumed': fatsConsumed,
      'breakfastCalories': breakfastCalories,
      'lunchCalories': lunchCalories,
      'dinnerCalories': dinnerCalories,
      'snacksCalories': snacksCalories,
    };
  }

  DietLogModel copyWith({
    String? id,
    String? userId,
    DateTime? date,
    int? calorieGoal,
    int? proteinGoal,
    int? carbsGoal,
    int? fatsGoal,
    int? caloriesConsumed,
    int? proteinConsumed,
    int? carbsConsumed,
    int? fatsConsumed,
    int? breakfastCalories,
    int? lunchCalories,
    int? dinnerCalories,
    int? snacksCalories,
  }) {
    return DietLogModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      proteinGoal: proteinGoal ?? this.proteinGoal,
      carbsGoal: carbsGoal ?? this.carbsGoal,
      fatsGoal: fatsGoal ?? this.fatsGoal,
      caloriesConsumed: caloriesConsumed ?? this.caloriesConsumed,
      proteinConsumed: proteinConsumed ?? this.proteinConsumed,
      carbsConsumed: carbsConsumed ?? this.carbsConsumed,
      fatsConsumed: fatsConsumed ?? this.fatsConsumed,
      breakfastCalories: breakfastCalories ?? this.breakfastCalories,
      lunchCalories: lunchCalories ?? this.lunchCalories,
      dinnerCalories: dinnerCalories ?? this.dinnerCalories,
      snacksCalories: snacksCalories ?? this.snacksCalories,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        calorieGoal,
        proteinGoal,
        carbsGoal,
        fatsGoal,
        caloriesConsumed,
        proteinConsumed,
        carbsConsumed,
        fatsConsumed,
        breakfastCalories,
        lunchCalories,
        dinnerCalories,
        snacksCalories,
      ];
}
