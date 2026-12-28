import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../quran/domain/entities/quran_entities.dart';

/// سجلّ القرّاء المعتمدين للتلاوة آيةً بآية عبر المصدر الرسمي `everyayah.com`
/// (تم التحقّق من كل رابط مباشرة: `HTTP 200` + `CORS: *`).
///
/// جميع المعرّفات سالبة (`-2001..-2199`) حتى لا تتصادم مع معرّفات Quran Foundation الموجبة.
class EveryAyahReciters {
  EveryAyahReciters._();

  static const String _baseUrl = 'https://everyayah.com/data';

  static const List<({QuranReciter reciter, String folder})> _entries = [
    // --- حفص عن عاصم (18 قارئاً) ---
    (
      reciter: QuranReciter(
        id: -2001,
        name: 'سعد الغامدي',
        arabicName: 'سعد الغامدي',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Ghamadi_40kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2002,
        name: 'مشاري راشد العفاسي',
        arabicName: 'مشاري راشد العفاسي',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Alafasy_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2003,
        name: 'محمود خليل الحصري',
        arabicName: 'محمود خليل الحصري',
        style: 'حفص عن عاصم • مرتل',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Husary_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2004,
        name: 'محمود خليل الحصري (المعلّم)',
        arabicName: 'محمود خليل الحصري (المعلّم)',
        style: 'حفص عن عاصم • للحفظ',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Husary_Muallim_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2005,
        name: 'محمد صديق المنشاوي',
        arabicName: 'محمد صديق المنشاوي',
        style: 'حفص عن عاصم • مرتل',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Minshawy_Murattal_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2006,
        name: 'محمد صديق المنشاوي (مجود)',
        arabicName: 'محمد صديق المنشاوي (مجود)',
        style: 'حفص عن عاصم • مجود',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Minshawy_Mujawwad_192kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2007,
        name: 'عبد الباسط عبد الصمد',
        arabicName: 'عبد الباسط عبد الصمد',
        style: 'حفص عن عاصم • مرتل',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Abdul_Basit_Murattal_192kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2008,
        name: 'عبد الباسط عبد الصمد (مجود)',
        arabicName: 'عبد الباسط عبد الصمد (مجود)',
        style: 'حفص عن عاصم • مجود',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Abdul_Basit_Mujawwad_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2009,
        name: 'عبد الرحمن السديس',
        arabicName: 'عبد الرحمن السديس',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Abdurrahmaan_As-Sudais_192kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2010,
        name: 'ماهر المعيقلي',
        arabicName: 'ماهر المعيقلي',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'MaherAlMuaiqly128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2011,
        name: 'سعود الشريم',
        arabicName: 'سعود الشريم',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Saood_ash-Shuraym_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2012,
        name: 'ياسر الدوسري',
        arabicName: 'ياسر الدوسري',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Yasser_Ad-Dussary_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2013,
        name: 'أحمد بن علي العجمي',
        arabicName: 'أحمد بن علي العجمي',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Ahmed_ibn_Ali_al-Ajamy_128kbps_ketaballah.net',
    ),
    (
      reciter: QuranReciter(
        id: -2014,
        name: 'هاني الرفاعي',
        arabicName: 'هاني الرفاعي',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Hani_Rifai_192kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2015,
        name: 'فارس عباد',
        arabicName: 'فارس عباد',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Fares_Abbad_64kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2016,
        name: 'أبو بكر الشاطري',
        arabicName: 'أبو بكر الشاطري',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Abu_Bakr_Ash-Shaatree_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2017,
        name: 'ناصر القطامي',
        arabicName: 'ناصر القطامي',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Nasser_Alqatami_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2018,
        name: 'محمد أيوب',
        arabicName: 'محمد أيوب',
        style: 'حفص عن عاصم',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'Muhammad_Ayyoub_128kbps',
    ),

    // --- ورش عن نافع (4 قرّاء آيةً بآية) ---
    (
      reciter: QuranReciter(
        id: husaryWarshId,
        name: 'محمود خليل الحصري (ورش)',
        arabicName: 'محمود خليل الحصري (ورش)',
        style: 'ورش عن نافع • مرتل',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: '',
    ),
    (
      reciter: QuranReciter(
        id: -2101,
        name: 'عبد الباسط عبد الصمد (ورش)',
        arabicName: 'عبد الباسط عبد الصمد (ورش)',
        style: 'ورش عن نافع',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'warsh/warsh_Abdul_Basit_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2102,
        name: 'إبراهيم الدوسري (ورش)',
        arabicName: 'إبراهيم الدوسري (ورش)',
        style: 'ورش عن نافع',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'warsh/warsh_ibrahim_aldosary_128kbps',
    ),
    (
      reciter: QuranReciter(
        id: -2103,
        name: 'ياسين الجزائري (ورش)',
        arabicName: 'ياسين الجزائري (ورش)',
        style: 'ورش عن نافع',
        scope: RecitationScope.ayah,
        languageName: 'arabic',
      ),
      folder: 'warsh/warsh_yassin_al_jazaery_64kbps',
    ),
  ];

  /// معرّف مستقل لـ «محمود خليل الحصري (ورش)» عبر توقيت الآيات الرسمي من `mp3quran.net`.
  static const int husaryWarshId = -2104;
  static const String _husaryWarshAudioBase =
      'https://cdn.mp3quran.net/audio/mahmoud-husary/r3';
  static const int _husaryWarshReadId = 120;

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  static final List<QuranReciter> all =
      _entries.map((e) => e.reciter).toList(growable: false);

  static bool isEveryAyahId(int reciterId) =>
      reciterId != husaryWarshId && _entries.any((e) => e.reciter.id == reciterId);

  static bool isHusaryWarsh(int reciterId) => reciterId == husaryWarshId;

  static bool isWarsh(QuranReciter reciter) =>
      (reciter.style ?? '').contains('ورش');

  /// يجلب توقيت الآيات بالمللي ثانية للشيخ محمود خليل الحصري (ورش عن نافع)
  /// من `mp3quran.net/api/v3/ayat_timing` ويحفظها محلياً لتشغيل كل آية بدقة مع التكرار.
  static Future<List<QuranRecitationAudio>> fetchHusaryWarshAudios(
    int chapterId,
  ) async {
    final sss = chapterId.toString().padLeft(3, '0');
    final mp3Url = '$_husaryWarshAudioBase/$sss.mp3';
    final cacheKey = 'mp3q_husary_warsh_t_$chapterId';

    List<dynamic>? rawList;
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        final decoded = jsonDecode(cached);
        if (decoded is List && decoded.isNotEmpty) rawList = decoded;
      }
    } catch (_) {}

    if (rawList == null) {
      final resp = await _dio.get<dynamic>(
        'https://www.mp3quran.net/api/v3/ayat_timing',
        queryParameters: {'surah': chapterId, 'read': _husaryWarshReadId},
      );
      if (resp.statusCode == 200 && resp.data != null) {
        final parsed = resp.data is String ? jsonDecode(resp.data as String) : resp.data;
        if (parsed is List && parsed.isNotEmpty) {
          rawList = parsed;
          SharedPreferences.getInstance()
              .then((p) => p.setString(cacheKey, jsonEncode(parsed)))
              .ignore();
        }
      }
    }

    if (rawList == null || rawList.isEmpty) return const [];

    final audios = <QuranRecitationAudio>[];
    for (final raw in rawList) {
      if (raw is! Map) continue;
      final ayahRaw = raw['ayah'];
      final startRaw = raw['start_time'];
      final endRaw = raw['end_time'];
      final ayahNum = ayahRaw is int ? ayahRaw : int.tryParse('$ayahRaw');
      final startMs = startRaw is int ? startRaw : int.tryParse('$startRaw');
      final endMs = endRaw is int ? endRaw : int.tryParse('$endRaw');
      if (ayahNum == null ||
          ayahNum <= 0 ||
          startMs == null ||
          endMs == null ||
          endMs <= startMs) {
        continue;
      }
      audios.add(
        QuranRecitationAudio(
          id: husaryWarshId * 100000 + chapterId * 1000 + ayahNum,
          reciterId: husaryWarshId,
          chapterId: chapterId,
          verseKey: '$chapterId:$ayahNum',
          audioUrl: mp3Url,
          durationMs: endMs - startMs,
          segmentsJson: jsonEncode({
            'clip_start_ms': startMs,
            'clip_end_ms': endMs,
          }),
        ),
      );
    }
    return audios;
  }

  static String? folderForId(int reciterId) {
    for (final e in _entries) {
      if (e.reciter.id == reciterId) return e.folder;
    }
    return null;
  }

  /// يولّد روابط التلاوة الرسمية آيةً بآية (`SSSAAA.mp3`) لكامل السورة دون أي استدعاء شبكي إضافي.
  static List<QuranRecitationAudio> buildChapterAudios({
    required int reciterId,
    required int chapterId,
    required int versesCount,
  }) {
    final folder = folderForId(reciterId);
    if (folder == null || versesCount <= 0) return const [];
    final sss = chapterId.toString().padLeft(3, '0');
    return List.generate(versesCount, (i) {
      final verseNum = i + 1;
      final aaa = verseNum.toString().padLeft(3, '0');
      return QuranRecitationAudio(
        id: reciterId * 100000 + chapterId * 1000 + verseNum,
        reciterId: reciterId,
        chapterId: chapterId,
        verseKey: '$chapterId:$verseNum',
        audioUrl: '$_baseUrl/$folder/$sss$aaa.mp3',
      );
    }, growable: false);
  }
}
