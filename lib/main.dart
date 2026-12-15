import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'reminder_settings_page.dart';
import 'reminder_service.dart';
import 'daily_adhkar_page.dart';
import 'audio_speech_button.dart';
import 'prayer_times_page.dart';
import 'admin_audio_page.dart';
import 'dua_audio_player.dart';
import 'audio_library_service.dart';
import 'adhan_audio_page.dart';
import 'qibla_page.dart';
import 'hijri_calendar_page.dart';
import 'prayer_alert_service.dart';
import 'prayer_alert_settings_page.dart';
import 'dua_catalog.dart';
import 'dua_catalog_extra.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AudioLibraryService.initialize();
  await ReminderService.instance.initialize();\n  await ReminderService.instance.refreshFromSavedSettings();
  final prayerAlerts = await PrayerAlertService.instance.load();
  if (prayerAlerts.values.any((enabled) => enabled)) {
    await PrayerAlertService.instance.configure(prayerAlerts);
  }
  runApp(const DuaReminderApp());
}

const Color emerald = Color(0xFF087F5B);
const Color gold = Color(0xFFD6A84F);

ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: emerald,
    brightness: brightness,
    primary: isDark ? const Color(0xFF72D6B0) : emerald,
    secondary: gold,
    surface: isDark ? const Color(0xFF17231E) : const Color(0xFFFFFFFF),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? const Color(0xFF101915) : const Color(0xFFF7FAF8),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF101915) : const Color(0xFFF7FAF8),
      foregroundColor: scheme.onSurface,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .55)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: .55),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? scheme.primary : null),
    ),
  );
}

