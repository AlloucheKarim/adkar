import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system.dart';

/// زخرفة رقم الآية الموحّدة لحفص وورش (لوحة «أور وبيرل / Or & Perle» الناعمة):
/// تاج ذهبي عتيق أعلى وأسفل، جوهرة وردية، إطار لؤلؤي، وقلب كريمي دافئ.
class MushafVerseRosetteMarker extends StatelessWidget {
  final String digitText;
  final double size;
  final bool isDarkPage;

  const MushafVerseRosetteMarker({
    super.key,
    required this.digitText,
    required this.size,
    required this.isDarkPage,
  });

  @override
  Widget build(BuildContext context) {
    final w = size;
    final h = size * 1.24;
    final factor = digitText.length >= 3
        ? 0.36
        : (digitText.length == 2 ? 0.44 : 0.50);
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(w, h),
            painter: _MushafVerseRosettePainter(isDarkPage: isDarkPage),
          ),
          Padding(
            padding: EdgeInsets.only(top: h * 0.04),
            child: Text(
              digitText,
              textDirection: TextDirection.rtl,
              style: AppTypography.scheherazade(
                fontSize: (size * factor).clamp(8.0, 15.0),
                fontWeight: FontWeight.bold,
                color: isDarkPage
                    ? const Color(0xFFFDF4E4)
                    : const Color(0xFF4A3322),
              ).copyWith(height: 1.0),
            ),
          ),
        ],
      ),
    );
  }
}

class _MushafVerseRosettePainter extends CustomPainter {
  final bool isDarkPage;

  const _MushafVerseRosettePainter({required this.isDarkPage});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h * 0.52;

    final outlineColor =
        isDarkPage ? const Color(0xFFECD2A4) : const Color(0xFF7A5B36);
    final crownColor =
        isDarkPage ? const Color(0xFFC9A168) : const Color(0xFFC99C62);
    final gemColor =
        isDarkPage ? const Color(0xFFDC9FB2) : const Color(0xFFE2AEBE);
    final pearlFrame =
        isDarkPage ? const Color(0xFF4A3A2A) : const Color(0xFFFFF9F2);
    final innerCream =
        isDarkPage ? const Color(0xFF3A2C22) : const Color(0xFFFAF0DE);

    final stroke = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.75, w * 0.032)
      ..strokeJoin = StrokeJoin.round;

    final topCrown = Path()
      ..moveTo(cx - w * 0.24, h * 0.22)
      ..quadraticBezierTo(cx - w * 0.28, h * 0.14, cx - w * 0.16, h * 0.12)
      ..quadraticBezierTo(cx - w * 0.13, h * 0.06, cx - w * 0.06, h * 0.08)
      ..quadraticBezierTo(cx, h * 0.00, cx + w * 0.06, h * 0.08)
      ..quadraticBezierTo(cx + w * 0.13, h * 0.06, cx + w * 0.16, h * 0.12)
      ..quadraticBezierTo(cx + w * 0.28, h * 0.14, cx + w * 0.24, h * 0.22)
      ..close();
    canvas.drawPath(topCrown, Paint()..color = crownColor);
    canvas.drawPath(topCrown, stroke);

    final bottomCrown = Path()
      ..moveTo(cx - w * 0.24, h * 0.82)
      ..quadraticBezierTo(cx - w * 0.28, h * 0.90, cx - w * 0.16, h * 0.91)
      ..quadraticBezierTo(cx - w * 0.11, h * 0.96, cx - w * 0.05, h * 0.95)
      ..quadraticBezierTo(cx, h * 1.00, cx + w * 0.05, h * 0.95)
      ..quadraticBezierTo(cx + w * 0.11, h * 0.96, cx + w * 0.16, h * 0.91)
      ..quadraticBezierTo(cx + w * 0.28, h * 0.90, cx + w * 0.24, h * 0.82)
      ..close();
    canvas.drawPath(bottomCrown, Paint()..color = crownColor);
    canvas.drawPath(bottomCrown, stroke);

    final bodyRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: w * 0.92,
      height: h * 0.68,
    );
    canvas.drawOval(bodyRect, Paint()..color = pearlFrame);
    canvas.drawOval(bodyRect, stroke);

    final innerOval = Rect.fromCenter(
      center: Offset(cx, cy),
      width: w * 0.80,
      height: h * 0.44,
    );
    canvas.drawOval(innerOval, Paint()..color = innerCream);
    canvas.drawOval(innerOval, stroke);

    final curlStroke = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.65, w * 0.026)
      ..strokeCap = StrokeCap.round;

    for (final dirX in [-1.0, 1.0]) {
      for (final dirY in [-1.0, 1.0]) {
        final scroll = Path()
          ..moveTo(cx + dirX * w * 0.03, cy + dirY * h * 0.25)
          ..quadraticBezierTo(
            cx + dirX * w * 0.19,
            cy + dirY * h * 0.34,
            cx + dirX * w * 0.32,
            cy + dirY * h * 0.19,
          );
        canvas.drawPath(scroll, curlStroke);
        canvas.drawCircle(
          Offset(cx + dirX * w * 0.11, cy + dirY * h * 0.23),
          w * 0.045,
          Paint()..color = pearlFrame,
        );
        canvas.drawCircle(
          Offset(cx + dirX * w * 0.11, cy + dirY * h * 0.23),
          w * 0.045,
          curlStroke,
        );
      }
    }

    final jewelCenter = Offset(cx, h * 0.215);
    canvas.drawCircle(jewelCenter, w * 0.075, Paint()..color = gemColor);
    canvas.drawCircle(jewelCenter, w * 0.075, stroke);
  }

  @override
  bool shouldRepaint(covariant _MushafVerseRosettePainter oldDelegate) =>
      oldDelegate.isDarkPage != isDarkPage;
}
