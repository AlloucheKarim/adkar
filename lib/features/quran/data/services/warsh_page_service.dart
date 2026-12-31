import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';

import '../../../hifz/data/quran_hafs_metadata.dart';
import '../../domain/entities/quran_entities.dart';
import '../warsh_divisions_metadata.dart';

class WarshSurahMeta {
  final int surah;
  final int startPage;
  final int endPage;
  final int ayahCount;

  const WarshSurahMeta({
    required this.surah,
    required this.startPage,
    required this.endPage,
    required this.ayahCount,
  });
}

class WarshAhkamClass {
  final String id;
  final String labelAr;
  final String descriptionAr;
  final Color color;
  final Color darkColor;
  final List<String> rules;

  const WarshAhkamClass({
    required this.id,
    required this.labelAr,
    required this.descriptionAr,
    required this.color,
    required this.darkColor,
    required this.rules,
  });
}

class WarshPage {
  final int pageNumber;
  final List<WarshLine> lines;
  final bool isVerticallyCentered;
  final List<String> verseKeys;

  const WarshPage({
    required this.pageNumber,
    required this.lines,
    required this.isVerticallyCentered,
    required this.verseKeys,
  });

  factory WarshPage.fromJson(Map<String, dynamic> json) {
    final lines = ((json['lines'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(WarshLine.fromJson)
        .toList(growable: false);
    final seen = <String>{};
    final keys = <String>[];
    for (final line in lines) {
      for (final word in line.words) {
        final key = '${word.surah}:${word.verse}';
        if (seen.add(key)) keys.add(key);
      }
    }
    return WarshPage(
      pageNumber: json['pageNumber'] as int? ?? 1,
      lines: lines,
      isVerticallyCentered: json['isVerticallyCentered'] as bool? ?? false,
      verseKeys: keys,
    );
  }

  /// يحوّل آيات هذه الصفحة إلى قائمة `QuranVerse` متوافقة تماماً مع كل ميزات حفص
  /// (المفضلة، الملاحظات، الحفظ، الورد، التفسير، الترجمة، المشاركة، المشغّل الصوتي).
  List<QuranVerse> toQuranVerses() {
    final grouped = <String, List<String>>{};
    final meta = <String, ({int surah, int verse})>{};

    for (final line in lines) {
      for (final word in line.words) {
        if (word.charType == 'end') continue;
        final key = '${word.surah}:${word.verse}';
        grouped.putIfAbsent(key, () => <String>[]).add(word.text);
        meta.putIfAbsent(key, () => (surah: word.surah, verse: word.verse));
      }
    }

    final result = <QuranVerse>[];
    for (final key in verseKeys) {
      final m = meta[key];
      if (m == null) continue;
      final wordsText = grouped[key]?.join(' ') ?? '';
      final div = WarshDivisionsMetadata.divisionsForVerse(m.surah, m.verse);
      result.add(
        QuranVerse(
          id: m.surah * 1000 + m.verse,
          chapterId: m.surah,
          verseNumber: m.verse,
          verseKey: key,
          textUthmani: wordsText,
          pageNumber: pageNumber,
          juzNumber: div.juz,
          hizbNumber: div.hizb,
          rubElHizbNumber: div.rubGlobal,
        ),
      );
    }
    return result;
  }
}

class WarshLine {
  final int lineNumber;
  final String lineType;
  final int? surahNumber;
  final int? chapterId;
  final List<WarshWord> words;

  const WarshLine({
    required this.lineNumber,
    required this.lineType,
    this.surahNumber,
    this.chapterId,
    required this.words,
  });

  factory WarshLine.fromJson(Map<String, dynamic> json) {
    final meta = json['metadata'] as Map<String, dynamic>?;
    return WarshLine(
      lineNumber: json['lineNumber'] as int? ?? 0,
      lineType: json['lineType'] as String? ?? 'text',
      surahNumber: json['surahNumber'] as int?,
      chapterId: meta?['chapterId'] as int?,
      words: ((json['words'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(WarshWord.fromJson)
          .toList(growable: false),
    );
  }
}

class WarshWord {
  final int id;
  final int position;
  final String text;
  final String charType;
  final int surah;
  final int verse;
  final List<({int start, int end, String rule})> tajweed;

  const WarshWord({
    required this.id,
    required this.position,
    required this.text,
    required this.charType,
    required this.surah,
    required this.verse,
    required this.tajweed,
  });

  String get verseKey => '$surah:$verse';

  factory WarshWord.fromJson(Map<String, dynamic> json) {
    final rawTajweed = (json['tajweed'] as List?) ?? const [];
    final ranges = <({int start, int end, String rule})>[];
    for (final entry in rawTajweed) {
      if (entry is List && entry.length >= 3) {
        final s = entry[0] as int?;
        final e = entry[1] as int?;
        final r = entry[2] as String?;
        if (s != null && e != null && r != null) {
          ranges.add((start: s, end: e, rule: r));
        }
      }
    }
    return WarshWord(
      id: json['id'] as int? ?? 0,
      position: json['position'] as int? ?? 0,
      text: json['text'] as String? ?? '',
      charType: json['charType'] as String? ?? 'word',
      surah: json['surah'] as int? ?? 1,
      verse: json['verse'] as int? ?? 1,
      tajweed: ranges,
    );
  }
}

class _CharCluster {
  final int start;
  int end;
  final int baseCp;
  String? rule;
  int rank;

  _CharCluster({
    required this.start,
    required this.end,
    required this.baseCp,
    required this.rule,
    required this.rank,
  });
}

/// خدمة بيانات مصحف ورش عن نافع (604 صفحات، 6214 آية، 50083 قاعدة تجويد)
/// من حزمة `warsh-v30-604` (`adelpro/open-quran-view`) بحجم 1.72 ميجابايت فقط دون اتصال.
class WarshPageService {
  WarshPageService._();
  static final WarshPageService instance = WarshPageService._();

  static const String fontFamily = 'NotoNaskhWarsh';
  static const int totalPages = 604;
  static const int totalAyahs = 6214;
  static const String _zipAssetPath = 'assets/data/quran/warsh_v30_604.zip';

  /// أسماء السور الـ 114 بالتشكيل الكامل الصحيح للعرض في ترويسة المصحف.
  static const List<String> surahNamesWithTashkil = [
    'الْفَاتِحَة', 'الْبَقَرَة', 'آلِ عِمْرَان', 'النِّسَاء', 'الْمَائِدَة',
    'الْأَنْعَام', 'الْأَعْرَاف', 'الْأَنْفَال', 'التَّوْبَة', 'يُونُس',
    'هُود', 'يُوسُف', 'الرَّعْد', 'إِبْرَاهِيم', 'الْحِجْر',
    'النَّحْل', 'الْإِسْرَاء', 'الْكَهْف', 'مَرْيَم', 'طٰهٰ',
    'الْأَنْبِيَاء', 'الْحَجّ', 'الْمُؤْمِنُون', 'النُّور', 'الْفُرْقَان',
    'الشُّعَرَاء', 'النَّمْل', 'الْقَصَص', 'الْعَنْكَبُوت', 'الرُّوم',
    'لُقْمَان', 'السَّجْدَة', 'الْأَحْزَاب', 'سَبَأ', 'فَاطِر',
    'يٰس', 'الصَّافَّات', 'ص', 'الزُّمَر', 'غَافِر',
    'فُصِّلَتْ', 'الشُّورَىٰ', 'الزُّخْرُف', 'الدُّخَان', 'الْجَاثِيَة',
    'الْأَحْقَاف', 'مُحَمَّد', 'الْفَتْح', 'الْحُجُرَات', 'ق',
    'الذَّارِيَات', 'الطُّور', 'النَّجْم', 'الْقَمَر', 'الرَّحْمَٰن',
    'الْوَاقِعَة', 'الْحَدِيد', 'الْمُجَادِلَة', 'الْحَشْر', 'الْمُمْتَحَنَة',
    'الصَّفّ', 'الْجُمُعَة', 'الْمُنَافِقُون', 'التَّغَابُن', 'الطَّلَاق',
    'التَّحْرِيم', 'الْمُلْك', 'الْقَلَم', 'الْحَاقَّة', 'الْمَعَارِج',
    'نُوح', 'الْجِنّ', 'الْمُزَّمِّل', 'الْمُدَّثِّر', 'الْقِيَامَة',
    'الْإِنْسَان', 'الْمُرْسَلَات', 'النَّبَأ', 'النَّازِعَات', 'عَبَسَ',
    'التَّكْوِير', 'الْإِنْفِطَار', 'الْمُطَفِّفِين', 'الْإِنْشِقَاق', 'الْبُرُوج',
    'الطَّارِق', 'الْأَعْلَىٰ', 'الْغَاشِيَة', 'الْفَجْر', 'الْبَلَد',
    'الشَّمْس', 'اللَّيْل', 'الضُّحَىٰ', 'الشَّرْح', 'التِّين',
    'الْعَلَق', 'الْقَدْر', 'الْبَيِّنَة', 'الزَّلْزَلَة', 'الْعَادِيَات',
    'الْقَارِعَة', 'التَّكَاثُر', 'الْعَصْر', 'الْهُمَزَة', 'الْفِيل',
    'قُرَيْش', 'الْمَاعُون', 'الْكَوْثَر', 'الْكَافِرُون', 'النَّصْر',
    'الْمَسَد', 'الْإِخْلَاص', 'الْفَلَق', 'النَّاس',
  ];

  static String surahNameWithTashkil(int surahId) {
    if (surahId >= 1 && surahId <= surahNamesWithTashkil.length) {
      return surahNamesWithTashkil[surahId - 1];
    }
    return QuranHafsMetadata.surahById(surahId).nameAr;
  }

  /// ترتيب الأولوية مطابق لـ `WARSH_AHKAM_CLASSES` في `open-quran-view`.
  static const List<WarshAhkamClass> ahkamClasses = [
    WarshAhkamClass(
      id: 'taqlil',
      labelAr: 'تقليل وإمالة',
      descriptionAr:
          'إمالة الفتحة نحو الكسرة والألف نحو الياء (تقليلاً أو إمالةً كبرى) بحسب أصول رواية ورش عن نافع من طريق الأزرق.',
      color: Color(0xFFC24A06),
      darkColor: Color(0xFFFF8F4C),
      rules: ['taqlil', 'imala'],
    ),
    WarshAhkamClass(
      id: 'hamz',
      labelAr: 'نقل وإبدال',
      descriptionAr:
          'أحكام الهمز في رواية ورش: نقل حركة الهمزة إلى الساكن قبلها، أو إبدالها حرف مد، أو تسهيلها بين بين.',
      color: Color(0xFF2D7D16),
      darkColor: Color(0xFF7BE05E),
      rules: ['naql', 'ibdal_hamza', 'tashil'],
    ),
    WarshAhkamClass(
      id: 'lam_raa',
      labelAr: 'لام وراء',
      descriptionAr:
          'تغليظ اللام المفتوحة بشروطها الخاصة بورش، وترقيق الراء عند استيفاء أسباب الترقيق.',
      color: Color(0xFF1A56B0),
      darkColor: Color(0xFF5FA2FF),
      rules: ['warsh_lam_taghliz', 'warsh_raa_tarqeeq'],
    ),
    WarshAhkamClass(
      id: 'qalqalah',
      labelAr: 'قلقلة',
      descriptionAr:
          'اضطراب صوت حروف القلقلة (ق ط ب ج د) عند سكونها صغرى أو كبرى أو أكبر.',
      color: Color(0xFFD14B5C),
      darkColor: Color(0xFFFF7A8C),
      rules: ['qalqala_sughra', 'qalqala_kubra', 'qalqala_akbar'],
    ),
    WarshAhkamClass(
      id: 'iqlab',
      labelAr: 'إقلاب',
      descriptionAr:
          'قلب النون الساكنة أو التنوين ميماً مخفاة مع غنّة عند لقائها حرف الباء.',
      color: Color(0xFF1565C0),
      darkColor: Color(0xFF58B0FF),
      rules: ['iqlab'],
    ),
    WarshAhkamClass(
      id: 'ikhfa',
      labelAr: 'إخفاء',
      descriptionAr:
          'النطق بالنون الساكنة أو التنوين (أو الميم الشفوية) بحالة بين الإظهار والإدغام مع بقاء الغنّة.',
      color: Color(0xFF3E84D4),
      darkColor: Color(0xFF72C0FF),
      rules: ['ikhfaa', 'ikhfaa_shafawi'],
    ),
    WarshAhkamClass(
      id: 'idgham',
      labelAr: 'إدغام',
      descriptionAr:
          'إدخال حرف ساكن في متحرك بحيث يصيران حرفاً مشدداً (بغنّة أو بغير غنّة، شفوي، متجانسين، متقاربين).',
      color: Color(0xFF7B62D6),
      darkColor: Color(0xFFB39DFF),
      rules: [
        'idgham_bi_ghunnah',
        'idgham_bila_ghunnah',
        'idgham_shafawi',
        'idgham_mutajanisayn_kamil',
        'idgham_mutajanisayn_naqis',
        'idgham_mutaqaribayn',
      ],
    ),
    WarshAhkamClass(
      id: 'ghunnah',
      labelAr: 'غنة',
      descriptionAr:
          'صوت أغنّ يخرج من الخيشوم في النون والميم المشددتين بمقدار حركتين.',
      color: Color(0xFF239E96),
      darkColor: Color(0xFF5CE1D7),
      rules: ['ghunnah_mushaddadah'],
    ),
    WarshAhkamClass(
      id: 'madd',
      labelAr: 'مد',
      descriptionAr:
          'إطالة الصوت بحروف المد واللين في جميع مواضع المد بورش (المتصل، المنفصل، اللازم، البدل، العارض، الصلة، اللين).',
      color: Color(0xFFD48817),
      darkColor: Color(0xFFFFC14D),
      rules: [
        'madd_muttasil',
        'madd_munfasil',
        'madd_lazim',
        'madd_arid_lissukun',
        'madd_leen',
        'madd_silah',
        'madd_badal',
        'madd_mim_al_jam',
        'madd_leen_mahmuz',
        'madd_yaa_zawaid',
      ],
    ),
  ];

  static final Map<String, int> _ruleRank = _buildRuleRank();
  static final Map<String, WarshAhkamClass> _ruleClass = _buildRuleClass();

  static Map<String, int> _buildRuleRank() {
    final map = <String, int>{};
    for (var i = 0; i < ahkamClasses.length; i++) {
      for (final rule in ahkamClasses[i].rules) {
        map.putIfAbsent(rule, () => i);
      }
    }
    return map;
  }

  static Map<String, WarshAhkamClass> _buildRuleClass() {
    final map = <String, WarshAhkamClass>{};
    for (final c in ahkamClasses) {
      for (final rule in c.rules) {
        map[rule] = c;
      }
    }
    return map;
  }

  Future<void>? _initFuture;
  bool _initialized = false;
  final Map<int, String> _rawPageJson = {};
  final Map<int, WarshPage> _pageCache = {};
  final Map<int, List<QuranVerse>> _pageVersesCache = {};
  final Map<int, WarshSurahMeta> _surahs = {};
  final Map<String, int> _versePages = {};
  List<WarshWord> _bismillahWords = const [];

  bool get isInitialized => _initialized;
  List<WarshWord> get bismillahWords => _bismillahWords;

  /// يضمن فك ضغط فهرس الحزمة لمرة واحدة فقط (1.72MB).
  Future<void> ensureInitialized({Uint8List? overrideZipBytes}) {
    if (_initialized) return Future.value();
    return _initFuture ??= _loadArchive(overrideZipBytes: overrideZipBytes);
  }

  Future<void> _loadArchive({Uint8List? overrideZipBytes}) async {
    try {
      final bytes = overrideZipBytes ??
          (await rootBundle.load(_zipAssetPath)).buffer.asUint8List();
      final archive = ZipDecoder().decodeBytes(bytes);

      for (final file in archive) {
        if (!file.isFile) continue;
        final name = file.name;
        if (name == 'index.json') {
          final json = jsonDecode(utf8.decode(file.content as List<int>))
              as Map<String, dynamic>;
          final rawSurahs = (json['surahs'] as List?) ?? const [];
          for (final item in rawSurahs) {
            if (item is! Map) continue;
            final surah = item['surah'] as int?;
            final sp = item['startPage'] as int?;
            final ep = item['endPage'] as int?;
            final ac = item['ayahCount'] as int?;
            if (surah != null && sp != null && ep != null && ac != null) {
              _surahs[surah] = WarshSurahMeta(
                surah: surah,
                startPage: sp,
                endPage: ep,
                ayahCount: ac,
              );
            }
          }
          final rawVp = json['versePages'];
          if (rawVp is Map) {
            rawVp.forEach((k, v) {
              if (v is int) {
                _versePages[k.toString()] = v;
              }
            });
          }
        } else if (name == 'bismillah.json') {
          final json = jsonDecode(utf8.decode(file.content as List<int>))
              as Map<String, dynamic>;
          _bismillahWords = ((json['words'] as List?) ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(WarshWord.fromJson)
              .toList(growable: false);
        } else if (name.startsWith('pages/') && name.endsWith('.json')) {
          final numStr = name.substring('pages/'.length, name.length - 5);
          final pageNum = int.tryParse(numStr);
          if (pageNum != null) {
            _rawPageJson[pageNum] = utf8.decode(file.content as List<int>);
          }
        }
      }
      _initialized = true;
    } catch (e) {
      _initFuture = null;
      rethrow;
    }
  }

  /// إرجاع فوري متزامن إذا كانت الصفحة مفكوكة ومخزّنة في الذاكرة.
  WarshPage? getCachedPageSync(int pageNumber) {
    final safe = pageNumber.clamp(1, totalPages);
    final cached = _pageCache[safe];
    if (cached != null) return cached;
    final raw = _rawPageJson[safe];
    if (raw == null) return null;
    final decoded = WarshPage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _pageCache[safe] = decoded;
    return decoded;
  }

  Future<WarshPage> loadPage(int pageNumber) async {
    await ensureInitialized();
    final safe = pageNumber.clamp(1, totalPages);
    final existing = _pageCache[safe];
    if (existing != null) return existing;
    final raw = _rawPageJson[safe];
    if (raw == null) {
      throw StateError('Missing Warsh page $safe inside warsh_v30_604.zip');
    }
    final decoded = WarshPage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _pageCache[safe] = decoded;
    return decoded;
  }

  List<QuranVerse>? getCachedPageVersesSync(int pageNumber) {
    final safe = pageNumber.clamp(1, totalPages);
    final cached = _pageVersesCache[safe];
    if (cached != null) return cached;
    final page = getCachedPageSync(safe);
    if (page == null) return null;
    final verses = page.toQuranVerses();
    _pageVersesCache[safe] = verses;
    return verses;
  }

  Future<List<QuranVerse>> loadPageVerses(int pageNumber) async {
    final safe = pageNumber.clamp(1, totalPages);
    final existing = _pageVersesCache[safe];
    if (existing != null) return existing;
    final page = await loadPage(safe);
    final verses = page.toQuranVerses();
    _pageVersesCache[safe] = verses;
    return verses;
  }

  void preloadNeighbors(int pageNumber) {
    if (!_initialized) return;
    for (final p in [pageNumber - 1, pageNumber + 1]) {
      if (p >= 1 && p <= totalPages && !_pageCache.containsKey(p)) {
        getCachedPageSync(p);
      }
    }
  }

  WarshSurahMeta? surahMeta(int surahId) => _surahs[surahId];

  int ayahCountForSurah(int surahId) =>
      _surahs[surahId]?.ayahCount ?? QuranHafsMetadata.surahById(surahId).versesCount;

  int startPageForSurah(int surahId) =>
      _surahs[surahId]?.startPage ?? QuranHafsMetadata.surahById(surahId).startPage;

  int? pageForVerse(String verseKey) => _versePages[verseKey];

  int pageForSurahAndVerse(int surahId, int verseNumber) {
    return _versePages['$surahId:$verseNumber'] ?? startPageForSurah(surahId);
  }

  ({int chapterId, int verse}) startOfPage(int pageNumber) {
    final page = getCachedPageSync(pageNumber);
    if (page != null && page.verseKeys.isNotEmpty) {
      final parts = page.verseKeys.first.split(':');
      final ch = int.tryParse(parts[0]) ?? 1;
      final v = int.tryParse(parts[1]) ?? 1;
      return (chapterId: ch, verse: v);
    }
    return (chapterId: 1, verse: 1);
  }

  List<WarshSurahMeta> surahsStartingOnPage(int pageNumber) {
    return _surahs.values
        .where((s) => s.startPage == pageNumber)
        .toList(growable: false)
      ..sort((a, b) => a.surah.compareTo(b.surah));
  }

  /// يحمّل جميع آيات سورة كاملة برواية ورش (لعرض القائمة دون إنترنت).
  Future<List<QuranVerse>> loadChapterVerses(int chapterId) async {
    await ensureInitialized();
    final meta = _surahs[chapterId];
    if (meta == null) return const [];
    final out = <QuranVerse>[];
    for (var p = meta.startPage; p <= meta.endPage; p++) {
      final pageVerses = await loadPageVerses(p);
      out.addAll(pageVerses.where((v) => v.chapterId == chapterId));
    }
    return out;
  }

  /// يُرجع بيانات `QuranChapter` محدثة بعدد آيات رواية ورش الرسمي.
  QuranChapter chapterEntity(int surahId) {
    final hafs = QuranHafsMetadata.surahById(surahId);
    final count = ayahCountForSurah(surahId);
    return QuranChapter(
      id: hafs.id,
      nameArabic: hafs.nameAr,
      nameSimple: hafs.nameAr,
      nameComplex: hafs.nameAr,
      revelationPlace: hafs.isMeccan ? 'makkah' : 'madinah',
      revelationOrder: hafs.id,
      versesCount: count,
      chapterOrder: hafs.id,
      bismillahPre: hafs.id != 1 && hafs.id != 9,
    );
  }

  /// يحسب الجزء والحزب والربع الدقيق لرواية ورش من `WarshDivisionsMetadata`
  /// (المصدر الموثّق: `quran-center/quran-meta` — 30 جزءاً، 60 حزباً، 240 ربعاً/نصفاً).
  static ({int juz, int hizb, int rubGlobal}) divisionsForPage(int pageNumber) =>
      WarshDivisionsMetadata.divisionsForPage(pageNumber);

  /// Port fidèle de `rnWordSegments` (`open-quran-view/src/core/word-tajweed.ts`)
  /// مع الحفاظ على الحركات ملتصقة بحرفها الأساسي ووصل الحروف الملوّنة بـ `ZWJ`.
  static List<({String text, Color? color})> segmentWord({
    required WarshWord word,
    required bool isDarkPage,
  }) {
    final runes = word.text.runes.toList(growable: false);
    if (runes.isEmpty || word.tajweed.isEmpty) {
      return [(text: word.text, color: null)];
    }

    final owners = List<String?>.filled(runes.length, null);
    final ranks = List<int>.filled(runes.length, 9999);
    final ungrouped = ahkamClasses.length;

    for (final range in word.tajweed) {
      final rank = _ruleRank[range.rule] ?? ungrouped;
      final start = range.start.clamp(0, runes.length);
      final end = range.end.clamp(0, runes.length);
      for (var i = start; i < end; i++) {
        if (rank <= ranks[i]) {
          owners[i] = range.rule;
          ranks[i] = rank;
        }
      }
    }

    final clusters = <_CharCluster>[];
    for (var i = 0; i < runes.length; i++) {
      final cp = runes[i];
      if (_isArabicMark(cp) && clusters.isNotEmpty) {
        final cur = clusters.last;
        cur.end = i + 1;
        final owner = owners[i];
        if (owner != null && (cur.rule == null || ranks[i] < cur.rank)) {
          cur.rule = owner;
          cur.rank = ranks[i];
        }
      } else {
        clusters.add(
          _CharCluster(
            start: i,
            end: i + 1,
            baseCp: cp,
            rule: owners[i],
            rank: ranks[i],
          ),
        );
      }
    }

    for (var i = 0; i < clusters.length - 1; i++) {
      final a = clusters[i];
      final b = clusters[i + 1];
      if (a.baseCp == 0x0644 && _isAlif(b.baseCp) && a.rule != b.rule) {
        final winner = a.rule == null
            ? b
            : b.rule == null
                ? a
                : (b.rank < a.rank ? b : a);
        a.rule = winner.rule;
        a.rank = winner.rank;
        b.rule = winner.rule;
        b.rank = winner.rank;
      }
    }

    final raw = <({
      StringBuffer buf,
      String? rule,
      Color? color,
      int firstCp,
      int lastCp,
    })>[];
    for (final c in clusters) {
      final slice = String.fromCharCodes(runes.sublist(c.start, c.end));
      final colorClass = c.rule != null ? _ruleClass[c.rule!] : null;
      final color = colorClass == null
          ? null
          : (isDarkPage ? colorClass.darkColor : colorClass.color);

      if (raw.isNotEmpty && raw.last.color == color) {
        final last = raw.removeLast();
        last.buf.write(slice);
        raw.add((
          buf: last.buf,
          rule: last.rule,
          color: last.color,
          firstCp: last.firstCp,
          lastCp: c.baseCp,
        ));
      } else {
        raw.add((
          buf: StringBuffer(slice),
          rule: c.rule,
          color: color,
          firstCp: c.baseCp,
          lastCp: c.baseCp,
        ));
      }
    }

    if (raw.length > 1) {
      const zwj = '\u200D';
      final strings = raw.map((e) => e.buf.toString()).toList();
      for (var i = 0; i < raw.length - 1; i++) {
        if (_isDualJoining(raw[i].lastCp) &&
            (_isDualJoining(raw[i + 1].firstCp) ||
                _isRightJoining(raw[i + 1].firstCp))) {
          strings[i] = '${strings[i]}$zwj';
          strings[i + 1] = '$zwj${strings[i + 1]}';
        }
      }
      return [
        for (var i = 0; i < raw.length; i++)
          (text: strings[i], color: raw[i].color),
      ];
    }

    return [for (final e in raw) (text: e.buf.toString(), color: e.color)];
  }

  static bool _isArabicMark(int cp) {
    return (cp >= 0x0610 && cp <= 0x061A) ||
        (cp >= 0x064B && cp <= 0x065F) ||
        cp == 0x0670 ||
        (cp >= 0x06D6 && cp <= 0x06DC) ||
        (cp >= 0x06DF && cp <= 0x06E4) ||
        (cp >= 0x06E7 && cp <= 0x06E8) ||
        (cp >= 0x06EA && cp <= 0x06ED) ||
        (cp >= 0x08D3 && cp <= 0x08FF);
  }

  static final Set<int> _dualJoining =
      'ئبتثجحخسشصضطظعغفقكلمنهىيـٮٯپچکگی'.runes.toSet();
  static final Set<int> _rightJoining =
      'اأإآٱةدذرزوؤےٲٳٵۀۃۓ'.runes.toSet();
  static final Set<int> _alifChars = 'اأإآٱ'.runes.toSet();

  static bool _isDualJoining(int cp) => _dualJoining.contains(cp);

  static bool _isRightJoining(int cp) =>
      _rightJoining.contains(cp) || (cp >= 0x0870 && cp <= 0x088E);

  static bool _isAlif(int cp) => _alifChars.contains(cp);
}
