import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> scheduleWorkoutReminder(TimeOfDay time) async {
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Time to Workout! 💪',
      'Grab your gear and let\'s crush today\'s session.',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'workout_reminder',
          'Workout Reminders',
          channelDescription: 'Daily workout reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleWaterReminder(int intervalHours) async {
    await _flutterLocalNotificationsPlugin.periodicallyShow(
      1,
      'Hydration Time 💧',
      'Time to drink some water and stay hydrated!',
      RepeatInterval.hourly, // Simplified: Real implementation requires exact periodic intervals or multiple schedules
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'water_reminder',
          'Water Reminders',
          channelDescription: 'Hydration reminders',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
    );
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> showStreakNotification(int streakCount) async {
    await _flutterLocalNotificationsPlugin.show(
      2,
      'Don\'t break your streak! 🔥',
      'You are on a $streakCount day streak. Log a workout today to keep it going!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'streak_danger',
          'Streak Alerts',
          channelDescription: 'Alerts when streak is in danger',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> showPRNotification(String exerciseName, double value) async {
    await _flutterLocalNotificationsPlugin.show(
      3,
      'New Personal Record! 🏆',
      'You just hit a new PR for $exerciseName: $value!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'pr_alerts',
          'PR Alerts',
          channelDescription: 'Celebrations for personal records',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
