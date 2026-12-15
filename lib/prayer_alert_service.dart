import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

/// Rolling prayer reminders. Times are recalculated for each scheduled date.
/// The app refreshes the 12-day window whenever the user opens it.
class PrayerAlertService {
  PrayerAlertService._();
  static final instance = PrayerAlertService._();
  static const _keys = <String>['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  static const _names = <String, String>{
    'fajr': 'ফজর', 'dhuhr': 'যোহর', 'asr': 'আসর',
    'maghrib': 'মাগরিব', 'isha': 'ইশা',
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
    final coordinates = Coordinates(lat, lon);
    // Cancel the old rolling window before writing a fresh one.
    for (var day = 0; day < 12; day++) {
      for (var prayerIndex = 0; prayerIndex < _keys.length; prayerIndex++) {
        await _plugin.cancel(7201 + day * 5 + prayerIndex);
      }
    }
    final now = tz.TZDateTime.now(tz.local);
    for (var day = 0; day < 12; day++) {
      final date = DateTime(now.year, now.month, now.day + day);
      final times = PrayerTimes(coordinates, DateComponents.from(date), params);
      final prayerTimes = <String, DateTime>{
        'fajr': times.fajr, 'dhuhr': times.dhuhr, 'asr': times.asr,
        'maghrib': times.maghrib, 'isha': times.isha,
      };
      for (var index = 0; index < _keys.length; index++) {
        final key = _keys[index];
        if (enabled[key] != true) continue;
        final time = prayerTimes[key]!;
        final scheduled = tz.TZDateTime.from(time, tz.local);
        if (!scheduled.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          7201 + day * 5 + index,
          '${_names[key]} নামাজের সময়',
          'নামাজ আদায়ের কথা স্মরণ করুন।',
          scheduled,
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
        );
      }
    }
    for (final key in _keys) {
      await prefs.setBool('prayer_alert_$key', enabled[key] == true);
    }
  }

  Future<Map<String, bool>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final key in _keys) key: prefs.getBool('prayer_alert_$key') ?? false};
  }
}
