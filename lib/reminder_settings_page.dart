import 'package:flutter/material.dart';
import 'reminder_service.dart';

class ReminderSettingsPage extends StatefulWidget {
  const ReminderSettingsPage({super.key});
  @override
  State<ReminderSettingsPage> createState() => _ReminderSettingsPageState();
}

class _ReminderSettingsPageState extends State<ReminderSettingsPage> {
  bool morning = false, evening = false, night = false, loading = true, saving = false;
  TimeOfDay morningTime = const TimeOfDay(hour: 6, minute: 0);
  TimeOfDay eveningTime = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay nightTime = const TimeOfDay(hour: 21, minute: 0);

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final s = await ReminderService.instance.loadSettings();
    if (!mounted) return;
    setState(() {
      morning = s['morning'] as bool; evening = s['evening'] as bool; night = s['night'] as bool;
      morningTime = TimeOfDay(hour: s['morningHour'] as int, minute: s['morningMinute'] as int);
      eveningTime = TimeOfDay(hour: s['eveningHour'] as int, minute: s['eveningMinute'] as int);
      nightTime = TimeOfDay(hour: s['nightHour'] as int, minute: s['nightMinute'] as int);
      loading = false;
    });
  }

  Future<void> _chooseTime(int which) async {
    final current = which == 0 ? morningTime : which == 1 ? eveningTime : nightTime;
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null || !mounted) return;
    setState(() { if (which == 0) morningTime = picked; else if (which == 1) eveningTime = picked; else nightTime = picked; });
  }

  Future<void> _save() async {
    setState(() => saving = true);
    final granted = await ReminderService.instance.requestPermission();
    if (!granted && (morning || evening || night)) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('নোটিফিকেশন অনুমতি চালু করুন, তারপর আবার সংরক্ষণ করুন।')));
      }
      return;
    }
    await ReminderService.instance.configure(
      morning: morning, evening: evening, night: night,
      morningHour: morningTime.hour, morningMinute: morningTime.minute,
      eveningHour: eveningTime.hour, eveningMinute: eveningTime.minute,
      nightHour: nightTime.hour, nightMinute: nightTime.minute,
    );
    if (!mounted) return;
    setState(() => saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('রিমাইন্ডার সেটিংস সংরক্ষণ করা হয়েছে।')));
  }

  Widget _tile(String title, String subtitle, bool value, ValueChanged<bool> change, int which, TimeOfDay time) => Card(
    child: Column(children: [
      SwitchListTile(title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(subtitle), value: value, onChanged: (v) => setState(() => change(v))),
      ListTile(leading: const Icon(Icons.access_time), title: const Text('নোটিফিকেশনের সময়'), subtitle: Text(time.format(context)), trailing: const Icon(Icons.edit_outlined), onTap: () => _chooseTime(which)),
    ]),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('দোয়া রিমাইন্ডার')),
    body: loading ? const Center(child: CircularProgressIndicator()) : ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('প্রতিদিনের নোটিফিকেশন', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('আপনার পছন্দমতো সময় বেছে নিন। নোটিফিকেশন অনুমতি চাইলে Allow চাপুন।'),
        const SizedBox(height: 12),
        _tile('সকালের যিকির', 'প্রতিদিন সকালের দোয়া মনে করিয়ে দেবে', morning, (v) => morning = v, 0, morningTime),
        _tile('সন্ধ্যার যিকির', 'প্রতিদিন সন্ধ্যার দোয়া মনে করিয়ে দেবে', evening, (v) => evening = v, 1, eveningTime),
        _tile('ঘুমানোর আগের দোয়া', 'প্রতিদিন রাতে দোয়া পড়ার কথা মনে করিয়ে দেবে', night, (v) => night = v, 2, nightTime),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: saving ? null : _save, icon: const Icon(Icons.notifications_active), label: Text(saving ? 'সংরক্ষণ হচ্ছে…' : 'রিমাইন্ডার সংরক্ষণ করুন')),
        const SizedBox(height: 8),
        const Text('দ্রষ্টব্য: Android-এর ব্যাটারি সেভার বা নির্মাতার ব্যাকগ্রাউন্ড সীমাবদ্ধতায় কোনো কোনো ফোনে নোটিফিকেশন দেরিতে আসতে পারে।', style: TextStyle(fontSize: 12)),
      ],
    ),
  );
}
