import 'package:flutter/material.dart';

class _HijriDate {
  const _HijriDate(this.year, this.month, this.day);
  final int year, month, day;
}

const _months = [
  'মুহাররম', 'সফর', 'রবিউল আউয়াল', 'রবিউস সানি',
  'জমাদিউল আউয়াল', 'জমাদিউস সানি', 'রজব', 'শাবান',
  'রমজান', 'শাওয়াল', 'জিলকদ', 'জিলহজ',
];

const _weekdays = ['রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি'];

int _gregorianJdn(int year, int month, int day) {
  final a = ((14 - month) / 12).floor();
  final y = year + 4800 - a;
  final m = month + 12 * a - 3;
  return day + ((153 * m + 2) / 5).floor() + 365 * y +
      (y / 4).floor() - (y / 100).floor() + (y / 400).floor() - 32045;
}

_HijriDate _toHijri(DateTime date) {
  final jd = _gregorianJdn(date.year, date.month, date.day);
  var l = jd - 1948440 + 10632;
  final n = ((l - 1) / 10631).floor();
  l = l - 10631 * n + 354;
  final j = ((10985 - l) / 5316).floor() *
          ((50 * l) / 17719).floor() +
      (l / 5670).floor() * ((43 * l) / 15238).floor();
  l = l -
      ((30 - j) / 15).floor() * ((17719 * j) / 50).floor() -
      (j / 16).floor() * ((15238 * j) / 43).floor() +
      29;
  final month = (24 * l / 709).floor();
  final day = l - (709 * month / 24).floor();
  final year = 30 * n + j - 30;
  return _HijriDate(year, month, day);
}

DateTime _fromHijri(int year, int month, int day) {
  final jd = day +
      (29.5 * (month - 1) + 0.999999).floor() +
      (year - 1) * 354 +
      ((3 + 11 * year) / 30).floor() +
      1948439;
  var l = jd + 68569;
  final n = (4 * l / 146097).floor();
  l -= (146097 * n + 3) ~/ 4;
  final i = (4000 * (l + 1) / 1461001).floor();
  l = l - (1461 * i) ~/ 4 + 31;
  final j = (80 * l / 2447).floor();
  final d = l - (2447 * j) ~/ 80;
  l = (j / 11).floor();
  final m = j + 2 - 12 * l;
  final y = 100 * (n - 49) + i + l;
  return DateTime(y, m, d);
}

class HijriCalendarPage extends StatefulWidget {
  const HijriCalendarPage({super.key});

  @override
  State<HijriCalendarPage> createState() => _HijriCalendarPageState();
}

class _HijriCalendarPageState extends State<HijriCalendarPage> {
  late _HijriDate _shown;

  @override
  void initState() {
    super.initState();
    _shown = _toHijri(DateTime.now());
  }

  void _moveMonth(int delta) {
    var year = _shown.year;
    var month = _shown.month + delta;
    if (month < 1) { month = 12; year--; }
    if (month > 12) { month = 1; year++; }
    setState(() => _shown = _HijriDate(year, month, 1));
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = _fromHijri(_shown.year, _shown.month, 1);
    final nextMonth = _shown.month == 12
        ? _fromHijri(_shown.year + 1, 1, 1)
        : _fromHijri(_shown.year, _shown.month + 1, 1);
    final days = nextMonth.difference(firstDay).inDays.clamp(29, 30);
    final today = _toHijri(DateTime.now());
    final offset = firstDay.weekday % 7;
    return Scaffold(
      appBar: AppBar(title: const Text('হিজরি ক্যালেন্ডার')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              const Text('আজকের আনুমানিক হিজরি তারিখ', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('${today.day} ${_months[today.month - 1]} ${today.year} হিজরি',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 8),
              const Text('এটি গাণিতিক/নাগরিক ক্যালেন্ডারভিত্তিক আনুমানিক তারিখ। বাংলাদেশে চাঁদ দেখার সরকারি ঘোষণায় এক দিন পার্থক্য হতে পারে.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 12, height: 1.5)),
            ]),
          )),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(onPressed: () => _moveMonth(-1), icon: const Icon(Icons.chevron_left)),
            Text('${_months[_shown.month - 1]} ${_shown.year} হিজরি',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            IconButton(onPressed: () => _moveMonth(1), icon: const Icon(Icons.chevron_right)),
          ]),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final day in _weekdays)
                Center(child: Text(day, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12))),
              for (var i = 0; i < offset; i++) const SizedBox.shrink(),
              for (var day = 1; day <= days; day++)
                Center(child: Container(
                  width: 38, height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: today.year == _shown.year && today.month == _shown.month && today.day == day
                        ? Theme.of(context).colorScheme.primary
                        : null,
                    shape: BoxShape.circle,
                  ),
                  child: Text('$day', style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: today.year == _shown.year && today.month == _shown.month && today.day == day
                        ? Theme.of(context).colorScheme.onPrimary
                        : null,
                  )),
                )),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() => _shown = _toHijri(DateTime.now())),
            icon: const Icon(Icons.today),
            label: const Text('আজকের মাসে ফিরে যান'),
          ),
        ],
      ),
    );
  }
}
