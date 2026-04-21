import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/repositories/workout_repository.dart';
import '../../data/models/workout_model.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';

class WorkoutProvider extends ChangeNotifier {
  final WorkoutRepository firestoreRepository;
  final WorkoutRepository demoRepository;
  final AuthProvider authProvider;
  
  StreamSubscription<List<WorkoutEntity>>? _workoutsSubscription;

  WorkoutProvider({
    required this.firestoreRepository,
    required this.demoRepository,
    required this.authProvider,
  }) {
    _init();
    authProvider.addListener(_init);
  }

  List<WorkoutEntity> _workouts = [];
  List<WorkoutEntity> get workouts => _workouts;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  WorkoutRepository get _activeRepository {
    final user = authProvider.user;
    if (user != null && user.email == 'test@gympal.com') {
      return demoRepository;
    }
    return firestoreRepository;
  }

  void _init() {
    final user = authProvider.user;
    _workoutsSubscription?.cancel();
    
    if (user != null) {
      _setLoading(true);
      _workoutsSubscription = _activeRepository.getUserWorkouts(user.id).listen(
        (workoutList) {
          _workouts = workoutList;
          _isLoading = false;
          notifyListeners();
        },
        onError: (e) {
          _errorMessage = e.toString();
          _isLoading = false;
          notifyListeners();
        },
      );
    } else {
      _workouts = [];
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> saveWorkout(WorkoutModel workout) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _activeRepository.createWorkout(workout);
    _setLoading(false);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) => true,
    );
  }

  Future<bool> updateWorkout(String workoutId, Map<String, dynamic> data) async {
    _setLoading(true);
    final result = await _activeRepository.updateWorkout(workoutId, data);
    _setLoading(false);
    return result.isRight();
  }

  Future<bool> deleteWorkout(String workoutId) async {
    _setLoading(true);
    final result = await _activeRepository.deleteWorkout(workoutId);
    _setLoading(false);
    return result.isRight();
  }

  @override
  void dispose() {
    _workoutsSubscription?.cancel();
    authProvider.removeListener(_init);
    super.dispose();
  }
}
