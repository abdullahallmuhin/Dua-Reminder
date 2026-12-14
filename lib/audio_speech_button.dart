import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks the supplied Arabic text with the phone's installed speech engine.
/// This is synthesized speech, not a recording of a named Qari.
class AudioSpeechButton extends StatefulWidget {
  const AudioSpeechButton({super.key, required this.text, this.language = 'ar-SA'});
  final String text;
  final String language;

  @override
  State<AudioSpeechButton> createState() => _AudioSpeechButtonState();
}

class _AudioSpeechButtonState extends State<AudioSpeechButton> {
  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tts.setStartHandler(() {
      if (mounted) setState(() { _speaking = true; _busy = false; });
    });
    _tts.setCompletionHandler(() {
      if (mounted) setState(() { _speaking = false; _busy = false; });
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() { _speaking = false; _busy = false; });
    });
    _tts.setErrorHandler((_) {
      if (mounted) setState(() { _speaking = false; _busy = false; });
    });
  }

  Future<void> _toggle() async {
    if (_busy) return;
    if (_speaking) {
      await _tts.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    setState(() => _busy = true);
    try {
      await _tts.setLanguage(widget.language);
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.0);
      await _tts.speak(widget.text);
      if (mounted && !_speaking) setState(() => _busy = false);
    } catch (_) {
      if (mounted) {
        setState(() { _busy = false; _speaking = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('এই ফোনে আরবি ভয়েস পাওয়া যায়নি। Text-to-Speech সেটিংসে Arabic voice ইনস্টল করো।')),
        );
      }
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _busy ? null : _toggle,
      icon: _busy
          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(_speaking ? Icons.stop_circle_outlined : Icons.volume_up_outlined),
      label: Text(_speaking ? 'থামান' : 'শুনুন'),
    );
  }
}
