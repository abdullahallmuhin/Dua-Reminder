import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  bool _hanafi = true;
  bool _loading = true;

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
      _hanafi = prefs.getBool('prayer_hanafi') ?? true;
      _loading = false;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prayer_city', _city);
    await prefs.setString('prayer_method', _method);
    await prefs.setBool('prayer_hanafi', _hanafi);
  }

  CalculationParameters _parameters() {
    final params = switch (_method) {
      'mwl' => CalculationMethod.muslim_world_league.getParameters(),
      'egypt' => CalculationMethod.egyptian.getParameters(),
      'umm' => CalculationMethod.umm_al_qura.getParameters(),
      'singapore' => CalculationMethod.singapore.getParameters(),
      _ => CalculationMethod.karachi.getParameters(),
    };
    params.madhab = _hanafi ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final city = _cities.firstWhere((c) => c.name == _city, orElse: () => _cities.first);
    final now = DateTime.now();
    final times = PrayerTimes.today(
      Coordinates(city.latitude, city.longitude),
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
                Text(DateFormat('EEEE, d MMMM y', 'bn').format(now), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                const SizedBox(height: 5),
                Text('নির্বাচিত শহর: $_city', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 8),
                const Text('সময়গুলো নির্বাচিত শহরের কেন্দ্রের স্থানাঙ্ক ও গণনা-পদ্ধতি অনুযায়ী আনুমানিক। স্থানীয় মসজিদের সময়ের সঙ্গে সামান্য পার্থক্য হতে পারে।', style: TextStyle(fontSize: 12, height: 1.5)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('অবস্থান ও গণনা-পদ্ধতি', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _city,
                decoration: const InputDecoration(labelText: 'শহর নির্বাচন'),
                items: _cities.map((c) => DropdownMenuItem(value: c.name, child: Text(c.name))).toList(),
                onChanged: (v) { if (v != null) setState(() => _city = v); _save(); },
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
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('হানাফি আসর'),
                subtitle: const Text('বন্ধ করলে শাফেয়ি আসরের সময় দেখাবে'),
                value: _hanafi,
                onChanged: (v) { setState(() => _hanafi = v); _save(); },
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