class DuaReminderApp extends StatelessWidget {
  const DuaReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dua Reminder - দোয়া রিমাইন্ডার',
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;
  int tasbihCount = 0;
  int tasbihGoal = 100;
  String selectedTasbihId = 'subhanallah';
  bool darkMode = false;
  final Set<String> favorites = <String>{};

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      tasbihCount = prefs.getInt('tasbih_count') ?? 0;
      tasbihGoal = prefs.getInt('tasbih_goal') ?? 100;
      selectedTasbihId = prefs.getString('selected_tasbih_id') ?? 'subhanallah';
      darkMode = prefs.getBool('dark_mode') ?? false;
      favorites.addAll(prefs.getStringList('favorites') ?? const []);
    });
  }

  Future<void> _saveInt(String key, int value) async =>
      (await SharedPreferences.getInstance()).setInt(key, value);

  Future<void> _toggleFavorite(String id) async {
    setState(() {
      if (!favorites.add(id)) favorites.remove(id);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', favorites.toList());
  }

  Future<void> _setDarkMode(bool value) async {
    setState(() => darkMode = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(
        onOpenDuas: () => setState(() => selectedIndex = 1),
        tasbihCount: tasbihCount,
      ),
      DuaLibraryPage(
        favorites: favorites,
        onFavorite: _toggleFavorite,
      ),
      TasbihPage(
        count: tasbihCount,
        goal: tasbihGoal,
        selectedTasbihId: selectedTasbihId,
        onTasbihChanged: (value) async {
          setState(() { selectedTasbihId = value; tasbihCount = 0; tasbihGoal = allTasbihOptions.firstWhere((x) => x.id == value).suggestedCount; });
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('selected_tasbih_id', value);
          await prefs.setInt('tasbih_count', 0);
          await prefs.setInt('tasbih_goal', tasbihGoal);
        },
        onIncrement: () {
          setState(() => tasbihCount++);
          _saveInt('tasbih_count', tasbihCount);
        },
        onReset: () {
          setState(() => tasbihCount = 0);
          _saveInt('tasbih_count', 0);
        },
        onGoalChanged: (value) {
          setState(() => tasbihGoal = value);
          _saveInt('tasbih_goal', value);
        },
      ),
      const DailyAdhkarPage(),
      SettingsPage(darkMode: darkMode, onDarkModeChanged: _setDarkMode),
    ];

    return Theme(
      data: buildAppTheme(darkMode ? Brightness.dark : Brightness.light),
      child: Scaffold(
      body: SafeArea(child: IndexedStack(index: selectedIndex, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (value) => setState(() => selectedIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'হোম'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'দোয়া'),
          NavigationDestination(icon: Icon(Icons.fingerprint), label: 'তাসবিহ'),
          NavigationDestination(icon: Icon(Icons.wb_twilight_outlined), label: 'যিকির'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'সেটিংস'),
        ],
      ),
    ));
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpenDuas, required this.tasbihCount});
  final VoidCallback onOpenDuas;
  final int tasbihCount;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: emerald.withValues(alpha: .10), borderRadius: BorderRadius.circular(15)),
              child: SvgPicture.asset('assets/dua_reminder_logo.svg', fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('আসসালামু আলাইকুম', style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              Text('দোয়া রিমাইন্ডার', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
            ])),
            const Icon(Icons.notifications_none_rounded, color: emerald, size: 27),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF087F5B), Color(0xFF075B46)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white, fontSize: 23, height: 1.8)),
            SizedBox(height: 8),
            Text('আল্লাহর নামে, যিনি পরম করুণাময়, অতি দয়ালু।', style: TextStyle(color: Colors.white, fontSize: 14)),
            SizedBox(height: 12),
            Text('প্রতিদিনের আমল হোক সহজ ও সুন্দর', style: TextStyle(color: Color(0xFFFFE7B0), fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(height: 22),
        const SectionHeading(title: 'আজকের আমল', subtitle: 'নিয়মিত ছোট আমলও অনেক মূল্যবান'),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: StatCard(icon: Icons.favorite_outline, title: 'প্রিয় দোয়া', value: 'সংরক্ষিত', color: gold)),
          const SizedBox(width: 10),
          Expanded(child: StatCard(icon: Icons.fingerprint, title: 'আজকের তাসবিহ', value: '$tasbihCount বার', color: emerald)),
        ]),
        const SizedBox(height: 22),
        const SectionHeading(title: 'আজকের দোয়া', subtitle: 'কুরআন থেকে একটি সংক্ষিপ্ত দোয়া'),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('رَبِّ زِدْنِي عِلْمًا', textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: TextStyle(fontSize: 29, height: 1.8, color: emerald, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text('উচ্চারণ: রব্বি যিদনী ইলমা।', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              const Text('অর্থ: হে আমার রব! আমার জ্ঞান বৃদ্ধি করুন।'),
              const SizedBox(height: 8),
              const Text('সূরা ত্ব-হা, ২০:১১৪', style: TextStyle(color: emerald, fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: onOpenDuas, icon: const Icon(Icons.arrow_forward), label: const Text('সব দোয়া দেখুন')),
        const SizedBox(height: 22),
        const SectionHeading(title: 'দৈনিক স্মরণ', subtitle: 'নিজের সুবিধামতো সময় নির্ধারণ করুন'),
        const SizedBox(height: 10),
        const ReminderTile(icon: Icons.wb_sunny_outlined, title: 'সকাল ও সন্ধ্যার যিকির', subtitle: 'নোটিফিকেশন রিমাইন্ডার সেটিংসে চালু করা যাবে'),
        const ReminderTile(icon: Icons.nightlight_outlined, title: 'ঘুমানোর আগের দোয়া', subtitle: 'নোটিফিকেশন রিমাইন্ডার সেটিংসে চালু করা যাবে'),
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
    const SizedBox(height: 3),
    Text(subtitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
  ]);
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.icon, required this.title, required this.value, required this.color});
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(15),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 24),
      const SizedBox(height: 12),
      Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
      const SizedBox(height: 3),
      Text(value, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Theme.of(context).colorScheme.onSurface)),
    ]),
  ));
}

