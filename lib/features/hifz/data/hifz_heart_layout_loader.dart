import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';

import '../domain/hifz_heart_models.dart';

/// قارئ ومحلّل خفيف لملف `assets/data/quran/hifz_heart_layout.json`
/// دون الحاجة لأي مكتبة XML خارجية (يحوّل أوامر `M`, `L`, `C`, `Z` مباشرةً إلى `Path`).
class HifzHeartLayoutLoader {
  static const String assetPath = 'assets/data/quran/hifz_heart_layout.json';
  static HeartLayoutData? _cache;

  static Future<HeartLayoutData> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString(assetPath);
    final data = parseJson(raw);
    _cache = data;
    return data;
  }

  static HeartLayoutData parseJson(String rawJson) {
    final map = jsonDecode(rawJson) as Map<String, dynamic>;
    final vw = (map['viewBoxWidth'] as num).toDouble();
    final vh = (map['viewBoxHeight'] as num).toDouble();
    final decor = map['decor'] as Map<String, dynamic>;
    final lumenPath = parseSvgPath(decor['lumen'] as String);
    final veinsRaw = (decor['veins'] as List).cast<String>();
    final veinPaths = veinsRaw.map(parseSvgPath).toList(growable: false);

    final surahsRaw = (map['surahs'] as List).cast<Map<String, dynamic>>();
    final surahs = surahsRaw.map((item) {
      final pathData = item['pathData'] as String;
      return HeartSurahGeometry(
        surahNumber: (item['surahNumber'] as num).toInt(),
        svgId: item['svgId'] as String,
        region: item['region'] as String,
        pathData: pathData,
        path: parseSvgPath(pathData),
        labelX: (item['labelX'] as num).toDouble(),
        labelY: (item['labelY'] as num).toDouble(),
        fontSize: (item['fontSize'] as num).toDouble(),
        rotationDeg: (item['rotationDeg'] as num).toDouble(),
        width: (item['width'] as num).toDouble(),
        height: (item['height'] as num).toDouble(),
        innerRadius: (item['innerRadius'] as num).toDouble(),
      );
    }).toList(growable: false);

    return HeartLayoutData(
      viewBoxWidth: vw,
      viewBoxHeight: vh,
      pulmonaryLumenPath: lumenPath,
      pulmonaryVeinPaths: veinPaths,
      surahs: surahs,
    );
  }

  static final RegExp _tokenRegex = RegExp(
    r'[MLCZmlcz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?',
  );

  /// يحوّل سلسلة SVG path (`M`, `L`, `C`, `Z`) إلى `dart:ui Path`.
  static Path parseSvgPath(String d) {
    final path = Path();
    final tokens = _tokenRegex.allMatches(d).map((m) => m.group(0)!).toList();
    var i = 0;
    String cmd = '';

    double nextDouble() => double.parse(tokens[i++]);
    bool hasNumber() =>
        i < tokens.length && !RegExp(r'^[MLCZmlcz]$').hasMatch(tokens[i]);

    while (i < tokens.length) {
      if (RegExp(r'^[MLCZmlcz]$').hasMatch(tokens[i])) {
        cmd = tokens[i++];
      }
      switch (cmd) {
        case 'M':
          final x = nextDouble();
          final y = nextDouble();
          path.moveTo(x, y);
          while (hasNumber()) {
            path.lineTo(nextDouble(), nextDouble());
          }
          break;
        case 'L':
          while (hasNumber()) {
            path.lineTo(nextDouble(), nextDouble());
          }
          break;
        case 'C':
          while (hasNumber()) {
            final x1 = nextDouble();
            final y1 = nextDouble();
            final x2 = nextDouble();
            final y2 = nextDouble();
            final x = nextDouble();
            final y = nextDouble();
            path.cubicTo(x1, y1, x2, y2, x, y);
          }
          break;
        case 'Z':
        case 'z':
          path.close();
          cmd = '';
          break;
        default:
          i++;
      }
    }
    return path;
  }
}
