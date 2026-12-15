import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  double _latitude = 22.88;
  double _longitude = 89.04;
  String _locationLabel = 'কলারোয়া (ডিফল্ট)';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final lat = prefs.getDouble('prayer_latitude');
    final lon = prefs.getDouble('prayer_longitude');
    setState(() {
      if (lat != null && lon != null) {
        _latitude = lat;
        _longitude = lon;
        _locationLabel = prefs.getString('prayer_city') ?? 'সংরক্ষিত GPS অবস্থান';
      } else {
        final city = prefs.getString('prayer_city');
        if (city == 'সাতক্ষীরা') { _latitude = 22.72; _longitude = 89.07; _locationLabel = city!; }
        if (city == 'খুলনা') { _latitude = 22.82; _longitude = 89.55; _locationLabel = city!; }
        if (city == 'ঢাকা') { _latitude = 23.81; _longitude = 90.41; _locationLabel = city!; }
        if (city == 'যশোর') { _latitude = 23.17; _longitude = 89.21; _locationLabel = city!; }
      }
      _loading = false;
    });
  }

  double get _bearing {
    const kaabaLat = 21.4225;
    const kaabaLon = 39.8262;
    final lat1 = _latitude * math.pi / 180;
    final lat2 = kaabaLat * math.pi / 180;
    final deltaLon = (kaabaLon - _longitude) * math.pi / 180;
    final y = math.sin(deltaLon);
    final x = math.cos(lat1) * math.tan(lat2) - math.sin(lat1) * math.cos(deltaLon);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('কিবলার দিক')),
      body: StreamBuilder<CompassEvent?>(
        stream: FlutterCompass.events,
        builder: (context, snapshot) {
          final heading = snapshot.data?.heading;
          final available = heading != null;
          final rotation = available ? (_bearing - (heading ?? 0.0)) * math.pi / 180 : 0.0;
          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Card(child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  const Icon(Icons.location_on_outlined, size: 28),
                  const SizedBox(height: 6),
                  Text('অবস্থান: $_locationLabel', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  Text('কিবলার আজিমুথ: ${_bearing.toStringAsFixed(1)}°', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800)),
                ]),
              )),
              const SizedBox(height: 28),
              Center(child: SizedBox(
                width: 270, height: 270,
                child: Stack(alignment: Alignment.center, children: [
                  Container(
                    width: 270, height: 270,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Theme.of(context).colorScheme.outlineVariant, width: 3)),
                    child: const Align(alignment: Alignment.topCenter, child: Padding(padding: EdgeInsets.only(top: 12), child: Text('উত্তর', style: TextStyle(fontWeight: FontWeight.w800)))),
                  ),
                  if (available)
                    Transform.rotate(
                      angle: rotation,
                      child: Icon(Icons.navigation_rounded, size: 190, color: Theme.of(context).colorScheme.primary),
                    )
                  else
                    Icon(Icons.explore_outlined, size: 150, color: Theme.of(context).colorScheme.primary),
                  Positioned(bottom: 42, child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20)),
                    child: Text(available ? 'কম্পাস চালু' : 'কম্পাস সেন্সর পাওয়া যায়নি', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  )),
                ]),
              )),
              const SizedBox(height: 24),
              Text(
                available
                    ? 'ফোনটি সমতলভাবে ধরে ধীরে ঘোরান। তীরটি কিবলার দিক নির্দেশ করবে। ধাতব বস্তু ও চুম্বক থেকে দূরে থেকে কম্পাস ক্যালিব্রেট করুন।'
                    : 'এই ডিভাইসে কম্পাস সেন্সর/রিডিং পাওয়া যাচ্ছে না। উপরের ডিগ্রি মানটি ব্যবহার করে কিবলার দিক নির্ধারণ করুন।',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.6, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _loadLocation,
                icon: const Icon(Icons.refresh),
                label: const Text('অবস্থান রিফ্রেশ করুন'),
              ),
            ],
          );
        },
      ),
    );
  }
}
