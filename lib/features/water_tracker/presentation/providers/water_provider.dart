import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/water_log_entity.dart';
import '../../domain/repositories/water_repository.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';

class WaterProvider extends ChangeNotifier {
  final WaterRepository firestoreRepository;
  final WaterRepository demoRepository;
  final AuthProvider authProvider;
  
  StreamSubscription<WaterLogEntity?>? _waterSubscription;

  WaterProvider({
    required this.firestoreRepository,
    required this.demoRepository,
    required this.authProvider,
  }) {
    _init();
    authProvider.addListener(_init);
  }

  WaterLogEntity? _todayLog;
  WaterLogEntity? get todayLog => _todayLog;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  WaterRepository get _activeRepository {
    final user = authProvider.user;
    if (user != null && user.email == 'test@gympal.com') {
      return demoRepository;
    }
    return firestoreRepository;
  }

  void _init() {
    final user = authProvider.user;
    _waterSubscription?.cancel();
    
    if (user != null) {
      _setLoading(true);
      _waterSubscription = _activeRepository.getTodayWaterLog(user.id).listen(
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

  Future<bool> addWater(int ml) async {
    final user = authProvider.user;
    if (user == null) return false;

    _setLoading(true);
    _errorMessage = null;

    final result = await _activeRepository.addWaterLog(user.id, ml);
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

  Future<bool> updateDailyGoal(int goalMl) async {
    final user = authProvider.user;
    if (user == null) return false;

    _setLoading(true);
    final result = await _activeRepository.updateDailyGoal(user.id, goalMl);
    _setLoading(false);
    return result.isRight();
  }

  @override
  void dispose() {
    _waterSubscription?.cancel();
    authProvider.removeListener(_init);
    super.dispose();
  }
}
