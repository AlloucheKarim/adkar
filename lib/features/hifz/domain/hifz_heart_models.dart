import 'package:flutter/material.dart';

import '../data/quran_hafs_metadata.dart';

/// نمط تلوين القلب القرآني.
enum HeartColorMode {
  unified,
  multi;

  String get labelAr => switch (this) {
        HeartColorMode.unified => 'لون موحّد',
        HeartColorMode.multi => 'ألوان متنوّعة',
      };
}

/// لون واحد من لوحة الألوان الناعمة المخصّصة للقلب.
class HeartPaletteColor {
  final String hex;
  final String labelAr;
  final Color color;

  const HeartPaletteColor({
    required this.hex,
    required this.labelAr,
    required this.color,
  });

  static const String defaultHex = '#F2C6D0';

  static const List<HeartPaletteColor> presets = [
    HeartPaletteColor(
      hex: '#F2C6D0',
      labelAr: 'وردي بودري',
      color: Color(0xFFF2C6D0),
    ),
    HeartPaletteColor(
      hex: '#D99AA8',
      labelAr: 'وردي عتيق',
      color: Color(0xFFD99AA8),
    ),
    HeartPaletteColor(
      hex: '#D7B574',
      labelAr: 'ذهبي شامبانيا',
      color: Color(0xFFD7B574),
    ),
    HeartPaletteColor(
      hex: '#A8B9A2',
      labelAr: 'أخضر مريمي',
      color: Color(0xFFA8B9A2),
    ),
    HeartPaletteColor(
      hex: '#D8CCE6',
      labelAr: 'لافندر ناعم',
      color: Color(0xFFD8CCE6),
    ),
    HeartPaletteColor(
      hex: '#BED9E5',
      labelAr: 'أزرق باستيل',
      color: Color(0xFFBED9E5),
    ),
    HeartPaletteColor(
      hex: '#F3C5A8',
      labelAr: 'خوخي دافئ',
      color: Color(0xFFF3C5A8),
    ),
  ];

  static Color parseHex(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final val = int.tryParse('FF$cleaned', radix: 16);
      if (val != null) return Color(val);
    } else if (cleaned.length == 8) {
      final val = int.tryParse(cleaned, radix: 16);
      if (val != null) return Color(val);
    }
    return const Color(0xFFF2C6D0);
  }
}

/// حالة سورة واحدة داخل قلب الحفظ (منفصلة تمامًا عن خطط الحفظ اليومية).
class HeartSurahRecord {
  final int surahNumber;
  final bool isMemorized;
  final String colorHex;
  final DateTime? memorizedAt;
  final DateTime updatedAt;

  const HeartSurahRecord({
    required this.surahNumber,
    required this.isMemorized,
    required this.colorHex,
    this.memorizedAt,
    required this.updatedAt,
  });

  Color get color => HeartPaletteColor.parseHex(colorHex);

