import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/hifz_heart_models.dart';

/// إكليل أزهار مائي ناعم يحيط بالقلب من الخلف دون أن يغطي أسماء السور أبدًا.
class HeartFloralBackdropPainter extends CustomPainter {
  final bool isNight;

  const HeartFloralBackdropPainter({this.isNight = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final opacityScale = isNight ? 0.42 : 0.85;

    void drawLeaf(
      Offset base,
      double angle,
      double length,
      double width,
      Color color,
    ) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(width, -length * 0.42, 0, -length)
        ..quadraticBezierTo(-width, -length * 0.42, 0, 0)
        ..close();
      final paint = Paint()
        ..color = color.withValues(alpha: color.a * opacityScale)
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, paint);
      final vein = Paint()
        ..color = const Color(0xFF7D9078).withValues(alpha: 0.28 * opacityScale)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset.zero, Offset(0, -length * 0.86), vein);
      canvas.restore();
    }

    void drawBranch(Offset start, Offset ctrl, Offset end, double width) {
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFA7B39F).withValues(alpha: 0.55 * opacityScale)
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }

    void drawVintageRose(Offset center, double radius, Color base, Color deep) {
      // هالة مائية ناعمة جدًا
      canvas.drawCircle(
        center,
        radius * 1.25,
        Paint()
          ..color = base.withValues(alpha: 0.16 * opacityScale)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.45),
      );
      // بتلات خارجية
      for (var i = 0; i < 6; i++) {
        final a = i * (math.pi * 2 / 6) + 0.2;
        final pc = center + Offset(math.cos(a), math.sin(a)) * radius * 0.46;
        canvas.save();
        canvas.translate(pc.dx, pc.dy);
        canvas.rotate(a);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: radius * 0.92,
            height: radius * 1.12,
          ),
          Paint()
            ..color = base.withValues(alpha: 0.58 * opacityScale),
        );
        canvas.restore();
      }
      // بتلات وسطى
      for (var i = 0; i < 5; i++) {
        final a = i * (math.pi * 2 / 5) + 0.6;
        final pc = center + Offset(math.cos(a), math.sin(a)) * radius * 0.26;
        canvas.drawCircle(
          pc,
          radius * 0.36,
          Paint()
            ..color = deep.withValues(alpha: 0.42 * opacityScale),
        );
      }
      // قلب الوردة
      canvas.drawCircle(
        center,
        radius * 0.24,
        Paint()..color = deep.withValues(alpha: 0.60 * opacityScale),
      );
      canvas.drawCircle(
        center + Offset(-radius * 0.06, -radius * 0.06),
        radius * 0.09,
        Paint()..color = const Color(0xFFFFF8F5).withValues(alpha: 0.55 * opacityScale),
      );
    }

    void drawWhiteBlossom(Offset center, double r) {
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5;
        final p = center + Offset(math.cos(a), math.sin(a)) * r * 0.58;
        canvas.drawCircle(
          p,
          r * 0.45,
          Paint()
            ..color = const Color(0xFFFFFDF8).withValues(alpha: 0.80 * opacityScale),
        );
      }
      canvas.drawCircle(
        center,
        r * 0.24,
        Paint()
          ..color = const Color(0xFFD7B574).withValues(alpha: 0.72 * opacityScale),
      );
    }

    final sage1 = const Color(0xFFA8B9A2);
    final sage2 = const Color(0xFF93A88E);
    final blush = const Color(0xFFF2C6D0);
    final vintageRose = const Color(0xFFD99AA8);
    final gold = const Color(0xFFD7B574);

    // أغصان وأوراق علوية يسرى (خلف الوريد الأجوف)
    drawBranch(Offset(w * 0.28, h * 0.28), Offset(w * 0.14, h * 0.16), Offset(w * 0.09, h * 0.09), 1.5);
    drawLeaf(Offset(w * 0.22, h * 0.20), -0.9, w * 0.085, w * 0.028, sage1);
    drawLeaf(Offset(w * 0.17, h * 0.17), -1.35, w * 0.095, w * 0.028, sage2);
    drawLeaf(Offset(w * 0.14, h * 0.24), -1.75, w * 0.090, w * 0.026, sage1);
    drawLeaf(Offset(w * 0.26, h * 0.15), -0.5, w * 0.075, w * 0.024, sage2);

    // أغصان وأوراق علوية يمنى (خلف قوس الأبهر)
    drawBranch(Offset(w * 0.62, h * 0.25), Offset(w * 0.76, h * 0.14), Offset(w * 0.87, h * 0.12), 1.5);
    drawLeaf(Offset(w * 0.64, h * 0.18), 0.75, w * 0.090, w * 0.028, sage2);
    drawLeaf(Offset(w * 0.72, h * 0.17), 1.15, w * 0.095, w * 0.028, sage1);
    drawLeaf(Offset(w * 0.78, h * 0.22), 1.48, w * 0.090, w * 0.026, sage2);
    drawLeaf(Offset(w * 0.56, h * 0.12), 0.22, w * 0.080, w * 0.024, sage1);

    // أغصان جانبية وسطى
    drawLeaf(Offset(w * 0.12, h * 0.36), -1.9, w * 0.095, w * 0.026, sage1);
    drawLeaf(Offset(w * 0.14, h * 0.42), -2.25, w * 0.085, w * 0.024, sage2);
    drawLeaf(Offset(w * 0.82, h * 0.36), 1.85, w * 0.092, w * 0.025, sage1);
    drawLeaf(Offset(w * 0.80, h * 0.43), 2.15, w * 0.080, w * 0.022, sage2);

    // أوراق خفيفة أسفل القلب
    drawLeaf(Offset(w * 0.24, h * 0.78), -2.2, w * 0.070, w * 0.021, sage1);
    drawLeaf(Offset(w * 0.72, h * 0.76), 2.1, w * 0.072, w * 0.021, sage2);

    // وردات قديمة بودرية خلف الكتفين
    drawVintageRose(Offset(w * 0.20, h * 0.23), w * 0.095, blush, vintageRose);
    drawVintageRose(Offset(w * 0.30, h * 0.16), w * 0.058, const Color(0xFFF7DCE3), blush);
    drawVintageRose(Offset(w * 0.72, h * 0.21), w * 0.092, blush, vintageRose);
    drawVintageRose(Offset(w * 0.62, h * 0.16), w * 0.052, const Color(0xFFF7DCE3), blush);
    drawVintageRose(Offset(w * 0.14, h * 0.33), w * 0.054, blush, vintageRose);
    drawVintageRose(Offset(w * 0.81, h * 0.31), w * 0.050, const Color(0xFFF6D5DF), vintageRose);

    // زهيرات بيضاء صغيرة + نقاط ذهبية دقيقة
    drawWhiteBlossom(Offset(w * 0.11, h * 0.24), w * 0.022);
    drawWhiteBlossom(Offset(w * 0.25, h * 0.12), w * 0.018);
    drawWhiteBlossom(Offset(w * 0.82, h * 0.18), w * 0.022);
    drawWhiteBlossom(Offset(w * 0.77, h * 0.40), w * 0.017);
    drawWhiteBlossom(Offset(w * 0.22, h * 0.80), w * 0.018);
    drawWhiteBlossom(Offset(w * 0.74, h * 0.77), w * 0.017);

    final dotPaint = Paint()..color = gold.withValues(alpha: 0.65 * opacityScale);
    for (final pt in [
      Offset(w * 0.16, h * 0.12),
      Offset(w * 0.33, h * 0.08),
      Offset(w * 0.66, h * 0.09),
      Offset(w * 0.86, h * 0.25),
      Offset(w * 0.08, h * 0.43),
      Offset(w * 0.87, h * 0.46),
      Offset(w * 0.19, h * 0.74),
      Offset(w * 0.77, h * 0.70),
    ]) {
      canvas.drawCircle(pt, w * 0.0055, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant HeartFloralBackdropPainter oldDelegate) =>
      oldDelegate.isNight != isNight;
}

