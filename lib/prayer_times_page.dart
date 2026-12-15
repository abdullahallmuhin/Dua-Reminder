import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'prayer_alert_service.dart';

class _PrayerCity {
  const _PrayerCity(this.name, this.latitude, this.longitude);
  final String name;
  final double latitude;
  final double longitude;
}

const _cities = <_PrayerCity>[
  _PrayerCity('কলারোয়া', 22.88, 89.04),
  _PrayerCity('সাতক্ষীরা', 22.72, 89.07),
  _PrayerCity('খুলনা', 22.82, 89.55),
  _PrayerCity('ঢাকা', 23.81, 90.41),
  _PrayerCity('যশোর', 23.17, 89.21),
];

class PrayerTimesPage extends StatefulWidget {
  const PrayerTimesPage({super.key});

  @override
  State<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends State<PrayerTimesPage> {
  String _city = 'কলারোয়া';
  String _method = 'karachi';
  double? _latitude;
  double? _longitude;
  bool _loading = true;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _city = prefs.getString('prayer_city') ?? _city;
      _method = prefs.getString('prayer_method') ?? _method;
      _latitude = prefs.getDouble('prayer_latitude');
      _longitude = prefs.getDouble('prayer_longitude');
      _loading = false;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prayer_city', _city);
    await prefs.setString('prayer_method', _method);
    if (_latitude != null && _longitude != null) {
      await prefs.setDouble('prayer_latitude', _latitude!);
      await prefs.setDouble('prayer_longitude', _longitude!);
    } else {
      await prefs.remove('prayer_latitude');
      await prefs.remove('prayer_longitude');
    }
    final alerts = await PrayerAlertService.instance.load();
    if (alerts.values.any((enabled) => enabled)) {
      await PrayerAlertService.instance.configure(alerts);
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        throw StateError('ফোনের Location/GPS চালু করে আবার চেষ্টা করুন।');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('নামাজের সময় হিসাব করতে Location permission দিন।');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _city = 'বর্তমান GPS অবস্থান';
      });
      await _save();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('বর্তমান অবস্থানের স্থানাঙ্ক সংরক্ষণ হয়েছে।')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('অবস্থান নেওয়া যায়নি: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  CalculationParameters _parameters() {
    final params = switch (_method) {
      'mwl' => CalculationMethod.muslim_world_league.getParameters(),
      'egypt' => CalculationMethod.egyptian.getParameters(),
      'umm' => CalculationMethod.umm_al_qura.getParameters(),
      'singapore' => CalculationMethod.singapore.getParameters(),
      _ => CalculationMethod.karachi.getParameters(),
    };
    return params;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final city = _cities.firstWhere((c) => c.name == _city, orElse: () => _cities.first);
    final latitude = _latitude ?? city.latitude;
    final longitude = _longitude ?? city.longitude;
    final now = DateTime.now();
    final times = PrayerTimes.today(
      Coordinates(latitude, longitude),
      _parameters(),
    );
    final entries = <(String, DateTime)>[
      ('ফজর', times.fajr),
      ('সূর্যোদয়', times.sunrise),
      ('যোহর', times.dhuhr),
      ('আসর', times.asr),
      ('মাগরিব', times.maghrib),
      ('ইশা', times.isha),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('নামাজের সময়', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(DateFormat('EEEE, d MMMM y').format(now), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                const SizedBox(height: 5),
                Text('অবস্থান: $_city', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 8),
                const Text('এগুলো নির্বাচিত স্থানাঙ্ক ও গণনা-পদ্ধতি থেকে হিসাব করা আনুমানিক সময়; Jamiyat-এর প্রকাশিত অফিসিয়াল সময়সূচি নয়। স্থানীয় মসজিদের সময়ের সঙ্গে পার্থক্য হতে পারে।', style: TextStyle(fontSize: 12, height: 1.5)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('অবস্থান ও সময় গণনা', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _locating ? null : _useCurrentLocation,
                icon: _locating
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location),
                label: Text(_locating ? 'অবস্থান নেওয়া হচ্ছে…' : 'বর্তমান GPS অবস্থান ব্যবহার করুন'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _cities.any((c) => c.name == _city) ? _city : null,
                decoration: const InputDecoration(labelText: 'শহর/এলাকা নির্বাচন'),
                items: _cities.map((c) => DropdownMenuItem(value: c.name, child: Text(c.name))).toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() { _city = v; _latitude = null; _longitude = null; });
                  _save();
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _method,
                decoration: const InputDecoration(labelText: 'নামাজের সময় গণনা-পদ্ধতি'),
                items: const [
                  DropdownMenuItem(value: 'karachi', child: Text('Karachi / University of Islamic Sciences')),
                  DropdownMenuItem(value: 'mwl', child: Text('Muslim World League')),
                  DropdownMenuItem(value: 'egypt', child: Text('Egyptian General Authority')),
                  DropdownMenuItem(value: 'umm', child: Text('Umm al-Qura')),
                  DropdownMenuItem(value: 'singapore', child: Text('Singapore')),
                ],
                onChanged: (v) { if (v != null) setState(() => _method = v); _save(); },
              ),
            ]),
          )),
          const SizedBox(height: 12),
          for (final entry in entries)
            Card(child: ListTile(
              leading: CircleAvatar(child: Icon(entry.$1 == 'সূর্যোদয়' ? Icons.wb_sunny_outlined : Icons.mosque_outlined)),
              title: Text(entry.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: Text(DateFormat('hh:mm a').format(entry.$2), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            )),
        ],
      ),
    );
  }
}
