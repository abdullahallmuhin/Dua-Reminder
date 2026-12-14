import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'audio_library_service.dart';

class DuaAudioPlayer extends StatefulWidget {
  const DuaAudioPlayer({super.key, required this.duaId});
  final String duaId;
  @override
  State<DuaAudioPlayer> createState() => _DuaAudioPlayerState();
}
class _DuaAudioPlayerState extends State<DuaAudioPlayer> {
  final AudioPlayer _player = AudioPlayer();
  Map<String, dynamic>? _audio;
  bool _loading = true, _downloading = false, _playing = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _loadAudio();
    _player.playerStateStream.listen((state) {
      if (mounted) setState(() => _playing = state.playing);
    });
  }
  Future<void> _loadAudio() async {
    try {
      final audio = await AudioLibraryService.getAudio(widget.duaId);
      if (mounted) setState(() { _audio = audio; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'অডিও লোড করা যায়নি। ইন্টারনেট সংযোগ পরীক্ষা করুন।'; _loading = false; });
    }
  }
  Future<void> _play() async {
    if (_audio == null) return;
    try {
      if (_playing) { await _player.pause(); return; }
      if (_player.processingState == ProcessingState.idle) {
        final cached = await AudioLibraryService.offlineFile(widget.duaId);
        if (cached != null) {
          await _player.setFilePath(cached.path);
        } else {
          await _player.setUrl(AudioLibraryService.publicUrl(_audio!['storage_path'] as String));
        }
      }
      await _player.play();
    } catch (_) {
      if (mounted) setState(() => _error = 'অডিও চালানো যায়নি।');
    }
  }
  Future<void> _download() async {
    if (_audio == null || _downloading) return;
    setState(() => _downloading = true);
    try {
      final file = await AudioLibraryService.downloadForOffline(
        widget.duaId, AudioLibraryService.publicUrl(_audio!['storage_path'] as String));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('অফলাইনে শোনার জন্য সংরক্ষিত: \${file.uri.pathSegments.last}')));
    } catch (_) {
      if (mounted) setState(() => _error = 'অডিও ডাউনলোড ব্যর্থ হয়েছে।');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }
  @override
  void dispose() { _player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (_loading || _audio == null) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        OutlinedButton.icon(onPressed: _play,
          icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
          label: Text(_playing ? 'বিরতি' : 'অডিও শুনুন')),
        IconButton(tooltip: 'অফলাইনে সংরক্ষণ', onPressed: _downloading ? null : _download,
          icon: _downloading
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.download_for_offline_outlined)),
      ]),
      if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
    ]);
  }
}