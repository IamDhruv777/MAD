import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/models/diet_log_model.dart';
import '../../data/repositories/diet_repository.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';

class DietProvider extends ChangeNotifier {
  final DietRepository firestoreRepository;
  final DietRepository demoRepository;
  final AuthProvider authProvider;
  
  StreamSubscription<DietLogModel?>? _dietSubscription;

  DietProvider({
    required this.firestoreRepository,
    required this.demoRepository,
    required this.authProvider,
  }) {
    _init();
    authProvider.addListener(_init);
  }

  DietLogModel? _todayLog;
  DietLogModel? get todayLog => _todayLog;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  DietRepository get _activeRepository {
    final user = authProvider.user;
    if (user != null && user.email == 'test@gympal.com') {
      return demoRepository;
    }
    return firestoreRepository;
  }

  void _init() {
    final user = authProvider.user;
    _dietSubscription?.cancel();
    
    if (user != null) {
      _setLoading(true);
      _dietSubscription = _activeRepository.getTodayDietLog(user.id).listen(
        (log) {
          _todayLog = log;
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
      _todayLog = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> addMealFood({
    required String mealType, 
    required int calories,
    int protein = 0,
    int carbs = 0,
    int fats = 0,
  }) async {
    final user = authProvider.user;
    if (user == null) return false;

    _setLoading(true);
    _errorMessage = null;

    final result = await _activeRepository.addMealCalories(
      user.id, 
      mealType, 
      calories,
      protein,
      carbs,
      fats,
    );
    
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

  @override
  void dispose() {
    _dietSubscription?.cancel();
    authProvider.removeListener(_init);
    super.dispose();
  }
}
