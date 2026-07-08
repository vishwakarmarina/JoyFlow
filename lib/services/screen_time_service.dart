import 'package:flutter/services.dart';

class ScreenTimeService {
  static const _channel = MethodChannel('com.example.joyflow/screentime');

  Future<bool> hasUsageAccess() async {
    final result = await _channel.invokeMethod<bool>('hasUsageAccess');
    return result ?? false;
  }

  Future<void> openUsageAccessSettings() async {
    await _channel.invokeMethod('openUsageAccessSettings');
  }

  Future<int> getScreenTimeTodayMinutes() async {
    final result = await _channel.invokeMethod<int>('getScreenTimeTodayMinutes');
    return result ?? 0;
  }
}

enum UsageLevel { good, moderate, high }

class ScreenTimeCategorizer {
  static UsageLevel categorize(int minutes) {
    if (minutes < 120) return UsageLevel.good;
    if (minutes < 240) return UsageLevel.moderate;
    return UsageLevel.high;
  }

  static String label(UsageLevel level) {
    switch (level) {
      case UsageLevel.good:
        return 'Good usage';
      case UsageLevel.moderate:
        return 'Moderate usage';
      case UsageLevel.high:
        return 'High usage';
    }
  }
}