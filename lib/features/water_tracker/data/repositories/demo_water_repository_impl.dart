import 'dart:async';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/water_log_entity.dart';
import '../../domain/repositories/water_repository.dart';

class DemoWaterRepositoryImpl implements WaterRepository {
  WaterLogEntity? _todayLog;
  final StreamController<WaterLogEntity?> _sc = StreamController<WaterLogEntity?>.broadcast();

  DemoWaterRepositoryImpl() {
    _initDemoData();
  }

  void _initDemoData() {
    final now = DateTime.now();
    _todayLog = WaterLogEntity(
      id: 'demo_water_1',
      userId: 'test_user',
      date: "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      totalMl: 1200,
      dailyGoalMl: 2500,
      logs: [
        WaterIntakeEntry(ml: 400, time: now.subtract(const Duration(hours: 4))),
        WaterIntakeEntry(ml: 300, time: now.subtract(const Duration(hours: 2))),
        WaterIntakeEntry(ml: 500, time: now.subtract(const Duration(minutes: 30))),
      ],
    );
    _sc.add(_todayLog);
  }

  @override
  Future<Either<Failure, Unit>> addWaterLog(String userId, int ml) async {
    if (_todayLog == null) {
      final now = DateTime.now();
      _todayLog = WaterLogEntity(
        id: 'demo_water_new',
        userId: userId,
        date: "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
        totalMl: ml,
        logs: [WaterIntakeEntry(ml: ml, time: now)],
        dailyGoalMl: 2500,
      );
    } else {
      final updatedLogs = List<WaterIntakeEntry>.from(_todayLog!.logs)
        ..add(WaterIntakeEntry(ml: ml, time: DateTime.now()));
      _todayLog = WaterLogEntity(
        id: _todayLog!.id,
        userId: _todayLog!.userId,
        date: _todayLog!.date,
        totalMl: _todayLog!.totalMl + ml,
        logs: updatedLogs,
        dailyGoalMl: _todayLog!.dailyGoalMl,
      );
    }
    _sc.add(_todayLog);
    return const Right(unit);
  }

  @override
  Stream<WaterLogEntity?> getTodayWaterLog(String userId) async* {
    yield _todayLog;
    yield* _sc.stream;
  }

  @override
  Future<Either<Failure, Unit>> updateDailyGoal(String userId, int goalMl) async {
    if (_todayLog != null) {
      _todayLog = WaterLogEntity(
        id: _todayLog!.id,
        userId: _todayLog!.userId,
        date: _todayLog!.date,
        totalMl: _todayLog!.totalMl,
        logs: _todayLog!.logs,
        dailyGoalMl: goalMl,
      );
      _sc.add(_todayLog);
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<WaterLogEntity>>> getWeeklyWaterLogs(String userId) async {
    // Return dummy 7 days
    final List<WaterLogEntity> logs = [];
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) {
        final date = now.subtract(Duration(days: i));
        logs.add(WaterLogEntity(
            id: 'dummy_$i', 
            userId: userId, 
            date: "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}", 
            totalMl: 1500 + (100 * i), 
            logs: [], 
            dailyGoalMl: 2500,
        ));
    }
    return Right(logs);
  }
}
