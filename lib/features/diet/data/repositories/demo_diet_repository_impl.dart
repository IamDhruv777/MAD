import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../models/diet_log_model.dart';
import 'diet_repository.dart';

class DemoDietRepositoryImpl extends DietRepository {
  DemoDietRepositoryImpl() : super(firestore: FirebaseFirestore.instance);

  final StreamController<DietLogModel?> _streamController = StreamController<DietLogModel?>.broadcast();
  DietLogModel? _currentLog;

  @override
  Stream<DietLogModel?> getTodayDietLog(String userId) {
    if (_currentLog == null) {
      _currentLog = DietLogModel(
        id: '${userId}_demo',
        userId: userId,
        date: DateTime.now(),
        calorieGoal: 2500,
        proteinGoal: 150,
        carbsGoal: 250,
        fatsGoal: 80,
        caloriesConsumed: 1200,
        proteinConsumed: 60,
        carbsConsumed: 100,
        fatsConsumed: 40,
        breakfastCalories: 500,
        lunchCalories: 700,
        dinnerCalories: 0,
        snacksCalories: 0,
      );
      Future.delayed(const Duration(milliseconds: 100), () {
        _streamController.add(_currentLog);
      });
    }
    return _streamController.stream;
  }

  @override
  Future<Either<Failure, void>> updateDietLog(DietLogModel log) async {
    _currentLog = log;
    _streamController.add(_currentLog);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> addMealCalories(String userId, String mealType, int caloriesToAdd, int protein, int carbs, int fats) async {
    if (_currentLog != null) {
      int breakfast = _currentLog!.breakfastCalories;
      int lunch = _currentLog!.lunchCalories;
      int dinner = _currentLog!.dinnerCalories;
      int snacks = _currentLog!.snacksCalories;

      switch(mealType.toLowerCase()) {
        case 'breakfast': breakfast += caloriesToAdd; break;
        case 'lunch': lunch += caloriesToAdd; break;
        case 'dinner': dinner += caloriesToAdd; break;
        case 'snacks': snacks += caloriesToAdd; break;
      }

      _currentLog = _currentLog!.copyWith(
        caloriesConsumed: _currentLog!.caloriesConsumed + caloriesToAdd,
        proteinConsumed: _currentLog!.proteinConsumed + protein,
        carbsConsumed: _currentLog!.carbsConsumed + carbs,
        fatsConsumed: _currentLog!.fatsConsumed + fats,
        breakfastCalories: breakfast,
        lunchCalories: lunch,
        dinnerCalories: dinner,
        snacksCalories: snacks,
      );
      _streamController.add(_currentLog);
    }
    return const Right(null);
  }
}