/// رسّام القلب التشريحي التفاعلي الذي يضم جميع السور الـ 114
/// بحدود ذهبية دقيقة وتسميات عربية حقيقية عبر `TextPainter`.
class HifzHeartPainter extends CustomPainter {
  final HeartLayoutData layout;
  final Map<int, Color> fillColors;
  final int? highlightedSurah;
  final bool isNight;
  final double glowStrength; // 0..1 عند إتمام الـ 114 سورة

  /// ذاكرة تخزين مؤقت لـ `TextPainter` لتفادي إعادة تشكيل النص في كل إطار.
  static final Map<String, TextPainter> _textCache = {};

  const HifzHeartPainter({
    required this.layout,
    required this.fillColors,
    this.highlightedSurah,
    this.isNight = false,
    this.glowStrength = 0.0,
  });

  static TextPainter _getOrBuildLabel({
    required String text,
    required double fontSize,
    required double maxWidth,
    required Color color,
  }) {
    final key = '$text|${fontSize.toStringAsFixed(1)}|${maxWidth.toStringAsFixed(0)}|${color.toARGB32()}';
    final cached = _textCache[key];
    if (cached != null) return cached;

    if (_textCache.length > 500) {
      _textCache.clear();
    }

    var effectiveSize = fontSize;
    late TextPainter tp;
    for (var attempt = 0; attempt < 5; attempt++) {
      tp = TextPainter(
        text: TextSpan(
          text: text,
          style: GoogleFonts.notoNaskhArabic(
            fontSize: effectiveSize,
            fontWeight: FontWeight.w600,
            color: color,
            height: 1.0,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        maxLines: 1,
      )..layout();
      if (tp.width <= maxWidth || effectiveSize <= 6.2) break;
      effectiveSize = (effectiveSize * (maxWidth / tp.width) * 0.96)
          .clamp(6.0, fontSize);
    }
    _textCache[key] = tp;
    return tp;
  }

  static Color _labelColorForFill(Color fill) {
    final lum = fill.computeLuminance();
    return lum < 0.42 ? const Color(0xFFFFFDF8) : const Color(0xFF59433B);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / layout.viewBoxWidth,
      size.height / layout.viewBoxHeight,
    );
    final dx = (size.width - layout.viewBoxWidth * scale) / 2;
    final dy = (size.height - layout.viewBoxHeight * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    // 1. إضاءة ذهبية ناعمة حول القلب عند إتمام 114 سورة
    if (glowStrength > 0.01) {
      final glowPaint = Paint()
        ..color = const Color(0xFFD7B574).withValues(alpha: 0.34 * glowStrength)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 26 + glowStrength * 14);
      canvas.drawCircle(
        Offset(layout.viewBoxWidth * 0.47, layout.viewBoxHeight * 0.50),
        layout.viewBoxWidth * 0.39,
        glowPaint,
      );
    }

    // 2. ظل خفيف ودافئ جدًا تحت القلب لمنحه حضورًا ورقيًا ناعمًا
    final shadowBorder = Paint()
      ..color = const Color(0xFF8D6E63).withValues(alpha: isNight ? 0.25 : 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
      ..style = PaintingStyle.fill;
    for (final s in layout.surahs) {
      canvas.drawPath(s.path.shift(const Offset(0, 5)), shadowBorder);
    }

    // 3. الأوعية الزخرفية (فوهة الشريان الرئوي + الأوردة الصغيرة الرقيقة)
    final ivoryBase = isNight ? const Color(0xFFF6EFE4) : const Color(0xFFFFFDF8);
    final goldStrokeColor =
        isNight ? const Color(0xFFCFA567) : const Color(0xFFB88B52);

    canvas.drawPath(
      layout.pulmonaryLumenPath,
      Paint()
        ..color = const Color(0xFFEDE2D4)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      layout.pulmonaryLumenPath,
      Paint()
        ..color = goldStrokeColor
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke,
    );
    for (final vp in layout.pulmonaryVeinPaths) {
      canvas.drawPath(
        vp,
        Paint()
          ..color = ivoryBase
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        vp,
        Paint()
          ..color = goldStrokeColor
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }

    // 4. تعبئة الـ 114 حجيرة عضوية وحدودها الذهبية المتناسقة
    final borderPaint = Paint()
      ..color = goldStrokeColor
      ..strokeWidth = 1.65
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final s in layout.surahs) {
      final fillColor = fillColors[s.surahNumber] ?? ivoryBase;
      canvas.drawPath(
        s.path,
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(s.path, borderPaint);
    }

    // 5. إبراز ذهبي ناعم للحجيرة المختارة أو التي تم البحث عنها
    if (highlightedSurah != null) {
      final hs = layout.byNumber(highlightedSurah!);
      if (hs != null) {
        canvas.drawPath(
          hs.path,
          Paint()
            ..color = const Color(0xFFD7B574).withValues(alpha: 0.45)
            ..strokeWidth = 7.0
            ..strokeJoin = StrokeJoin.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
            ..style = PaintingStyle.stroke,
        );
        canvas.drawPath(
          hs.path,
          Paint()
            ..color = const Color(0xFF9F7033)
            ..strokeWidth = 2.8
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke,
        );
      }
    }

    // 6. رسم أسماء السور العربية الرسمية بدقّة تامّة عبر TextPainter
    for (final s in layout.surahs) {
      final fillColor = fillColors[s.surahNumber] ?? ivoryBase;
      final labelColor = _labelColorForFill(fillColor);
      final tp = _getOrBuildLabel(
        text: s.meta.nameAr,
        fontSize: s.fontSize,
        maxWidth: math.max(18.0, s.width * 0.80),
        color: labelColor,
      );

      canvas.save();
      canvas.translate(s.labelX, s.labelY);
      if (s.rotationDeg != 0.0) {
        canvas.rotate(s.rotationDeg * math.pi / 180.0);
      }
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    canvas.restore();
  }

  /// تحويل موضع النقر (في إحداثيات الودجت) إلى إحداثيات SVG viewBox للتحقق عبر `Path.contains`.
  static int? hitTestSurah({
    required Offset localPosition,
    required Size widgetSize,
    required HeartLayoutData layout,
  }) {
    final scale = math.min(
      widgetSize.width / layout.viewBoxWidth,
      widgetSize.height / layout.viewBoxHeight,
    );
    final dx = (widgetSize.width - layout.viewBoxWidth * scale) / 2;
    final dy = (widgetSize.height - layout.viewBoxHeight * scale) / 2;
    final svgPoint = Offset(
      (localPosition.dx - dx) / scale,
      (localPosition.dy - dy) / scale,
    );
    for (final s in layout.surahs) {
      if (s.path.contains(svgPoint)) {
        return s.surahNumber;
      }
    }
    return null;
  }

  @override
  bool shouldRepaint(covariant HifzHeartPainter oldDelegate) {
    if (oldDelegate.highlightedSurah != highlightedSurah) return true;
    if (oldDelegate.isNight != isNight) return true;
    if (oldDelegate.glowStrength != glowStrength) return true;
    if (oldDelegate.layout != layout) return true;
    if (oldDelegate.fillColors.length != fillColors.length) return true;
    for (final e in fillColors.entries) {
      if (oldDelegate.fillColors[e.key] != e.value) return true;
    }
    return false;
  }
}

/// بتلات ورد متناثرة برفق احتفاءً بإتمام حفظ 114 سورة (دون أي مؤثرات صوتية).
class HeartPetalsCelebrationPainter extends CustomPainter {
  final double progress; // 0..1

  const HeartPetalsCelebrationPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final fade = progress < 0.15
        ? progress / 0.15
        : (progress > 0.8 ? (1 - progress) / 0.2 : 1.0);
    const count = 22;
    for (var i = 0; i < count; i++) {
      final seed = (i * 73 % 100) / 100.0;
      final startX = size.width * (0.08 + seed * 0.84);
      final drift = math.sin(progress * math.pi * 2.5 + i) * 26.0;
      final x = startX + drift;
      final y = -24 + (size.height + 60) * ((progress * (0.75 + (i % 4) * 0.12) + seed * 0.25) % 1.0);
      final color = switch (i % 3) {
        0 => const Color(0xFFF2C6D0),
        1 => const Color(0xFFD99AA8),
        _ => const Color(0xFFE6C98A),
      };
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * math.pi * 2 + i * 0.8);
      final p = Paint()..color = color.withValues(alpha: 0.72 * fade);
      if (i % 3 == 2) {
        canvas.drawCircle(Offset.zero, 3.2, p);
      } else {
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 11, height: 6.5),
          p,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant HeartPetalsCelebrationPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
