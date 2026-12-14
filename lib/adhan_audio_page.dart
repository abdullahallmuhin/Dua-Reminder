import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'audio_library_service.dart';

class AdhanAudioPage extends StatefulWidget {
  const AdhanAudioPage({super.key});
  @override
  State<AdhanAudioPage> createState() => _AdhanAudioPageState();
}

class _AdhanAudioPageState extends State<AdhanAudioPage> {
  static const prayers = <(String, String)>[
    ('ফজর', 'fajr'), ('যোহর', 'dhuhr'), ('আসর', 'asr'),
    ('মাগরিব', 'maghrib'), ('এশা', 'isha'),
  ];
  static const recordings = <(String, String)>[
    ('ফজরের আযান — Rashid Mishary', 'fajr_mishary'),
    ('Mishary Rashid Alafasy', 'mishary_alafasy'),
    ('আযান ১', 'azan1'), ('আযান ৩', 'azan3'),
    ('আযান ৬', 'azan6'), ('আযান ৮', 'azan8'), ('আযান ২০', 'azan20'),
  ];
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _playerStateSubscription;
  final Map<String, String> _selected = {};
  final Map<String, bool> _available = {};
  bool _loading = true;
  String? _playing;

  @override
  void initState() {
    super.initState();
    _playerStateSubscription = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && mounted) {
        setState(() => _playing = null);
      }
    });
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    for (final prayer in prayers) {
      _selected[prayer.$2] = prefs.getString('adhan_selected_${prayer.$2}') ?? 'fajr_mishary';
    }
    for (final recording in recordings) {
      final audio = await AudioLibraryService.getAudio('adhan_${recording.$2}');
      _available[recording.$2] = audio != null;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _select(String prayer, String recording) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('adhan_selected_$prayer', recording);
    if (!mounted) return;
    setState(() => _selected[prayer] = recording);
  }

  Future<void> _preview(String id) async {
    try {
      if (_playing == id) {
        await _player.stop();
        if (mounted) setState(() => _playing = null);
        return;
      }
      final audio = await AudioLibraryService.getAudio('adhan_$id');
      if (audio == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('এই রেকর্ডিংটি এখনো Admin Audio Panel-এ আপলোড করা হয়নি।')));
        return;
      }
      await _player.stop();
      final url = AudioLibraryService.publicUrl(audio['storage_path'] as String);
      await _player.setUrl(url);
      await _player.play();
      if (mounted) setState(() => _playing = id);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('অডিও চালানো যায়নি: $e')));
    }
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('আযানের অডিও নির্বাচন')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Card(child: Padding(padding: EdgeInsets.all(14), child: Text(
          'প্রতিটি ওয়াক্তের জন্য আলাদা আযান বেছে নিতে পারবে। আগে অডিও শুনে নাও। রেকর্ডিংগুলো Admin Audio Panel-এ আপলোড হলে এখানে শোনা যাবে।',
          style: TextStyle(height: 1.5)))),
        const SizedBox(height: 12),
        for (final prayer in prayers)
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${prayer.$1} ওয়াক্ত', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: recordings.any((r) => r.$2 == _selected[prayer.$2]) ? _selected[prayer.$2] : recordings.first.$2,
                decoration: const InputDecoration(labelText: 'পছন্দের আযান'),
                items: recordings.map((r) => DropdownMenuItem(value: r.$2, child: Text(r.$1, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (value) { if (value != null) _select(prayer.$2, value); },
              ),
            ]))),
        const SizedBox(height: 10),
        const Text('অডিও শুনে দেখুন', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        for (final recording in recordings)
          Card(child: ListTile(
            leading: Icon(_available[recording.$2] == true ? Icons.music_note : Icons.cloud_upload_outlined),
            title: Text(recording.$1),
            subtitle: Text(_available[recording.$2] == true ? 'অডিও প্রস্তুত' : 'Admin Audio Panel-এ আপলোড বাকি'),
            trailing: IconButton(
              tooltip: 'শুনুন',
              icon: Icon(_playing == recording.$2 ? Icons.stop_circle_outlined : Icons.play_circle_outline),
              onPressed: () => _preview(recording.$2),
            ),
          )),
        const SizedBox(height: 12),
        const Text('দ্রষ্টব্য: এই স্ক্রিনে পছন্দ সংরক্ষণ ও অডিও প্রিভিউ করা যায়। সম্পূর্ণ আযান স্বয়ংক্রিয়ভাবে ব্যাকগ্রাউন্ডে বাজানোর জন্য Android-এর আলাদা অ্যালার্ম/ফোরগ্রাউন্ড-সার্ভিস অংশ এখনো যুক্ত ও পরীক্ষা করা বাকি।',
          style: TextStyle(fontSize: 12, height: 1.5)),
      ]),
    );
  }
}