class ReminderTile extends StatelessWidget {
  const ReminderTile({super.key, required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    leading: CircleAvatar(backgroundColor: emerald.withValues(alpha: .10), child: Icon(icon, color: Theme.of(context).colorScheme.primary)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
    trailing: const Icon(Icons.chevron_right),
  ));
}

class DuaLibraryPage extends StatefulWidget {
  const DuaLibraryPage({super.key, required this.favorites, required this.onFavorite});
  final Set<String> favorites;
  final ValueChanged<String> onFavorite;

  @override
  State<DuaLibraryPage> createState() => _DuaLibraryPageState();
}

class _DuaLibraryPageState extends State<DuaLibraryPage> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final filtered = [...duaItems, ...additionalDuaItems].where((item) => ('${item.title} ${item.category} ${item.meaning} ${item.arabic} ${item.pronunciation} ${item.reference} ${item.searchTerms}').toLowerCase().contains(search.trim().toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('দোয়ার সংগ্রহ', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        TextField(
          onChanged: (value) => setState(() => search = value),
          decoration: InputDecoration(hintText: 'বাংলা / আরবি / উচ্চারণ দিয়ে দোয়া খুঁজুন...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: .55), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
        ),
        const SizedBox(height: 14),
        Text('${filtered.length}টি দোয়া', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        for (var index = 0; index < filtered.length; index++)
          Builder(builder: (context) { final item = filtered[index]; return Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                IconButton(onPressed: () => widget.onFavorite(item.id), icon: Icon(widget.favorites.contains(item.id) ? Icons.favorite : Icons.favorite_border, color: widget.favorites.contains(item.id) ? Colors.red : emerald)),
              ]),
              Text('ক্রমিক ${index + 1}  •  ${item.category}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text(item.arabic, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: TextStyle(fontSize: 25, height: 1.9, color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 10),
              Text('উচ্চারণ: ${item.pronunciation}', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('অর্থ: ${item.meaning}'),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerLeft, child: AudioSpeechButton(text: item.arabic)),
              DuaAudioPlayer(duaId: item.id),
              const SizedBox(height: 8),
              Text(item.reference, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 12)),
            ]),
          )); }),
        if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('কোনো দোয়া পাওয়া যায়নি।'))),
      ]),
    );
  }
}

class TasbihPage extends StatelessWidget {
  const TasbihPage({super.key, required this.count, required this.goal, required this.selectedTasbihId, required this.onTasbihChanged, required this.onIncrement, required this.onReset, required this.onGoalChanged});
  final int count;
  final int goal;
  final String selectedTasbihId;
  final ValueChanged<String> onTasbihChanged;
  final VoidCallback onIncrement;
  final VoidCallback onReset;
  final ValueChanged<int> onGoalChanged;

