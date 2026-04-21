import 'package:flutter/foundation.dart';

class PerformanceMonitor {
  static final Map<String, int> _startTimes = {};

  static void start(String operation) {
    if (kReleaseMode) return;
    _startTimes[operation] = DateTime.now().millisecondsSinceEpoch;
  }

  static void end(String operation) {
    if (kReleaseMode) return;
    final startTime = _startTimes[operation];
    if (startTime != null) {
      final endTime = DateTime.now().millisecondsSinceEpoch;
      final duration = endTime - startTime;
      debugPrint('⚡ PERFORMANCE [$operation] took ${duration}ms');
    }
  }
}
