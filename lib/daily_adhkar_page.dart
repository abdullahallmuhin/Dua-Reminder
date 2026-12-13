import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _green = Color(0xFF087F5B);

class _Dhikr {
  const _Dhikr({
    required this.id,
    required this.title,
    required this.arabic,
    required this.pronunciation,
    required this.meaning,
    required this.target,
    required this.reference,
  });

  final String id;
  final String title;
  final String arabic;
  final String pronunciation;
  final String meaning;
  final int target;
  final String reference;
}

const List<_Dhikr> _dailyDhikr = [
  _Dhikr(
    id: 'subhanallah_bihamdihi',
    title: 'তাসবিহ ও প্রশংসা',
    arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    pronunciation: 'সুবহানাল্লাহি ওয়া বিহামদিহি',
    meaning: 'আল্লাহর পবিত্রতা ও প্রশংসা ঘোষণা করছি।',
    target: 100,
    reference: 'সহিহ বুখারি, ৬৪০৫',
  ),
  _Dhikr(
    id: 'istighfar',
    title: 'ইস্তিগফার',
    arabic: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
    pronunciation: 'আস্তাগফিরুল্লাহা ওয়া আতুবু ইলাইহি',
    meaning: 'আমি আল্লাহর কাছে ক্ষমা চাই এবং তাঁর কাছে তওবা করি।',
    target: 100,
    reference: 'সহিহ বুখারি, ৬৩০৭',
  ),
  _Dhikr(
    id: 'tahlil',
    title: 'তাওহিদের যিকির',
    arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
    pronunciation: 'লা ইলাহা ইল্লাল্লাহু ওয়াহদাহু লা শারীকা লাহু, লাহুল মুলকু ওয়া লাহুল হামদু, ওয়া হুয়া আলা কুল্লি শাই’ইন কাদীর।',
    meaning: 'আল্লাহ ছাড়া কোনো সত্য উপাস্য নেই। তিনি এক, তাঁর কোনো শরিক নেই। রাজত্ব ও প্রশংসা তাঁরই এবং তিনি সবকিছুর ওপর ক্ষমতাবান।',
    target: 100,
    reference: 'সহিহ বুখারি, ৩২৯৩; সহিহ মুসলিম, ২৬৯১',
  ),
];

const List<_Dhikr> _afterPrayer = [
  _Dhikr(
    id: 'subhanallah_33',
    title: 'সুবহানাল্লাহ',
    arabic: 'سُبْحَانَ اللَّهِ',
    pronunciation: 'সুবহানাল্লাহ',
    meaning: 'আল্লাহ পবিত্র ও মহান।',
    target: 33,
    reference: 'সহিহ মুসলিম, ৫৯৬',
  ),
  _Dhikr(
    id: 'alhamdulillah_33',
    title: 'আলহামদুলিল্লাহ',
    arabic: 'الْحَمْدُ لِلَّهِ',
    pronunciation: 'আলহামদুলিল্লাহ',
    meaning: 'সকল প্রশংসা আল্লাহর জন্য।',
    target: 33,
    reference: 'সহিহ মুসলিম, ৫৯৬',
  ),
  _Dhikr(
    id: 'allahuakbar_34',
    title: 'আল্লাহু আকবার',
    arabic: 'اللَّهُ أَكْبَرُ',
    pronunciation: 'আল্লাহু আকবার',
    meaning: 'আল্লাহ সর্বশ্রেষ্ঠ।',
    target: 34,
    reference: 'সহিহ মুসলিম, ৫৯৬',
  ),
];

class DailyAdhkarPage extends StatefulWidget {
  const DailyAdhkarPage({super.key});

  @override
  State<DailyAdhkarPage> createState() => _DailyAdhkarPageState();
}

class _DailyAdhkarPageState extends State<DailyAdhkarPage> {
  final Map<String, int> _counts = {};
  bool _loading = true;
  String _dateKey = '';

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _storageKey(String id) => 'adhkar_${_dateKey}_$id';

  Future<void> _loadCounts() async {
    final prefs = await SharedPreferences.getInstance();
    _dateKey = _todayKey();
    for (final item in [..._dailyDhikr, ..._afterPrayer]) {
      _counts[item.id] = prefs.getInt(_storageKey(item.id)) ?? 0;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _increment(_Dhikr item) async {
    final next = (_counts[item.id] ?? 0) + 1;
    setState(() => _counts[item.id] = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_storageKey(item.id), next);
  }

  Future<void> _reset(_Dhikr item) async {
    setState(() => _counts[item.id] = 0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_storageKey(item.id), 0);
  }

  Widget _section(String title, String subtitle, List<_Dhikr> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 10),
        for (final item in items) _dhikrCard(item),
      ],
    );
  }

  Widget _dhikrCard(_Dhikr item) {
    final count = _counts[item.id] ?? 0;
    final progress = (count / item.target).clamp(0.0, 1.0);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 10),
            Text(item.arabic, textDirection: TextDirection.rtl, textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 25, height: 1.9, color: _green)),
            const SizedBox(height: 8),
            Text('উচ্চারণ: ${item.pronunciation}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 5),
            Text('অর্থ: ${item.meaning}'),
            const SizedBox(height: 8),
            Text(item.reference, style: const TextStyle(color: _green, fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text('$count / ${item.target}', style: const TextStyle(fontWeight: FontWeight.w800))),
                IconButton(onPressed: count == 0 ? null : () => _reset(item),
                  tooltip: 'এই যিকিরের গণনা রিসেট', icon: const Icon(Icons.refresh)),
                FilledButton.icon(
                  onPressed: () => _increment(item),
                  icon: const Icon(Icons.add),
                  label: const Text('গণনা'),
                ),
              ],
            ),
            LinearProgressIndicator(value: progress, color: _green),
            if (count >= item.target)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('লক্ষ্য পূর্ণ হয়েছে, আলহামদুলিল্লাহ!', style: TextStyle(color: _green, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      appBar: AppBar(title: const Text('দৈনিক যিকির', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'যিকিরের সংখ্যা ও অগ্রগতি এই দিনে ফোনে সংরক্ষিত থাকবে। নতুন দিন শুরু হলে নতুন দিনের গণনা শুরু হবে।',
              style: TextStyle(height: 1.5),
            ),
          ),
          const SizedBox(height: 22),
          _section('দৈনিক যিকির', 'হাদিসে বর্ণিত যিকির ও নির্ধারিত আমল', _dailyDhikr),
          const SizedBox(height: 12),
          _section('নামাজের পরের তাসবিহ', 'প্রতি ফরজ নামাজের পরের তাসবিহের গণনা', _afterPrayer),
          const SizedBox(height: 8),
          const Text(
            'দ্রষ্টব্য: অ্যাপের গণনা শুধু ব্যক্তিগত ট্র্যাকিংয়ের জন্য। নামাজের পরের গণনা প্রতিটি নামাজ শেষে আলাদাভাবে রিসেট করে ব্যবহার করো।',
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}
