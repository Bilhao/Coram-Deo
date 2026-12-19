import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:coramdeo/utils/routes.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

void _onSelectNotification(NotificationResponse? response) {
  try {
    if (response != null && response.payload != null) {
      final context = Routes.navigatorKey.currentContext;
      if (context != null) {
        Navigator.of(context).pushNamed(response.payload!);
      }
    }
  } catch (e) {
    debugPrint('Error handling notification: $e');
  }
}

@pragma('vm:entry-point')
void _onBackgroundNotification(NotificationResponse response) {
  // Background isolates não possuem Navigator/BuildContext.
}

class CustomNotification {
  final int id;
  final String? title;
  final String? body;
  final String? payload;

  CustomNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
  });
}

class Notifier {
  static final _notification = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    await _notification.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_notification'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: _onSelectNotification,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotification,
    );
    tz_data.initializeTimeZones();
  }

  /// Calcula a próxima data/hora futura válida para um horário e dia da semana opcional (1=Seg .. 7=Dom).
  @visibleForTesting
  static DateTime nextScheduledDateTime(
    TimeOfDay time, {
    int? weekday,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    var candidate = DateTime(
      reference.year,
      reference.month,
      reference.day,
      time.hour,
      time.minute,
    );

    if (weekday != null && weekday >= 1 && weekday <= 7) {
      while (candidate.weekday != weekday || !candidate.isAfter(reference)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      return candidate;
    }

    if (!candidate.isAfter(reference)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  static Future<void> scheduledNotification(
    CustomNotification notification,
    TimeOfDay time, {
    int? weekday,
  }) async {
    try {
      final scheduledDate = nextScheduledDateTime(time, weekday: weekday);

      const androidDetails = AndroidNotificationDetails(
        'lembretes',
        'Lembretes',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
      );
      const iosDetails = DarwinNotificationDetails();
      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notification.zonedSchedule(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: notification.payload,
        matchDateTimeComponents: weekday != null
            ? DateTimeComponents.dayOfWeekAndTime
            : DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
      rethrow;
    }
  }

  static Future<void> stopNotification(int id) async {
    try {
      await _notification.cancel(id: id);
    } catch (e) {
      debugPrint('Error stopping notification: $e');
      rethrow;
    }
  }

  static Future<bool?> verifyNotificationPermission() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _notification
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }

      final androidPlugin = _notification
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final permission = await androidPlugin?.requestNotificationsPermission();
      final exactAlarms = await androidPlugin?.requestExactAlarmsPermission();
      return permission == true && exactAlarms == true;
    } catch (e) {
      debugPrint('Error verifying notification permission: $e');
      return false;
    }
  }

  static Future<bool> checkNotificationPermission() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _notification
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final status = await iosPlugin?.checkPermissions();
        return status?.isEnabled ?? false;
      }

      final androidPlugin = _notification
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final result = await androidPlugin?.areNotificationsEnabled();
      return result ?? false;
    } catch (e) {
      debugPrint('Error checking notification permission: $e');
      return false;
    }
  }
}
