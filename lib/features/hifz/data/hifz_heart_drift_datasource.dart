import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/quran_database.dart';
import '../domain/hifz_heart_models.dart';

/// مصدر البيانات المحلي المستقل لوحدة « قلبي ».
/// يحفظ حالات السور في جدول Drift (`HifzHeartSurahs`)
/// وتفضيلات الألوان في `SharedPreferences`.
class HifzHeartDriftDataSource {
  final QuranDatabase _db;

  static const String _kColorModeKey = 'hifz_heart_color_mode_v1';
  static const String _kActiveColorKey = 'hifz_heart_active_color_v1';
  static const String _kCelebratedKey = 'hifz_heart_celebrated_114_v1';

  HifzHeartDriftDataSource(this._db);

  Future<Map<int, HeartSurahRecord>> loadAllRecords() async {
    try {
      final rows = await _db.select(_db.hifzHeartSurahs).get();
      return {
        for (final r in rows)
          r.surahNumber: HeartSurahRecord(
            surahNumber: r.surahNumber,
            isMemorized: r.isMemorized,
            colorHex: r.colorHex,
            memorizedAt: r.memorizedAt,
            updatedAt: r.updatedAt,
          ),
      };
    } catch (e) {
      if (kDebugMode) debugPrint('HifzHeartDrift load error: $e');
      return const {};
    }
  }

  Future<void> upsertRecord(HeartSurahRecord record) async {
    await _db.into(_db.hifzHeartSurahs).insertOnConflictUpdate(
          HifzHeartSurahsCompanion(
            surahNumber: Value(record.surahNumber),
            isMemorized: Value(record.isMemorized),
            colorHex: Value(record.colorHex),
            memorizedAt: Value(record.memorizedAt),
            updatedAt: Value(record.updatedAt),
          ),
        );
  }

  Future<void> upsertBatch(List<HeartSurahRecord> records) async {
    if (records.isEmpty) return;
    await _db.batch((batch) {
      for (final record in records) {
        batch.insert(
          _db.hifzHeartSurahs,
          HifzHeartSurahsCompanion(
            surahNumber: Value(record.surahNumber),
            isMemorized: Value(record.isMemorized),
            colorHex: Value(record.colorHex),
            memorizedAt: Value(record.memorizedAt),
            updatedAt: Value(record.updatedAt),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  Future<
      ({
        HeartColorMode colorMode,
        String activeColorHex,
        bool hasCelebrated114,
      })> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeName = prefs.getString(_kColorModeKey);
      final mode = HeartColorMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => HeartColorMode.unified,
      );
      final colorHex =
          prefs.getString(_kActiveColorKey) ?? HeartPaletteColor.defaultHex;
      final celebrated = prefs.getBool(_kCelebratedKey) ?? false;
      return (
        colorMode: mode,
        activeColorHex: colorHex,
        hasCelebrated114: celebrated,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('HifzHeart prefs load error: $e');
      return (
        colorMode: HeartColorMode.unified,
        activeColorHex: HeartPaletteColor.defaultHex,
        hasCelebrated114: false,
      );
    }
  }

  Future<void> saveColorMode(HeartColorMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kColorModeKey, mode.name);
    } catch (e) {
      if (kDebugMode) debugPrint('HifzHeart colorMode save error: $e');
    }
  }

  Future<void> saveActiveColor(String colorHex) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kActiveColorKey, colorHex);
    } catch (e) {
      if (kDebugMode) debugPrint('HifzHeart activeColor save error: $e');
    }
  }

  Future<void> saveCelebrated114(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kCelebratedKey, value);
    } catch (e) {
      if (kDebugMode) debugPrint('HifzHeart celebrated save error: $e');
    }
  }
}
