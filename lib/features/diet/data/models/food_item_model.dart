import 'package:equatable/equatable.dart';

class FoodItemModel extends Equatable {
  final String id;
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;
  final String imageUrl;
  final String defaultMealType;

  const FoodItemModel({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.imageUrl,
    required this.defaultMealType,
  });

  @override
  List<Object?> get props => [id, name, calories, protein, carbs, fats, imageUrl, defaultMealType];
}
