import 'dart:math' as math;

import 'package:flutter/material.dart';

/// زخارف مشتركة لنمط «شريط الحرير / Option 9»:
/// - شريط علامة مرجعية من الحرير الوردي مع شرّابة ذهبية متدلية.
/// - فاصل مموّج مُخاط بغُرز ذهبية متقطّعة يفصل الجزء العلوي المخملي عن السفلي الدافئ.
class SilkRibbonPalette {
  final bool isNightMode;

  const SilkRibbonPalette(this.isNightMode);

  /// لون النصف العلوي (مخمل داكن ليلاً / عاجي وردي هادئ نهاراً).
  Color get upperSurface => isNightMode
      ? const Color(0xFF28161C).withValues(alpha: 0.72)
      : const Color(0xFFFFF8F5).withValues(alpha: 0.62);

  /// لون النصف السفلي الدافئ (موف مخملي ليلاً / وردي عتيق فاتح نهاراً).
  Color get lowerSurface => isNightMode
      ? const Color(0xFF49303A).withValues(alpha: 0.88)
      : const Color(0xFFF6E8EC).withValues(alpha: 0.92);

  Color get gold => isNightMode
      ? const Color(0xFFE6C98A)
      : const Color(0xFFA0793C);

  Color get roseAccent => isNightMode
      ? const Color(0xFFF0C6D3)
      : const Color(0xFF9C5B6E);

  Color get ribbonMain => isNightMode
      ? const Color(0xFFBC8A98)
      : const Color(0xFFD5A0AE);

  Color get ribbonDark => isNightMode
      ? const Color(0xFF7B4E5C)
      : const Color(0xFFAD7485);

  Color get ribbonHighlight => isNightMode
      ? const Color(0xFFEAD1D9)
      : const Color(0xFFF4DFE5);

  Color get lowerBarBackground => isNightMode
      ? const Color(0xFF3A242D).withValues(alpha: 0.92)
      : const Color(0xFFF2E0E5).withValues(alpha: 0.95);
}

/// شريط حريري عمودي متدلٍ بانسيابية والتفاف طبيعي (S-curve) مع شرّابة ذهبية متمايلة.
class SilkRibbonBookmark extends StatelessWidget {
  final SilkRibbonPalette palette;
  final double ribbonHeight;
  final double width;

  const SilkRibbonBookmark({
    super.key,
    required this.palette,
    this.ribbonHeight = 168,
    this.width = 48,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size(width, ribbonHeight + 48),
        painter: _SilkRibbonPainter(
          palette: palette,
          ribbonHeight: ribbonHeight,
        ),
      ),
    );
  }
}

class _SilkRibbonPainter extends CustomPainter {
  final SilkRibbonPalette palette;
  final double ribbonHeight;

