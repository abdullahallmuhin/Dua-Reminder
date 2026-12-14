import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'audio_library_service.dart';

class AdminAudioPage extends StatefulWidget {
  const AdminAudioPage({super.key});
  @override
  State<AdminAudioPage> createState() => _AdminAudioPageState();
}
class _AdminAudioPageState extends State<AdminAudioPage> {
  final _email = TextEditingController(), _password = TextEditingController();
  final _duaId = TextEditingController(), _title = TextEditingController();
  bool _busy = false, _signedIn = false;
  String? _message;
  PlatformFile? _selectedFile;
  List<Map<String, dynamic>> _records = [];
  @override
  void dispose() { _email.dispose(); _password.dispose(); _duaId.dispose(); _title.dispose(); super.dispose(); }
  Future<void> _signIn() async {
    if (!AudioLibraryService.isConfigured) return;
    setState(() { _busy = true; _message = null; });
    try {
      await AudioLibraryService.client.auth.signInWithPassword(email: _email.text.trim(), password: _password.text);
      if (!AudioLibraryService.isAdmin) {
        await AudioLibraryService.client.auth.signOut();
        throw StateError('এই অ্যাকাউন্টে Admin অনুমতি নেই।');
      }
      setState(() => _signedIn = true);
      await _loadRecords();
    } catch (error) { setState(() => _message = 'লগইন করা যায়নি: $error'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _loadRecords() async {
    try {
      final rows = await AudioLibraryService.client.from('dua_audio')
        .select('dua_id,title,storage_path,updated_at').order('updated_at', ascending: false);
      if (mounted) setState(() => _records = List<Map<String, dynamic>>.from(rows));
    } catch (error) { if (mounted) setState(() => _message = 'অডিও তালিকা লোড হয়নি: $error'); }
  }
  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['mp3'], withData: true);
    if (result != null && result.files.isNotEmpty) setState(() => _selectedFile = result.files.single);
  }
  Future<void> _upload() async {
    final file = _selectedFile;
    if (_duaId.text.trim().isEmpty || _title.text.trim().isEmpty || file?.bytes == null) {
      setState(() => _message = 'দোয়ার ID, নাম এবং MP3 ফাইল নির্বাচন করুন।'); return;
    }
    setState(() { _busy = true; _message = null; });
    try {
      await AudioLibraryService.uploadAudio(duaId: _duaId.text.trim(), title: _title.text.trim(), bytes: file!.bytes!);
      _selectedFile = null;
      setState(() => _message = 'অডিও সফলভাবে আপলোড হয়েছে।');
      await _loadRecords();
    } catch (error) { setState(() => _message = 'আপলোড ব্যর্থ: $error'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _delete(Map<String, dynamic> row) async {
    setState(() => _busy = true);
    try {
      await AudioLibraryService.deleteAudio(row['dua_id'] as String, row['storage_path'] as String);
      await _loadRecords();
      if (mounted) setState(() => _message = 'অডিও মুছে ফেলা হয়েছে।');
    } catch (error) { if (mounted) setState(() => _message = 'মুছে ফেলা যায়নি: $error'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    if (!AudioLibraryService.isConfigured) {
      return Scaffold(appBar: AppBar(title: const Text('Admin Audio Panel')),
        body: const Padding(padding: EdgeInsets.all(20), child: Text(
          'অডিও আপলোড চালু করতে Supabase Storage ও Database সংযুক্ত করতে হবে। '
          'supabase/audio_setup.sql ফাইলের নির্দেশনা অনুসরণ করুন। এরপর SUPABASE_URL এবং '
          'SUPABASE_ANON_KEY দিয়ে অ্যাপ build করতে হবে।', style: TextStyle(height: 1.6))));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Audio Panel'), actions: [
        if (_signedIn) IconButton(tooltip: 'লগআউট', onPressed: () async {
          await AudioLibraryService.client.auth.signOut();
          if (mounted) setState(() { _signedIn = false; _records = []; });
        }, icon: const Icon(Icons.logout)),
      ]),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        if (!_signedIn) ...[
          const Text('শুধু অনুমোদিত Admin প্রবেশ করতে পারবেন।', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Admin ইমেইল')),
          const SizedBox(height: 10),
          TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'পাসওয়ার্ড')),
          const SizedBox(height: 14),
          FilledButton.icon(onPressed: _busy ? null : _signIn, icon: const Icon(Icons.lock_open),
            label: Text(_busy ? 'অপেক্ষা করুন...' : 'Admin Login')),
        ] else ...[
          const Text('নতুন দোয়ার অডিও যোগ করুন', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 12),
          TextField(controller: _duaId, decoration: const InputDecoration(labelText: 'দোয়ার ID', hintText: 'যেমন: knowledge')),
          const SizedBox(height: 10),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'অডিওর নাম')),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: _pickFile, icon: const Icon(Icons.audio_file_outlined),
            label: Text(_selectedFile?.name ?? 'MP3 ফাইল নির্বাচন করুন')),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: _busy ? null : _upload, icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(_busy ? 'আপলোড হচ্ছে...' : 'অডিও আপলোড করুন')),
          const SizedBox(height: 24),
          const Text('আপলোড করা অডিও', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 8),
          if (_records.isEmpty) const Text('এখনো কোনো অডিও আপলোড করা হয়নি।'),
          for (final row in _records) Card(child: ListTile(
            title: Text(row['title'] as String? ?? row['dua_id'] as String),
            subtitle: Text('ID: \${row['dua_id']}'),
            trailing: IconButton(tooltip: 'অডিও মুছুন', onPressed: _busy ? null : () => _delete(row),
              icon: const Icon(Icons.delete_outline, color: Colors.red)),
          )),
        ],
        if (_message != null) ...[const SizedBox(height: 14), Text(_message!,
          style: TextStyle(color: Theme.of(context).colorScheme.primary))],
      ]),
    );
  }
}