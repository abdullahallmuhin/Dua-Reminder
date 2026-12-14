import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
const String audioBucket = 'dua-audio';

class AudioLibraryService {
  static bool get isConfigured => supabaseUrl.startsWith('https://') && supabasePublishableKey.isNotEmpty;
  static Future<void> initialize() async {
    if (isConfigured) await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  }
  static SupabaseClient get client => Supabase.instance.client;
  static bool get isAdmin {
    final user = isConfigured ? client.auth.currentUser : null;
    return user != null && user.appMetadata['role'] == 'admin';
  }
  static Future<Map<String, dynamic>?> getAudio(String duaId) async {
    final prefs = await SharedPreferences.getInstance();
    if (isConfigured) {
      try {
        final row = await client.from('dua_audio').select('dua_id,title,storage_path,updated_at').eq('dua_id', duaId).maybeSingle();
        if (row != null) {
          await prefs.setString('audio_path_$duaId', row['storage_path'] as String);
          await prefs.setString('audio_title_$duaId', row['title'] as String? ?? '');
          return row;
        }
      } catch (_) {
        // A previously cached recording can still be played offline.
      }
    }
    final cachedPath = prefs.getString('audio_path_$duaId');
    if (cachedPath == null) return null;
    return {'dua_id': duaId, 'title': prefs.getString('audio_title_$duaId') ?? '', 'storage_path': cachedPath};
  }
  static String publicUrl(String storagePath) => client.storage.from(audioBucket).getPublicUrl(storagePath);
  static String _safeId(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
  static Future<void> uploadAudio({required String duaId, required String title, required Uint8List bytes}) async {
    if (!isConfigured || !isAdmin) throw StateError('শুধু অনুমোদিত Admin অডিও আপলোড করতে পারবেন।');
    if (bytes.isEmpty) throw ArgumentError('অডিও ফাইলটি খালি।');
    final path = '${_safeId(duaId)}.mp3';
    await client.storage.from(audioBucket).uploadBinary(path, bytes,
      fileOptions: const FileOptions(contentType: 'audio/mpeg', upsert: true));
    await client.from('dua_audio').upsert({
      'dua_id': duaId, 'title': title.trim(), 'storage_path': path,
      'uploaded_by': client.auth.currentUser!.id,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'dua_id');
  }
  static Future<void> deleteAudio(String duaId, String storagePath) async {
    if (!isConfigured || !isAdmin) throw StateError('শুধু অনুমোদিত Admin অডিও মুছতে পারবেন।');
    await client.storage.from(audioBucket).remove([storagePath]);
    await client.from('dua_audio').delete().eq('dua_id', duaId);
  }
  static Future<File?> offlineFile(String duaId) async {
    final directory = await getApplicationSupportDirectory();
    final file = File('${directory.path}/dua_audio_${_safeId(duaId)}.mp3');
    if (await file.exists() && await file.length() > 0) return file;
    return null;
  }
  static Future<File> downloadForOffline(String duaId, String url) async {
    final directory = await getApplicationSupportDirectory();
    final file = File('${directory.path}/dua_audio_${_safeId(duaId)}.mp3');
    if (await file.exists() && await file.length() > 0) return file;
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
      throw HttpException('অডিও ডাউনলোড করা যায়নি (${response.statusCode})');
    }
    await file.writeAsBytes(response.bodyBytes, flush: true);
    return file;
  }
}