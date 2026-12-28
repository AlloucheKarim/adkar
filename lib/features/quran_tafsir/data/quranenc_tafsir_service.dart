import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../quran/domain/entities/quran_entities.dart';

/// خدمة **المختصر في التفسير** باللغة الفرنسية (`french_mokhtasar`)
/// من المصدر المفتوح الرسمي `QuranEnc` (مع حفظ محلي في `SharedPreferences`
/// للعمل دون إنترنت عند إعادة فتح نفس الآية).
class QuranEncTafsirService {
  QuranEncTafsirService._();
  static final QuranEncTafsirService instance = QuranEncTafsirService._();

  /// معرّف سالب مستقل تماماً حتى لا يتصادم مع معرّفات Quran Foundation الموجبة.
  static const int frenchMokhtasarId = -1001;

  static const QuranResourceInfo frenchMokhtasarResource = QuranResourceInfo(
    resourceId: frenchMokhtasarId,
    resourceType: 'tafsir',
    name: 'المختصر في التفسير (Al-Mokhtasar)',
    authorName: 'مركز تفسير للدراسات القرآنية • QuranEnc',
    languageName: 'french',
  );

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  final Map<String, String> _memCache = {};

  static String _cacheKey(String verseKey) => 'qenc_fr_mokhtasar_$verseKey';

  Future<QuranTafsir?> fetchFrenchMokhtasar(String verseKey) async {
    final parts = verseKey.split(':');
    if (parts.length != 2) return null;
    final sura = int.tryParse(parts[0]);
    final aya = int.tryParse(parts[1]);
    if (sura == null || aya == null) return null;

    // 1. كاش الذاكرة
    final mem = _memCache[verseKey];
    if (mem != null && mem.isNotEmpty) {
      return _buildEntity(verseKey, mem);
    }

    // 2. كاش محلي للعمل بدون إنترنت
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_cacheKey(verseKey));
      if (saved != null && saved.isNotEmpty) {
        _memCache[verseKey] = saved;
        return _buildEntity(verseKey, saved);
      }
    } catch (_) {}

    // 3. جلب مباشر من QuranEnc (CORS *)
    try {
      final response = await _dio.get<dynamic>(
        'https://quranenc.com/api/v1/translation/aya/french_mokhtasar/$sura/$aya',
      );
      final data = response.data;
      final result = data is Map ? data['result'] : null;
      final rawText = result is Map ? result['translation']?.toString() : null;
      if (rawText == null || rawText.trim().isEmpty) return null;

      // تنظيف رموز التسطير البسيطة من نص QuranEnc دون المساس بأي معنى
      final cleaned = rawText
          .replaceAll('( )', '')
          .replaceAll('`', '')
          .replaceAll(RegExp(r'[ \t]{2,}'), ' ')
          .trim();

      _memCache[verseKey] = cleaned;
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString(_cacheKey(verseKey), cleaned);
      }).ignore();

      return _buildEntity(verseKey, cleaned);
    } catch (e) {
      debugPrint('QuranEnc french_mokhtasar fetch error ($verseKey): $e');
      return null;
    }
  }

  QuranTafsir _buildEntity(String verseKey, String text) => QuranTafsir(
        verseKey: verseKey,
        resourceId: frenchMokhtasarId,
        text: text,
        authorName: 'المختصر في التفسير — مركز تفسير (QuranEnc)',
        language: 'french',
      );
}
