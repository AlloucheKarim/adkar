import 'package:flutter/material.dart';

/// لون حريري واحد من لوحة ألوان فواصل المصحف.
class RibbonColorPreset {
  final String hex;
  final String labelAr;
  final Color color;

  const RibbonColorPreset({
    required this.hex,
    required this.labelAr,
    required this.color,
  });

  static const String defaultHex = '#D5A0AE';

  static const List<RibbonColorPreset> presets = [
    RibbonColorPreset(
      hex: '#D5A0AE',
      labelAr: 'وردي حريري',
      color: Color(0xFFD5A0AE),
    ),
    RibbonColorPreset(
      hex: '#B56E7C',
      labelAr: 'وردي عتيق',
      color: Color(0xFFB56E7C),
    ),
    RibbonColorPreset(
      hex: '#C8A05E',
      labelAr: 'ذهبي شامبانيا',
      color: Color(0xFFC8A05E),
    ),
    RibbonColorPreset(
      hex: '#8FA68B',
      labelAr: 'أخضر مريمي',
      color: Color(0xFF8FA68B),
    ),
    RibbonColorPreset(
      hex: '#A794BE',
      labelAr: 'لافندر مخملي',
      color: Color(0xFFA794BE),
    ),
    RibbonColorPreset(
      hex: '#7EA5BA',
      labelAr: 'أزرق سماوي هادئ',
      color: Color(0xFF7EA5BA),
    ),
    RibbonColorPreset(
      hex: '#D99B79',
      labelAr: 'خوخي دافئ',
      color: Color(0xFFD99B79),
    ),
  ];

  static Color parseHex(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final v = int.tryParse('FF$cleaned', radix: 16);
      if (v != null) return Color(v);
    } else if (cleaned.length == 8) {
      final v = int.tryParse(cleaned, radix: 16);
      if (v != null) return Color(v);
    }
    return const Color(0xFFD5A0AE);
  }

  /// درجة أغمق للتدرج الحريري.
  static Color darker(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - 0.14).clamp(0.08, 0.92)).toColor();
  }

  /// درجة أفتح لمعان الساتان.
  static Color lighter(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + 0.16).clamp(0.15, 0.97)).toColor();
  }
}

/// شريط فاصل حريري ملون ومسمّى داخل المصحف (مثل: قراءة يومية، حفظ، تدبّر).
class MushafRibbonBookmark {
  final String id;
  final String name;
  final String colorHex;
  final int? pageNumber;
  final int? chapterId;
  final String? verseKey;
  final String? note;
  final DateTime updatedAt;

  const MushafRibbonBookmark({
    required this.id,
    required this.name,
    required this.colorHex,
    this.pageNumber,
    this.chapterId,
    this.verseKey,
    this.note,
    required this.updatedAt,
  });

  bool get isPlaced => pageNumber != null && pageNumber! >= 1 && pageNumber! <= 604;

  Color get color => RibbonColorPreset.parseHex(colorHex);

  MushafRibbonBookmark copyWith({
    String? name,
    String? colorHex,
    int? pageNumber,
    int? chapterId,
    String? verseKey,
    String? note,
    bool clearPlacement = false,
    bool clearNote = false,
    bool clearVerseKey = false,
    DateTime? updatedAt,
  }) {
    return MushafRibbonBookmark(
      id: id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      pageNumber: clearPlacement ? null : (pageNumber ?? this.pageNumber),
      chapterId: clearPlacement ? null : (chapterId ?? this.chapterId),
      verseKey: (clearPlacement || clearVerseKey)
          ? null
          : (verseKey ?? this.verseKey),
      note: clearNote ? null : (note ?? this.note),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorHex': colorHex,
        'pageNumber': pageNumber,
        'chapterId': chapterId,
        'verseKey': verseKey,
        'note': note,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MushafRibbonBookmark.fromJson(Map<String, dynamic> json) {
    return MushafRibbonBookmark(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'فاصل',
      colorHex: json['colorHex']?.toString() ?? RibbonColorPreset.defaultHex,
      pageNumber: (json['pageNumber'] as num?)?.toInt(),
      chapterId: (json['chapterId'] as num?)?.toInt(),
      verseKey: json['verseKey']?.toString(),
      note: json['note']?.toString(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  /// شرائط افتراضية لطيفة جاهزة للاستخدام عند أول فتح.
  static List<MushafRibbonBookmark> defaults() {
    final now = DateTime.now();
    return [
      MushafRibbonBookmark(
        id: 'ribbon_daily',
        name: 'قراءة يومية',
        colorHex: '#D5A0AE',
        updatedAt: now,
      ),
      MushafRibbonBookmark(
        id: 'ribbon_hifz',
        name: 'حفظ',
        colorHex: '#C8A05E',
        updatedAt: now,
      ),
      MushafRibbonBookmark(
        id: 'ribbon_tadabbur',
        name: 'تدبّر',
        colorHex: '#8FA68B',
        updatedAt: now,
      ),
    ];
  }
}

class MushafRibbonBookmarksState {
  final List<MushafRibbonBookmark> ribbons;
  final bool loaded;

  const MushafRibbonBookmarksState({
    this.ribbons = const [],
    this.loaded = false,
  });

  List<MushafRibbonBookmark> ribbonsForPage(int pageNumber) =>
      ribbons.where((r) => r.pageNumber == pageNumber).toList(growable: false);

  List<MushafRibbonBookmark> get placedRibbons =>
      ribbons.where((r) => r.isPlaced).toList(growable: false);
}