  const _SilkRibbonPainter({
    required this.palette,
    required this.ribbonHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = ribbonHeight;

    // 1. الجزء العلوي الملتفّ للخلف بانسيابية S-curve (متصل بلا أي انقطاع عند الالتواء)
    final upper = Path()
      ..moveTo(w * 0.44, 0)
      ..lineTo(w * 0.70, 0)
      ..cubicTo(w * 0.72, h * 0.24, w * 0.64, h * 0.42, w * 0.39, h * 0.60)
      ..quadraticBezierTo(w * 0.295, h * 0.665, w * 0.295, h * 0.705)
      ..quadraticBezierTo(w * 0.265, h * 0.64, w * 0.32, h * 0.54)
      ..cubicTo(w * 0.50, h * 0.36, w * 0.46, h * 0.22, w * 0.44, 0)
      ..close();

    // 2. الجزء السفلي بعد الالتفاف (يتداخل بنعومة داخل ثنية الالتواء حتى الشرّابة بلا فجوة)
    final lower = Path()
      ..moveTo(w * 0.285, h * 0.645)
      ..cubicTo(w * 0.25, h * 0.77, w * 0.34, h * 0.90, w * 0.47, h * 0.985)
      ..quadraticBezierTo(w * 0.50, h * 1.01, w * 0.54, h * 0.995)
      ..quadraticBezierTo(w * 0.59, h * 0.94, w * 0.53, h * 0.87)
      ..cubicTo(w * 0.42, h * 0.79, w * 0.335, h * 0.73, w * 0.34, h * 0.625)
      ..quadraticBezierTo(w * 0.305, h * 0.615, w * 0.285, h * 0.645)
      ..close();

    // ظل ناعم طبيعي يرافق منحنى الشريط
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: palette.isNightMode ? 0.38 : 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.5);
    canvas.save();
    canvas.translate(2.5, 3.0);
    canvas.drawPath(upper, shadowPaint);
    canvas.drawPath(lower, shadowPaint);
    canvas.restore();

    // تدرّج ساتان حريري للجزء العلوي (مع حافة داكنة خفيفة عند الالتفاف)
    final upperBounds = upper.getBounds();
    final upperShader = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        palette.ribbonDark,
        palette.ribbonMain,
        palette.ribbonHighlight,
        palette.ribbonMain,
        palette.ribbonDark.withValues(alpha: 0.92),
      ],
      stops: const [0.0, 0.22, 0.50, 0.78, 1.0],
    ).createShader(upperBounds);
    canvas.drawPath(upper, Paint()..shader = upperShader);

    // تظليل عمق رقيق قرب ثنية الالتفاف لإحساس القماش الحقيقي
    final twistShadow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: palette.isNightMode ? 0.26 : 0.12),
        ],
      ).createShader(Rect.fromLTRB(0, h * 0.48, w, h * 0.72));
    canvas.drawPath(upper, twistShadow);

    // تدرّج ساتان دافئ للوجه السفلي المتمايل
    final lowerBounds = lower.getBounds();
    final lowerShader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        palette.ribbonDark,
        palette.ribbonMain,
        palette.ribbonHighlight,
        palette.ribbonMain,
        palette.ribbonDark,
      ],
      stops: const [0.0, 0.28, 0.58, 0.80, 1.0],
    ).createShader(lowerBounds);
    canvas.drawPath(lower, Paint()..shader = lowerShader);

    // لمعان حواف القماش المخيطة بدقّة
    final edgePaint = Paint()
      ..color = palette.ribbonHighlight.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65;
    canvas.drawPath(upper, edgePaint);
    canvas.drawPath(lower, edgePaint);

    // طيّة قماش صغيرة متجمّعة عند طرف الشريط
    final pinchCenter = Offset(w * 0.505, h * 0.985);
    canvas.drawLine(
      Offset(w * 0.48, h * 0.935),
      pinchCenter,
      Paint()
        ..color = palette.ribbonDark.withValues(alpha: 0.55)
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(w * 0.525, h * 0.93),
      Offset(pinchCenter.dx + 1.0, pinchCenter.dy),
      Paint()
        ..color = palette.ribbonDark.withValues(alpha: 0.40)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );

    // حلقة ذهبية دقيقة تصل الشريط بالشرّابة
    final ringCenter = Offset(pinchCenter.dx + 0.6, pinchCenter.dy + 3.2);
    canvas.drawCircle(
      ringCenter,
      2.4,
      Paint()
        ..color = palette.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15,
    );

    // رأس الشرّابة المنحوت والربطة الذهبية (مائلة قليلاً بانسجام مع الحركة)
    canvas.save();
    canvas.translate(ringCenter.dx, ringCenter.dy + 2.5);
    canvas.rotate(-0.14);

    // الكرة العلوية للشرّابة
    final capPath = Path()
      ..moveTo(-2.6, 0)
      ..quadraticBezierTo(-4.4, 3.2, -3.2, 6.8)
      ..lineTo(3.2, 6.8)
      ..quadraticBezierTo(4.4, 3.2, 2.6, 0)
      ..close();
    canvas.drawPath(
      capPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            palette.gold.withValues(alpha: 0.68),
            const Color(0xFFF6E3B4),
            palette.gold,
            palette.gold.withValues(alpha: 0.58),
          ],
        ).createShader(const Rect.fromLTWH(-4.5, 0, 9, 7)),
    );

    // حزام ذهبي ملفوف حول عنق الشرّابة
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-3.5, 6.8, 7.0, 2.8),
        const Radius.circular(1.4),
      ),
      Paint()..color = palette.gold,
    );
    canvas.drawLine(
      const Offset(-3.2, 8.2),
      const Offset(3.2, 8.2),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..strokeWidth = 0.65,
    );

    // خيوط الشرّابة المتفرّقة بنعومة وطبيعية
    const tasselTop = 9.4;
    const tasselLen = 28.0;
    final threadPaint = Paint()..strokeCap = StrokeCap.round;

    for (var i = -9; i <= 9; i++) {
      final frac = i / 9.0;
      final sway = math.sin(frac * 2.2) * 0.9;
      final startX = frac * 2.8;
      final endX = frac * 11.4 + sway;
      final endY = tasselTop + tasselLen - frac.abs() * 2.6 + (i % 2 == 0 ? 0.8 : -0.5);

      threadPaint
        ..strokeWidth = i % 3 == 0 ? 1.15 : 0.85
        ..color = i.isEven
            ? palette.gold.withValues(alpha: 0.90)
            : (i % 3 == 0
                ? const Color(0xFFF6E3B4).withValues(alpha: 0.72)
                : palette.gold.withValues(alpha: 0.52));

      final strand = Path()
        ..moveTo(startX, tasselTop)
        ..quadraticBezierTo(
          (startX + endX) * 0.5 + frac * 1.4,
          tasselTop + tasselLen * 0.5,
          endX,
          endY,
        );
      canvas.drawPath(strand, threadPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SilkRibbonPainter oldDelegate) =>
      palette.isNightMode != oldDelegate.palette.isNightMode ||
      ribbonHeight != oldDelegate.ribbonHeight;
}