  HeartSurahRecord copyWith({
    bool? isMemorized,
    String? colorHex,
    DateTime? memorizedAt,
    bool clearMemorizedAt = false,
    DateTime? updatedAt,
  }) {
    return HeartSurahRecord(
      surahNumber: surahNumber,
      isMemorized: isMemorized ?? this.isMemorized,
      colorHex: colorHex ?? this.colorHex,
      memorizedAt:
          clearMemorizedAt ? null : (memorizedAt ?? this.memorizedAt),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// بيانات هندسة وتسمية سورة داخل القلب التشريحي.
class HeartSurahGeometry {
  final int surahNumber;
  final String svgId;
  final String region;
  final String pathData;
  final Path path;
  final double labelX;
  final double labelY;
  final double fontSize;
  final double rotationDeg;
  final double width;
  final double height;
  final double innerRadius;

  const HeartSurahGeometry({
    required this.surahNumber,
    required this.svgId,
    required this.region,
    required this.pathData,
    required this.path,
    required this.labelX,
    required this.labelY,
    required this.fontSize,
    required this.rotationDeg,
    required this.width,
    required this.height,
    required this.innerRadius,
  });

  SurahMetaInfo get meta => QuranHafsMetadata.surahs[surahNumber - 1];
}

/// جميع البيانات الهندسية والزخرفية للقلب التشريحي.
class HeartLayoutData {
  final double viewBoxWidth;
  final double viewBoxHeight;
  final Path pulmonaryLumenPath;
  final List<Path> pulmonaryVeinPaths;
  final List<HeartSurahGeometry> surahs;

  const HeartLayoutData({
    required this.viewBoxWidth,
    required this.viewBoxHeight,
    required this.pulmonaryLumenPath,
    required this.pulmonaryVeinPaths,
    required this.surahs,
  });

  HeartSurahGeometry? byNumber(int surahNumber) {
    if (surahNumber < 1 || surahNumber > surahs.length) return null;
    final candidate = surahs[surahNumber - 1];
    if (candidate.surahNumber == surahNumber) return candidate;
    for (final s in surahs) {
      if (s.surahNumber == surahNumber) return s;
    }
    return null;
  }
}

/// الحالة الكاملة لوحدة « قلبي ».
class HifzHeartState {
  final Map<int, HeartSurahRecord> records;
  final HeartColorMode colorMode;
  final String activeColorHex;
  final bool hasCelebrated114;
  final bool loaded;

  const HifzHeartState({
    this.records = const {},
    this.colorMode = HeartColorMode.unified,
    this.activeColorHex = HeartPaletteColor.defaultHex,
    this.hasCelebrated114 = false,
    this.loaded = false,
  });

  int get memorizedCount =>
      records.values.where((r) => r.isMemorized).length;

  int get remainingCount => (114 - memorizedCount).clamp(0, 114);

  /// نسبة السور المحفوظة = عدد السور المحفوظة / 114.
  double get memorizedSurahsRatio => (memorizedCount / 114.0).clamp(0.0, 1.0);

  int get memorizedSurahsPercent => (memorizedSurahsRatio * 100).round();

  bool isMemorized(int surahNumber) =>
      records[surahNumber]?.isMemorized == true;

  Color displayColorFor(int surahNumber) {
    final rec = records[surahNumber];
    if (rec == null || !rec.isMemorized) {
      return const Color(0xFFFFFDF8);
    }
    if (colorMode == HeartColorMode.unified) {
      return HeartPaletteColor.parseHex(activeColorHex);
    }
    return rec.color;
  }

  HeartSurahRecord? recordFor(int surahNumber) => records[surahNumber];

  HifzHeartState copyWith({
    Map<int, HeartSurahRecord>? records,
    HeartColorMode? colorMode,
    String? activeColorHex,
    bool? hasCelebrated114,
    bool? loaded,
  }) {
    return HifzHeartState(
      records: records ?? this.records,
      colorMode: colorMode ?? this.colorMode,
      activeColorHex: activeColorHex ?? this.activeColorHex,
      hasCelebrated114: hasCelebrated114 ?? this.hasCelebrated114,
      loaded: loaded ?? this.loaded,
    );
  }
}

/// إرجاع أرقام السور الواقعة بالكامل داخل جزءٍ معيّن (1..30).
List<int> completeSurahsInJuz(int juzNumber) {
  if (juzNumber < 1 || juzNumber > 30) return const [];
  final startRef = QuranHafsMetadata.juzStarts[juzNumber - 1];
  final startGlobal = QuranHafsMetadata.toGlobalAyahId(
    startRef.chapterId,
    startRef.verse,
  );
  final int endGlobal;
  if (juzNumber == 30) {
    endGlobal = QuranHafsMetadata.totalAyahs;
  } else {
    final nextRef = QuranHafsMetadata.juzStarts[juzNumber];
    endGlobal =
        QuranHafsMetadata.toGlobalAyahId(nextRef.chapterId, nextRef.verse) - 1;
  }
  final out = <int>[];
  for (final s in QuranHafsMetadata.surahs) {
    final lastGlobal = s.firstGlobalAyah + s.versesCount - 1;
    if (s.firstGlobalAyah >= startGlobal && lastGlobal <= endGlobal) {
      out.add(s.id);
    }
  }
  return out;
}

/// تحويل رقم إلى أرقام عربية مشرقية لطيفة عند الحاجة.
String toArabicDigits(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  final s = value.toString();
  final buf = StringBuffer();
  for (final ch in s.codeUnits) {
    if (ch >= 48 && ch <= 57) {
      buf.write(digits[ch - 48]);
    } else {
      buf.writeCharCode(ch);
    }
  }
  return buf.toString();
}
