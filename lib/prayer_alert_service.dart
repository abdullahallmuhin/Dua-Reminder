import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class PrayerAlertService {
  PrayerAlertService._();
  static final instance = PrayerAlertService._();
  static const _ids = <String, int>{
    'fajr': 7201, 'dhuhr': 7202, 'asr': 7203, 'maghrib': 7204, 'isha': 7205,
  };
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> configure(Map<String, bool> enabled) async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('prayer_latitude') ?? 22.88;
    final lon = prefs.getDouble('prayer_longitude') ?? 89.04;
    final method = prefs.getString('prayer_method') ?? 'karachi';
    final params = switch (method) {
      'mwl' => CalculationMethod.muslim_world_league.getParameters(),
      'egypt' => CalculationMethod.egyptian.getParameters(),
      'umm' => CalculationMethod.umm_al_qura.getParameters(),
      'singapore' => CalculationMethod.singapore.getParameters(),
      _ => CalculationMethod.karachi.getParameters(),
    };
    final times = PrayerTimes.today(Coordinates(lat, lon), params);
    final scheduled = <String, DateTime>{
      'fajr': times.fajr, 'dhuhr': times.dhuhr, 'asr': times.asr,
      'maghrib': times.maghrib, 'isha': times.isha,
    };
    const names = <String, String>{
      'fajr': 'ফজর', 'dhuhr': 'যোহর', 'asr': 'আসর',
      'maghrib': 'মাগরিব', 'isha': 'ইশা',
    };
    for (final entry in _ids.entries) {
      final id = entry.value;
      await _plugin.cancel(id);
      if (enabled[entry.key] != true) continue;
      final now = tz.TZDateTime.now(tz.local);
      final time = scheduled[entry.key]!;
      var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, time.hour, time.minute);
      if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id,
        '${names[entry.key]} নামাজের সময়',
        'নামাজ আদায়ের কথা স্মরণ করুন।',
        next,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_time_alerts', 'নামাজের সময়ের নোটিফিকেশন',
            channelDescription: 'পাঁচ ওয়াক্ত নামাজের সময় মনে করিয়ে দেয়',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
    for (final entry in enabled.entries) {
      await prefs.setBool('prayer_alert_${entry.key}', entry.value);
    }
  }

  Future<Map<String, bool>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final key in _ids.keys) key: prefs.getBool('prayer_alert_$key') ?? false};
  }
}