/// فاصل مموّج بخط خياطة ذهبي متقطّع يملأ المساحة أسفله بلون الورق الموف/الوردي الدافئ.
class SilkStitchedWaveDivider extends StatelessWidget {
  final SilkRibbonPalette palette;
  final double height;

  const SilkStitchedWaveDivider({
    super.key,
    required this.palette,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: _SilkStitchedWavePainter(palette: palette),
    );
  }
}

class _SilkStitchedWavePainter extends CustomPainter {
  final SilkRibbonPalette palette;

  const _SilkStitchedWavePainter({required this.palette});

  Path _wavePath(Size size, {double yShift = 0}) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, h * 0.34 + yShift)
      ..cubicTo(
        w * 0.30,
        h * 0.92 + yShift,
        w * 0.70,
        h * 0.92 + yShift,
        w,
        h * 0.34 + yShift,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPath = _wavePath(size)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(fillPath, Paint()..color = palette.lowerSurface);

    // الخط العلوي الذهبي المتّصل الرفيع
    canvas.drawPath(
      _wavePath(size),
      Paint()
        ..color = palette.gold.withValues(alpha: palette.isNightMode ? 0.56 : 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // خط الغُرز الذهبية المتقطّعة تحت الموجة مباشرةً
    final dashedPath = _wavePath(size, yShift: 7.5);
    final dashPaint = Paint()
      ..color = palette.gold.withValues(alpha: palette.isNightMode ? 0.42 : 0.48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round;

    for (final metric in dashedPath.computeMetrics()) {
      var dist = 0.0;
      const dashLen = 3.2;
      const gapLen = 4.6;
      while (dist < metric.length) {
        final end = math.min(dist + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), dashPaint);
        dist += dashLen + gapLen;
      }
    }

    // معينات ذهبية دقيقة تزيّن القوس على اليمين واليسار
    for (final xFrac in const [0.24, 0.76]) {
      for (final metric in _wavePath(size).computeMetrics()) {
        final tangent = metric.getTangentForOffset(metric.length * xFrac);
        if (tangent == null) continue;
        final p = tangent.position;
        final diamond = Path()
          ..moveTo(p.dx, p.dy - 4.2)
          ..lineTo(p.dx + 4.2, p.dy)
          ..lineTo(p.dx, p.dy + 4.2)
          ..lineTo(p.dx - 4.2, p.dy)
          ..close();
        canvas.drawPath(diamond, Paint()..color = palette.gold.withValues(alpha: 0.85));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SilkStitchedWavePainter oldDelegate) =>
      palette.isNightMode != oldDelegate.palette.isNightMode;
}

/// فاصل خيط ذهبي متقطّع رقيق داخل القسم السفلي بدون أي صناديق.
class SilkInnerDottedRule extends StatelessWidget {
  final Color color;

  const SilkInnerDottedRule({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.65,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.0),
                    color.withValues(alpha: 0.42),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.auto_awesome,
              size: 10,
              color: color.withValues(alpha: 0.72),
            ),
          ),
          Expanded(
            child: Container(
              height: 0.65,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.42),
                    color.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
