import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/quran_api_client.dart';
import 'qcf_font_cache_stub.dart'
    if (dart.library.io) 'qcf_font_cache_io.dart';

/// كلمة واحدة من تخطيط مصحف المدينة الرسمي (15 سطراً) — `mushaf=2` (`QCF V1`).
class QcfWordGlyph {
  final String verseKey;
  final int position;
  final int lineNumber;
  final String codeV2; // يحمل رمز غليف QCF (`code_v1` مع `mushaf=2`)
  final String? tajweedText; // نص الكلمة مع وسوم `text_uthmani_tajweed` الرسمية
  final bool isEnd;

  const QcfWordGlyph({
    required this.verseKey,
    required this.position,
    required this.lineNumber,
    required this.codeV2,
    this.tajweedText,
    required this.isEnd,
  });

  Map<String, dynamic> toJson() => {
        'v': verseKey,
        'p': position,
        'l': lineNumber,
        'c': codeV2,
        if (tajweedText != null && tajweedText!.isNotEmpty) 't': tajweedText,
        'e': isEnd ? 1 : 0,
      };

  factory QcfWordGlyph.fromJson(Map<String, dynamic> json) => QcfWordGlyph(
        verseKey: json['v'] as String? ?? '',
        position: (json['p'] as num?)?.toInt() ?? 0,
        lineNumber: (json['l'] as num?)?.toInt() ?? 1,
        codeV2: json['c'] as String? ?? '',
        tajweedText: json['t'] as String?,
        isEnd: json['e'] == 1 || json['e'] == true,
      );
}

class QcfMushafLine {
  final int lineNumber;
  final List<QcfWordGlyph> words;

  const QcfMushafLine({required this.lineNumber, required this.words});
}

class QcfPageLayout {
  final int pageNumber;
  final List<QcfMushafLine> lines;
  final String fontFamily;
  final bool isTajweedFont;
  final bool usesQcfFont;
  final bool isDark;

  const QcfPageLayout({
    required this.pageNumber,
    required this.lines,
    required this.fontFamily,
    required this.isTajweedFont,
    this.usesQcfFont = true,
    this.isDark = false,
  });
}

/// خدمة تحميل وتخزين تخطيط المصحف الرسمي (15 سطراً) وخطوط QCF لكل صفحة.
///
/// - تجلب الإحداثيات (`code_v2`, `line_number`, `page_number`) من proxy Quran Foundation v4.
/// - تحمّل ملف الخط الرسمي من CDN Quran Foundation (`verses.quran.foundation`):
///   - `v4/colrv1/ttf/p{N}.ttf` للتجويد الملوّن الأصلي (مصحف المدينة الكلاسيكي COLRv0/CPAL).
///   - `v2/ttf/p{N}.ttf` للخط العثماني القياسي (يتقبّل أي لون ليلاً أو نهاراً).
/// - في الوضع الليلي، يُبدَّل مؤشر لوحة `CPAL` (0 ↔ 1) في نسخة مؤقتة من بايتات الخط
///   دون المساس بالملف المحفوظ على القرص.
/// - تحفظ الخطوط دائماً على القرص في Android و iOS وتخزّن التخطيط في SharedPreferences
///   لعمل أسرع بدون إنترنت عند إعادة فتح الصفحة.
class QcfPageService {
  QcfPageService._();
  static final QcfPageService instance = QcfPageService._();

  static const String _kLayoutPrefPrefix = 'qcf_layout_v4_p';
  static const String _cdnBase =
      'https://verses.quran.foundation/fonts/quran/hafs';