  @override
  Widget build(BuildContext context) {
    final progress = (count / goal).clamp(0.0, 1.0);
    final selected = allTasbihOptions.firstWhere((item) => item.id == selectedTasbihId, orElse: () => allTasbihOptions.first);
    return Scaffold(
      appBar: AppBar(title: const Text('ডিজিটাল তাসবিহ', style: TextStyle(fontWeight: FontWeight.w800)), actions: [IconButton(onPressed: onReset, tooltip: 'রিসেট', icon: const Icon(Icons.refresh))]),
      body: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          DropdownButtonFormField<String>(
            value: selected.id,
            decoration: const InputDecoration(labelText: 'যিকির / তাসবিহ নির্বাচন করুন'),
            items: allTasbihOptions.map((item) => DropdownMenuItem(value: item.id, child: Text(item.title, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (value) { if (value != null) onTasbihChanged(value); },
          ),
          const SizedBox(height: 18),
          Text(selected.arabic, textDirection: TextDirection.rtl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 29, color: emerald, height: 1.8)),
          const SizedBox(height: 8),
          Text(selected.pronunciation, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(selected.meaning, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(selected.reference, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.primary)),
          const SizedBox(height: 28),
          SizedBox(width: 230, height: 230, child: Stack(alignment: Alignment.center, children: [
            SizedBox.expand(child: CircularProgressIndicator(value: progress, strokeWidth: 10, backgroundColor: Theme.of(context).colorScheme.primaryContainer, color: Theme.of(context).colorScheme.primary)),
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('$count', style: TextStyle(fontSize: 54, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
              Text('লক্ষ্য: $goal', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ]),
          ])),
          const SizedBox(height: 28),
          SizedBox(width: 190, height: 62, child: FilledButton(onPressed: onIncrement, style: FilledButton.styleFrom(shape: const CircleBorder()), child: const Icon(Icons.add, size: 32))),
          const SizedBox(height: 18),
          Wrap(spacing: 8, children: [selected.suggestedCount, 33, 100, 500].toSet().map((value) => ChoiceChip(label: Text('$value বার'), selected: goal == value, onSelected: (_) => onGoalChanged(value))).toList()),
          const SizedBox(height: 8),
          TextButton(onPressed: onReset, child: const Text('কাউন্টার রিসেট করুন')),
        ]),
      )),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.darkMode, required this.onDarkModeChanged});
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('সেটিংস', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Card(child: ListTile(leading: Icon(Icons.language, color: emerald), title: Text('ভাষা'), subtitle: Text('বাংলা (প্রাথমিক)'))),
        Card(child: SwitchListTile(secondary: Icon(Icons.dark_mode_outlined, color: Theme.of(context).colorScheme.primary), title: const Text('ডার্ক মোড'), subtitle: const Text('রাতে আরামদায়কভাবে ব্যবহার করুন'), value: darkMode, onChanged: onDarkModeChanged)),
        Card(child: ListTile(leading: Icon(Icons.notifications_active_outlined, color: emerald), title: Text('দোয়া রিমাইন্ডার'), subtitle: Text('সকাল, সন্ধ্যা ও ঘুমানোর সময় নোটিফিকেশন চালু করুন'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReminderSettingsPage())))),
        Card(child: ListTile(leading: Icon(Icons.location_on_outlined, color: emerald), title: Text('অবস্থান ও নামাজের সময়'), subtitle: Text('শহর ও গণনা-পদ্ধতি নির্বাচন'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrayerTimesPage())))),
        Card(child: ListTile(leading: Icon(Icons.notifications_active_outlined, color: emerald), title: const Text('পাঁচ ওয়াক্ত নামাজের রিমাইন্ডার'), subtitle: const Text('প্রতিটি ওয়াক্ত আলাদাভাবে চালু করুন'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrayerAlertSettingsPage())))),
        Card(child: ListTile(leading: Icon(Icons.calendar_month_outlined, color: emerald), title: const Text('হিজরি ক্যালেন্ডার'), subtitle: const Text('আনুমানিক হিজরি তারিখ ও মাস দেখুন'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HijriCalendarPage())))),
        Card(child: ListTile(leading: Icon(Icons.explore_outlined, color: emerald), title: const Text('কিবলার দিক'), subtitle: const Text('কম্পাস দিয়ে কিবলার দিক নির্ণয়'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QiblaPage())))),
        Card(child: ListTile(leading: Icon(Icons.volume_up_outlined, color: emerald), title: const Text('আযানের অডিও নির্বাচন'), subtitle: const Text('পাঁচ ওয়াক্তের জন্য পছন্দের আযান বেছে নিন'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdhanAudioPage())))),
        Card(child: ListTile(leading: Icon(Icons.admin_panel_settings_outlined, color: emerald), title: Text('Admin Audio Panel'), subtitle: Text('দোয়ার MP3 অডিও আপলোড ও পরিচালনা'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminAudioPage())))),
        Card(child: ListTile(leading: Icon(Icons.info_outline, color: emerald), title: Text('অ্যাপ সম্পর্কে'), subtitle: Text('Dua Reminder - দোয়া রিমাইন্ডার · প্রাথমিক সংস্করণ'))),
      ]),
    );
  }
}
