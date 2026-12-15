import 'package:flutter/material.dart';
import 'reminder_service.dart';
import 'prayer_alert_service.dart';

class PrayerAlertSettingsPage extends StatefulWidget {
  const PrayerAlertSettingsPage({super.key});
  @override
  State<PrayerAlertSettingsPage> createState() => _PrayerAlertSettingsPageState();
}

class _PrayerAlertSettingsPageState extends State<PrayerAlertSettingsPage> {
  static const _prayers = <(String, String)>[
    ('ফজর', 'fajr'), ('যোহর', 'dhuhr'), ('আসর', 'asr'),
    ('মাগরিব', 'maghrib'), ('ইশা', 'isha'),
  ];
  final Map<String, bool> _enabled = {};
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final values = await PrayerAlertService.instance.load();
    if (!mounted) return;
    setState(() {
      _enabled.addAll(values);
      _loading = false;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final granted = await ReminderService.instance.requestPermission();
      if (!granted && _enabled.values.any((value) => value)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('নোটিফিকেশন অনুমতি চালু করে আবার চেষ্টা করুন।')),
          );
        }
        return;
      }
      await PrayerAlertService.instance.configure(_enabled);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('নামাজের সময়ের রিমাইন্ডার সংরক্ষিত হয়েছে।')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('রিমাইন্ডার সেট করা যায়নি: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('নামাজের সময়ের রিমাইন্ডার')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'প্রতিটি ওয়াক্তের নোটিফিকেশন আলাদাভাবে চালু বা বন্ধ করো। সময়গুলো নির্বাচিত লোকেশন ও গণনা-পদ্ধতি থেকে হিসাব করা হয়। এটি সাধারণ নোটিফিকেশন—পূর্ণ আযান অডিও নয়।',
                      style: TextStyle(height: 1.5),
                    ),
                  ),
                ),
                for (final prayer in _prayers)
                  Card(
                    child: SwitchListTile(
                      title: Text('${prayer.$1} ওয়াক্ত', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text('নামাজের সময়ে নোটিফিকেশন'),
                      value: _enabled[prayer.$2] ?? false,
                      onChanged: (value) => setState(() => _enabled[prayer.$2] = value),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(_saving ? 'সংরক্ষণ হচ্ছে…' : 'সংরক্ষণ করুন'),
                ),
              ],
            ),
    );
  }
}
