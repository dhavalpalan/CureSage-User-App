import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidInit =
      AndroidInitializationSettings('@mipmap/ic_launcher');

      final InitializationSettings initSettings =
      InitializationSettings(android: androidInit);

      await _notificationsPlugin.initialize(initSettings);

      print("✅ Notification Service Initialized Successfully.");
    } catch (e) {
      print("❌ Error Initializing Notification Service: $e");
    }
  }

  static Future<void> scheduleNotification(
      int id, String title, String body, DateTime dateTime) async {
    final tz.TZDateTime scheduledDate = tz.TZDateTime.from(dateTime, tz.local);

    if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'appointment_notifications',
            'Appointment Reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
      );
      print("✅ Notification scheduled successfully!");
    } else {
      print("❌ Error scheduling notification: Scheduled date is in the past");
    }
  }


  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}