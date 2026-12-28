import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/quran/domain/entities/quran_entities.dart';

/// Stockage privé des fichiers audio téléchargés (jamais dans SQLite).
class QuranAudioFileStore {
  Future<Directory> _baseDir() async {
    if (kIsWeb) {
      throw UnsupportedError('Le stockage audio local hors ligne est réservé au mobile.');
    }
    final supportDir = await getApplicationSupportDirectory();
    final audioDir = Directory(p.join(supportDir.path, 'quran_audio'));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    return audioDir;
  }

  Future<String> targetPathForChapter({
    required int reciterId,
    required int chapterId,
    RecitationScope scope = RecitationScope.chapter,
  }) async {
    final base = await _baseDir();
    final scopeFolder = scope == RecitationScope.chapter ? 'chapter' : 'ayah';
    final dir = Directory(p.join(base.path, scopeFolder, '$reciterId'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return p.join(dir.path, '$chapterId.mp3');
  }

  Future<bool> exists(String filePath) async {
    if (filePath.isEmpty) return false;
    final file = File(filePath);
    if (!await file.exists()) return false;
    return (await file.length()) > 0;
  }

  Future<int> fileSize(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return 0;
    return file.length();
  }

  Future<void> deleteFile(String filePath) async {
    if (filePath.isEmpty) return;
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<int> computeTotalUsedBytes() async {
    if (kIsWeb) return 0;
    final base = await _baseDir();
    if (!await base.exists()) return 0;
    var total = 0;
    await for (final entity in base.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 Mo';
    const kb = 1024.0;
    const mb = kb * 1024.0;
    if (bytes < kb) return '$bytes o';
    if (bytes < mb) return '${(bytes / kb).toStringAsFixed(1)} Ko';
    return '${(bytes / mb).toStringAsFixed(1)} Mo';
  }
}
