import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> initialize() async {
    if (!supported || _initialized) return;

    tzdata.initializeTimeZones();

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (!supported) return false;

    await initialize();

    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  Future<bool> remindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('pickup_reminders_enabled') ?? false;
  }

  Future<bool> setReminders(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();

    if (enabled && !await requestPermission()) {
      return false;
    }

    await prefs.setBool('pickup_reminders_enabled', enabled);

    if (!enabled) await cancelAll();

    return true;
  }

  int notificationId(String reservationId) {
    var hash = 0;
    for (final value in reservationId.codeUnits) {
      hash = (hash * 31 + value) & 0x7fffffff;
    }
    return hash;
  }

  Future<void> scheduleReminder({
    required String reservationId,
    required DateTime pickupStart,
  }) async {
    if (!supported) return;

    await initialize();

    if (!await remindersEnabled()) return;
    final now = DateTime.now();
    var date = pickupStart.subtract(const Duration(minutes: 30));

    if (!date.isAfter(now)) {
      date = pickupStart;
    }

    if (!date.isAfter(now)) return;

    await _plugin.zonedSchedule(
      id: notificationId(reservationId),
      title: 'ResQFood',
      body: 'Recuerda revisar el horario de retiro de tu reserva.',
      scheduledDate: tz.TZDateTime.from(date, tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'pickup_reminders',
          'Recordatorios de retiro',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelReminder(String reservationId) async {
    if (!supported) return;
    await initialize();
    await _plugin.cancel(id: notificationId(reservationId));
  }

  Future<void> cancelAll() async {
    if (!supported) return;
    await initialize();
    await _plugin.cancelAll();
  }
}
