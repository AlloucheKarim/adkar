import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/design_system.dart';
import '../../data/services/warsh_page_service.dart';
import 'quran_theme_palette.dart';

/// شريط عنوان السورة الموحّد لحفص وورش:
/// مستطيل مستدير بإطار ذهبي مزدوج، خط Amiri بلون دافئ،
/// وغصنان نباتيان يحتضنان اسم السورة مباشرة مع ترتيبها وعدد آياتها على الطرفين.
class MushafSurahBanner extends StatelessWidget {
  final int surahNumber;
  final int versesCount;
  final QuranThemePalette palette;
  final Color textColor;
  final bool isDarkPage;
  final double? height;
  final bool compact;

  const MushafSurahBanner({
    super.key,
    required this.surahNumber,
    required this.versesCount,
    required this.palette,
    required this.textColor,
    required this.isDarkPage,
    this.height,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final surahTitle = WarshPageService.surahNameWithTashkil(surahNumber);
    final ink = isDarkPage ? textColor : const Color(0xFF432826);
    final gold = isDarkPage
        ? const Color(0xFFDAB47B)
        : const Color(0xFFB98B52);
    final rose = isDarkPage
        ? const Color(0xFFD490A6)
        : const Color(0xFFD994AA);
    final leaf = isDarkPage
        ? const Color(0xFF8FB198)
        : const Color(0xFF7FA186);
    final metaColor = isDarkPage
        ? const Color(0xFFDFC08C)
        : const Color(0xFF8E6738);

    final radius = compact ? 12.0 : 16.0;
    final innerMargin = compact ? 1.8 : 2.2;
    final titleFontSize = compact ? 16.5 : 19.5;
    final sprigW = compact ? 28.0 : 42.0;
    final sprigH = compact ? 14.0 : 18.0;

    Widget sideBadge(String label, String value) => Container(
          constraints: BoxConstraints(minWidth: compact ? 46 : 56),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 8,
            vertical: compact ? 2 : 3,
          ),
          decoration: BoxDecoration(
            color: isDarkPage
                ? Colors.black.withValues(alpha: 0.24)
                : Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: gold.withValues(alpha: isDarkPage ? 0.36 : 0.44),
              width: 0.75,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            textDirection: TextDirection.rtl,
            children: [
              Text(
                label,
                style: AppTypography.uiBody(
                  fontSize: compact ? 7.8 : 8.8,
                  fontWeight: FontWeight.w600,
                  color: metaColor,
                ).copyWith(height: 1.05),
              ),
              const SizedBox(width: 3.5),
              Text(
                value,
                textDirection: TextDirection.ltr,
                style: AppTypography.uiBody(
                  fontSize: compact ? 9.5 : 10.6,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ).copyWith(height: 1.05),
              ),
            ],
          ),
        );

    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDarkPage
              ? const [
                  Color(0xD9502E35),
                  Color(0xEB341E23),
                  Color(0xD9502E35),
                ]
              : const [
                  Color(0xFFFDEEF3),
                  Color(0xFFFFF8F0),
                  Color(0xFFFDEEF3),
                ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: gold.withValues(alpha: isDarkPage ? 0.72 : 0.85),
          width: 1.05,
        ),
      ),
      child: Container(
        margin: EdgeInsets.all(innerMargin),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 10,
          vertical: compact ? 1.0 : 1.5,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - innerMargin),
          border: Border.all(
            color: gold.withValues(alpha: isDarkPage ? 0.28 : 0.36),
            width: 0.75,
          ),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            sideBadge('ترتيبها', '$surahNumber'),
            const SizedBox(width: 4),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: compact ? 7.0 : 9.0,
                    bottom: compact ? 3.0 : 4.0,
                    left: 4,
                    right: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomPaint(
                        size: Size(sprigW, sprigH),
                        painter: _BotanicalSprigPainter(
                          leafColor: leaf,
                          roseColor: rose,
                          goldColor: gold,
                          flip: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'سُورَةُ $surahTitle',
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w700,
                          color: ink,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(width: 10),
                      CustomPaint(
                        size: Size(sprigW, sprigH),
                        painter: _BotanicalSprigPainter(
                          leafColor: leaf,
                          roseColor: rose,
                          goldColor: gold,
                          flip: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            sideBadge('آياتها', '$versesCount'),
          ],
        ),
      ),
    );
  }
}

class _BotanicalSprigPainter extends CustomPainter {
  final Color leafColor;
  final Color roseColor;
  final Color goldColor;
  final bool flip;

  const _BotanicalSprigPainter({
    required this.leafColor,
    required this.roseColor,
    required this.goldColor,
    required this.flip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (flip) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final w = size.width;
    final h = size.height;
    final cy = h / 2;

    // ساق منحنية برقة
    final stemPath = Path()
      ..moveTo(w * 0.10, cy)
      ..quadraticBezierTo(w * 0.50, cy - h * 0.16, w * 0.90, cy + h * 0.04);
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = goldColor.withValues(alpha: 0.72)
        ..strokeWidth = 0.85
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    void drawLeaf(double cx, double dy, double rx, double ry, double deg) {
      canvas.save();
      canvas.translate(cx, cy + dy);
      canvas.rotate(deg * math.pi / 180);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        Paint()..color = leafColor.withValues(alpha: 0.58),
      );
      canvas.restore();
    }

    drawLeaf(w * 0.40, -h * 0.24, w * 0.09, h * 0.115, -30);
    drawLeaf(w * 0.42, h * 0.18, w * 0.088, h * 0.11, 24);
    drawLeaf(w * 0.65, -h * 0.19, w * 0.072, h * 0.095, -24);
    drawLeaf(w * 0.67, h * 0.19, w * 0.07, h * 0.09, 24);

    // زهرة خماسية البتلات لطيفة
    final flowerCenter = Offset(w * 0.16, cy);
    final petalPaint = Paint()..color = roseColor.withValues(alpha: 0.74);
    for (int i = 0; i < 5; i++) {
      final angle = (i * 2 * math.pi) / 5 - math.pi / 2;
      final px = flowerCenter.dx + h * 0.145 * math.cos(angle);
      final py = flowerCenter.dy + h * 0.145 * math.sin(angle);
      canvas.drawCircle(Offset(px, py), h * 0.105, petalPaint);
    }
    canvas.drawCircle(
      flowerCenter,
      h * 0.085,
      Paint()..color = goldColor.withValues(alpha: 0.92),
    );

    // برعم ذهبي رقيق في الطرف
    canvas.drawCircle(
      Offset(w * 0.89, cy + h * 0.04),
      h * 0.07,
      Paint()..color = goldColor.withValues(alpha: 0.82),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BotanicalSprigPainter oldDelegate) =>
      oldDelegate.leafColor != leafColor ||
      oldDelegate.roseColor != roseColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.flip != flip;
}
