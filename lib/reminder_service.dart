import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Local reminders for Bangladesh time. Uses inexact alarms so exact-alarm
/// special access is not required. Android 13+ notification permission is requested.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static const String _zone = 'Asia/Dhaka';
  static const int _morningId = 7101;
  static const int _eveningId = 7102;
  static const int _nightId = 7103;

  Future<void> initialize() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(_zone));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(const InitializationSettings(android: android, iOS: darwin));
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final androidGranted = await android?.requestNotificationsPermission();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final iosGranted = await ios?.requestPermissions(alert: true, badge: true, sound: true);
    return androidGranted ?? iosGranted ?? true;
  }

  Future<void> configure({
    required bool morning,
    required bool evening,
    required bool night,
    required int morningHour,
    required int morningMinute,
    required int eveningHour,
    required int eveningMinute,
    required int nightHour,
    required int nightMinute,
  }) async {
    // Cancel only this service's reminders; prayer-time alerts use separate IDs.\n    await _plugin.cancel(_morningId);\n    await _plugin.cancel(_eveningId);\n    await _plugin.cancel(_nightId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminder_morning', morning);
    await prefs.setBool('reminder_evening', evening);
    await prefs.setBool('reminder_night', night);
    await prefs.setInt('reminder_morning_hour', morningHour);
    await prefs.setInt('reminder_morning_minute', morningMinute);
    await prefs.setInt('reminder_evening_hour', eveningHour);
    await prefs.setInt('reminder_evening_minute', eveningMinute);
    await prefs.setInt('reminder_night_hour', nightHour);
    await prefs.setInt('reminder_night_minute', nightMinute);
    if (morning) await _schedule(_morningId, 'সকালবেলার যিকির', 'সকালের সহিহ যিকির ও দোয়াগুলো পড়ুন।', morningHour, morningMinute);
    if (evening) await _schedule(_eveningId, 'সন্ধ্যার যিকির', 'সন্ধ্যার সহিহ যিকির ও দোয়াগুলো পড়ুন।', eveningHour, eveningMinute);
    if (night) await _schedule(_nightId, 'ঘুমানোর আগের দোয়া', 'ঘুমানোর সুন্নাহসম্মত দোয়া ও যিকির পড়ে নিন।', nightHour, nightMinute);
  }

  Future<void> _schedule(int id, String title, String body, int hour, int minute) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) scheduled = scheduled.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'dua_reminders',
          'দোয়া রিমাইন্ডার',
          channelDescription: 'দৈনন্দিন দোয়া ও যিকিরের সময় মনে করিয়ে দেয়',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }


  /// Rebuild saved daily reminders after app startup without touching prayer alerts.
  Future<void> refreshFromSavedSettings() async {
    final settings = await loadSettings();
    await configure(
      morning: settings['morning'] as bool,
      evening: settings['evening'] as bool,
      night: settings['night'] as bool,
      morningHour: settings['morningHour'] as int,
      morningMinute: settings['morningMinute'] as int,
      eveningHour: settings['eveningHour'] as int,
      eveningMinute: settings['eveningMinute'] as int,
      nightHour: settings['nightHour'] as int,
      nightMinute: settings['nightMinute'] as int,
    );
  }

  Future<Map<String, dynamic>> loadSettings() async {
    final p = await SharedPreferences.getInstance();
    return {
      'morning': p.getBool('reminder_morning') ?? false,
      'evening': p.getBool('reminder_evening') ?? false,
      'night': p.getBool('reminder_night') ?? false,
      'morningHour': p.getInt('reminder_morning_hour') ?? 6,
      'morningMinute': p.getInt('reminder_morning_minute') ?? 0,
      'eveningHour': p.getInt('reminder_evening_hour') ?? 18,
      'eveningMinute': p.getInt('reminder_evening_minute') ?? 0,
      'nightHour': p.getInt('reminder_night_hour') ?? 21,
      'nightMinute': p.getInt('reminder_night_minute') ?? 0,
    };
  }
}