  final Dio _fontDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.bytes,
    ),
  );

  final Map<int, List<QcfMushafLine>> _layoutMemCache = {};
  final Set<String> _loadedFontFamilies = {};
  final Map<String, Future<bool>> _inFlightFonts = {};
  final Map<int, Future<List<QcfMushafLine>?>> _inFlightLayouts = {};

  String _fontVariant(bool useTajweedFont) =>
      useTajweedFont ? 'v4_tajweed' : 'v2';

  String _fontFamilyFor({
    required int pageNumber,
    required bool useTajweedFont,
    required bool isDark,
  }) {
    if (useTajweedFont) {
      return 'qcf_v4_tajweed_${isDark ? 'dark' : 'light'}_p$pageNumber';
    }
    return 'qcf_v2_p$pageNumber';
  }

  /// قراءة فورية متزامنة للصفحة إن كان تخطيطها وخطّها محمّلين بالفعل في الذاكرة
  /// لمنع أي وميض أو تغيير مرئي للخط عند فتح أو تقليب الصفحات.
  QcfPageLayout? getCachedPageSync({
    required int pageNumber,
    required bool useTajweedFont,
    bool isDark = false,
  }) {
    if (pageNumber < 1 || pageNumber > 604) return null;
    final lines = _layoutMemCache[pageNumber];
    if (lines == null || lines.isEmpty) return null;
    final fontFamily = _fontFamilyFor(
      pageNumber: pageNumber,
      useTajweedFont: useTajweedFont,
      isDark: isDark,
    );
    if (!_loadedFontFamilies.contains(fontFamily)) {
      return null;
    }
    return QcfPageLayout(
      pageNumber: pageNumber,
      lines: lines,
      fontFamily: fontFamily,
      isTajweedFont: useTajweedFont,
      usesQcfFont: true,
      isDark: useTajweedFont && isDark,
    );
  }

  /// يجلب الصفحة الكاملة مع تحميل خط QCF الرسمي (`v4` للتجويد أو `v2` للقياسي) في `FontLoader`.
  /// إذا تعذّر تحميل خط `v4` (مثلاً دون إنترنت قبل التخزين)، يعود بهدوء إلى خط `UthmanicHafs`
  /// مع وسوم `text_uthmani_tajweed` حتى تبقى الصفحة قابلة للقراءة دائماً.
  Future<QcfPageLayout?> loadPage({
    required QuranApiClient apiClient,
    required int pageNumber,
    required bool useTajweedFont,
    bool isDark = false,
  }) async {
    if (pageNumber < 1 || pageNumber > 604) return null;

    final variant = _fontVariant(useTajweedFont);
    final fontFamily = _fontFamilyFor(
      pageNumber: pageNumber,
      useTajweedFont: useTajweedFont,
      isDark: isDark,
    );

    final results = await Future.wait<Object?>([
      _getLayout(apiClient, pageNumber),
      _ensureFontLoaded(
        variant: variant,
        pageNumber: pageNumber,
        fontFamily: fontFamily,
        isDark: useTajweedFont && isDark,
      ),
    ]);

    final lines = results[0] as List<QcfMushafLine>?;
    final fontOk = results[1] as bool? ?? false;

    if (lines == null || lines.isEmpty) {
      return null;
    }

    if (!fontOk) {
      if (useTajweedFont) {
        return QcfPageLayout(
          pageNumber: pageNumber,
          lines: lines,
          fontFamily: fontFamily,
          isTajweedFont: true,
          usesQcfFont: false,
          isDark: isDark,
        );
      }
      return null;
    }

    return QcfPageLayout(
      pageNumber: pageNumber,
      lines: lines,
      fontFamily: fontFamily,
      isTajweedFont: useTajweedFont,
      usesQcfFont: true,
      isDark: useTajweedFont && isDark,
    );
  }

  /// تحميل مسبق صامت للصفحات المجاورة لتصفّح فوري وسلس.
  void preloadNeighbors({
    required QuranApiClient apiClient,
    required int currentPage,
    required bool useTajweedFont,
    bool isDark = false,
  }) {
    for (final neighbor in [currentPage - 1, currentPage + 1]) {
      if (neighbor >= 1 && neighbor <= 604) {
        loadPage(
          apiClient: apiClient,
          pageNumber: neighbor,
          useTajweedFont: useTajweedFont,
          isDark: isDark,
        ).ignore();
      }
    }
  }

  /// تنزيل حزمة صفحات QCF (التخطيط + ملفات الخط) مع تقدّم قابل للإلغاء.
  Future<({int succeeded, int total, bool cancelled})> downloadPageRange({
    required QuranApiClient apiClient,
    required int startPage,
    required int endPage,
    required bool useTajweedFont,
    bool isDark = false,
    required void Function(int done, int total, int succeeded) onProgress,
    bool Function()? isCancelled,
  }) async {
    final safeStart = startPage.clamp(1, 604);
    final safeEnd = endPage.clamp(safeStart, 604);
    final total = safeEnd - safeStart + 1;
    var done = 0;
    var succeeded = 0;

    for (var page = safeStart; page <= safeEnd; page++) {
      if (isCancelled?.call() == true) {
        return (succeeded: succeeded, total: total, cancelled: true);
      }
      final layout = await loadPage(
        apiClient: apiClient,
        pageNumber: page,
        useTajweedFont: useTajweedFont,
        isDark: isDark,
      );
      done++;
      if (layout != null && layout.usesQcfFont) succeeded++;
      onProgress(done, total, succeeded);
    }

    return (succeeded: succeeded, total: total, cancelled: false);
  }

  /// نطاق الصفحات القانوني لكل جزء (1..30) في مصحف المدينة (604 صفحة).
  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  static ({int startPage, int endPage}) pageRangeForJuz(int juz) {
    final safe = juz.clamp(1, 30);
    final start = juzStartPages[safe - 1];
    final end = safe == 30 ? 604 : (juzStartPages[safe] - 1);
    return (startPage: start, endPage: end);
  }

  Future<List<QcfMushafLine>?> _getLayout(
    QuranApiClient apiClient,
    int pageNumber,
  ) {
    final mem = _layoutMemCache[pageNumber];
    if (mem != null) return Future.value(mem);
    final pending = _inFlightLayouts[pageNumber];
    if (pending != null) return pending;

    final future = _fetchOrReadLayout(apiClient, pageNumber);
    _inFlightLayouts[pageNumber] = future;
    future.whenComplete(() => _inFlightLayouts.remove(pageNumber));
    return future;
  }

  Future<List<QcfMushafLine>?> _fetchOrReadLayout(
    QuranApiClient apiClient,
    int pageNumber,
  ) async {
    // 1. فحص الكاش المحلي أولاً (سريع ويعمل بلا إنترنت)
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString('$_kLayoutPrefPrefix$pageNumber');
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final decoded = jsonDecode(cachedStr) as List<dynamic>;
        final words = decoded
            .whereType<Map>()
            .map((e) => QcfWordGlyph.fromJson(Map<String, dynamic>.from(e)))
            .where((w) => w.codeV2.isNotEmpty)
            .toList(growable: false);
        if (words.isNotEmpty) {
          final grouped = _groupIntoLines(words);
          _layoutMemCache[pageNumber] = grouped;
          return grouped;
        }
      }
    } catch (e) {
      debugPrint('QCF layout cache read error p$pageNumber: $e');
    }

    // 2. جلب الإحداثيات الرسمية من proxy Quran Foundation v4
    if (!apiClient.isConfigured) return null;
    try {
      final json = await apiClient.getJson(
        '/verses/by_page/$pageNumber',
        queryParameters: {
          'words': 'true',
          'word_fields':
              'code_v2,code_v1,text_uthmani_tajweed,line_number,page_number,char_type_name,position',
          'per_page': 50,
        },
      );
      final verses = json['verses'];
      if (verses is! List) return null;

      final words = <QcfWordGlyph>[];
      for (final rawVerse in verses) {
        if (rawVerse is! Map) continue;
        final verseKey = rawVerse['verse_key']?.toString() ?? '';
        final rawWords = rawVerse['words'];
        if (rawWords is! List) continue;
        for (final rawWord in rawWords) {
          if (rawWord is! Map) continue;
          final codeV2 = rawWord['code_v2']?.toString() ??
              rawWord['code_v1']?.toString() ??
              '';
          final tajweedText = rawWord['text_uthmani_tajweed']?.toString();
          if (codeV2.isEmpty && (tajweedText == null || tajweedText.isEmpty)) {
            continue;
          }
          final lineNumber = (rawWord['line_number'] as num?)?.toInt() ?? 1;
          final position = (rawWord['position'] as num?)?.toInt() ?? 0;
          final charType = rawWord['char_type_name']?.toString() ?? 'word';
          words.add(
            QcfWordGlyph(
              verseKey: verseKey,
              position: position,
              lineNumber: lineNumber,
              codeV2: codeV2,
              tajweedText: tajweedText,
              isEnd: charType == 'end',
            ),
          );
        }
      }

      if (words.isEmpty) return null;
      final grouped = _groupIntoLines(words);
      _layoutMemCache[pageNumber] = grouped;

      // حفظ الكاش المحلي دون حجب العرض
      SharedPreferences.getInstance().then((prefs) {
        final encoded = jsonEncode(words.map((w) => w.toJson()).toList());
        prefs.setString('$_kLayoutPrefPrefix$pageNumber', encoded);
      }).ignore();

      return grouped;
    } catch (e) {
      debugPrint('QCF layout fetch failed p$pageNumber: $e');
      return null;
    }
  }

  List<QcfMushafLine> _groupIntoLines(List<QcfWordGlyph> words) {
    final map = <int, List<QcfWordGlyph>>{};
    for (final w in words) {
      map.putIfAbsent(w.lineNumber, () => []).add(w);
    }
    int compareWords(QcfWordGlyph a, QcfWordGlyph b) {
      final ap = a.verseKey.split(':');
      final bp = b.verseKey.split(':');
      final ac = ap.isNotEmpty ? (int.tryParse(ap[0]) ?? 0) : 0;
      final bc = bp.isNotEmpty ? (int.tryParse(bp[0]) ?? 0) : 0;
      if (ac != bc) return ac.compareTo(bc);
      final av = ap.length > 1 ? (int.tryParse(ap[1]) ?? 0) : 0;
      final bv = bp.length > 1 ? (int.tryParse(bp[1]) ?? 0) : 0;
      if (av != bv) return av.compareTo(bv);
      return a.position.compareTo(b.position);
    }

    final keys = map.keys.toList()..sort();
    return keys
        .map(
          (k) => QcfMushafLine(
            lineNumber: k,
            words: [...map[k]!]..sort(compareWords),
          ),
        )
        .toList(growable: false);
  }

  Future<bool> _ensureFontLoaded({
    required String variant,
    required int pageNumber,
    required String fontFamily,
    required bool isDark,
  }) {
    if (_loadedFontFamilies.contains(fontFamily)) {
      return Future.value(true);
    }
    final pending = _inFlightFonts[fontFamily];
    if (pending != null) return pending;

    final future = _downloadAndRegisterFont(
      variant: variant,
      pageNumber: pageNumber,
      fontFamily: fontFamily,
      isDark: isDark,
    );
    _inFlightFonts[fontFamily] = future;
    future.whenComplete(() => _inFlightFonts.remove(fontFamily));
    return future;
  }

  Future<bool> _downloadAndRegisterFont({
    required String variant,
    required int pageNumber,
    required String fontFamily,
    required bool isDark,
  }) async {
    try {
      Uint8List? bytes = await readCachedQcfFont(variant, pageNumber);
      if (bytes == null) {
        final url = variant == 'v1'
            ? '$_cdnBase/v1/ttf/p$pageNumber.ttf'
            : (variant == 'v4_tajweed'
                ? '$_cdnBase/v4/colrv1/ttf/p$pageNumber.ttf'
                : '$_cdnBase/v2/ttf/p$pageNumber.ttf');
        final response = await _fontDio.get<List<int>>(url);
        final data = response.data;
        if (data == null || data.length < 1000) return false;
        bytes = Uint8List.fromList(data);
        writeCachedQcfFont(variant, pageNumber, bytes).ignore();
      }

      final fontBytes =
          (variant == 'v4_tajweed' && isDark) ? _patchCpalForDarkMode(bytes) : bytes;
      final loader = FontLoader(fontFamily);
      loader.addFont(Future.value(ByteData.sublistView(fontBytes)));
      await loader.load();
      _loadedFontFamilies.add(fontFamily);
      return true;
    } catch (e) {
      debugPrint('QCF font load failed ($fontFamily): $e');
      return false;
    }
  }

  /// يُبدّل لوحة الألوان الافتراضية `CPAL[0]` (النهارية) مع `CPAL[1]` (الليلية)
  /// داخل نسخة في الذاكرة من خط QCF v4 (COLRv0/CPAL v0) ليبقى الحبر الأساسي أبيض
  /// ناصعاً وألوان التجويد مشرقة في الوضع الليلي على جميع المنصات.
  Uint8List _patchCpalForDarkMode(Uint8List original) {
    if (original.length < 12) return original;
    final copy = Uint8List.fromList(original);
    final data = ByteData.sublistView(copy);
    final numTables = data.getUint16(4, Endian.big);
    int? cpalOffset;
    int? cpalLength;

    for (var i = 0; i < numTables; i++) {
      final entryOffset = 12 + i * 16;
      if (entryOffset + 16 > copy.length) break;
      final isCpal = copy[entryOffset] == 0x43 && // C
          copy[entryOffset + 1] == 0x50 && // P
          copy[entryOffset + 2] == 0x41 && // A
          copy[entryOffset + 3] == 0x4C; // L
      if (isCpal) {
        cpalOffset = data.getUint32(entryOffset + 8, Endian.big);
        cpalLength = data.getUint32(entryOffset + 12, Endian.big);
        break;
      }
    }

    if (cpalOffset == null ||
        cpalLength == null ||
        cpalOffset + 16 > copy.length ||
        cpalLength < 16) {
      return original;
    }

    final version = data.getUint16(cpalOffset, Endian.big);
    final numPalettes = data.getUint16(cpalOffset + 4, Endian.big);
    if (version != 0 || numPalettes < 2) {
      return original;
    }

    final idx0Offset = cpalOffset + 12;
    final idx1Offset = cpalOffset + 14;
    final idx0 = data.getUint16(idx0Offset, Endian.big);
    final idx1 = data.getUint16(idx1Offset, Endian.big);
    data.setUint16(idx0Offset, idx1, Endian.big);
    data.setUint16(idx1Offset, idx0, Endian.big);
    return copy;
  }
}
