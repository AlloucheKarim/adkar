import 'package:flutter/material.dart';

/// Parchemin scellé vintage pour les boutons « فَضْلُ الدُّعَاءِ » et « فَضْلُ الذِّكْرِ ».
class VintageScrollSealIcon extends StatelessWidget {
  final double size;
  final bool isNightMode;

  const VintageScrollSealIcon({
    super.key,
    this.size = 18,
    required this.isNightMode,
  });

  @override
  Widget build(BuildContext context) {
    final gold =
        isNightMode ? const Color(0xFFE6C98A) : const Color(0xFFA98042);
    final rose =
        isNightMode ? const Color(0xFFDF9BB1) : const Color(0xFFDA93A9);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ScrollSealPainter(gold: gold, rose: rose),
      ),
    );
  }
}

class _ScrollSealPainter extends CustomPainter {
  final Color gold;
  final Color rose;

  const _ScrollSealPainter({required this.gold, required this.rose});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);

    final scrollStroke = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final body = Path()
      ..moveTo(6.5, 6.5)
      ..cubicTo(6.5, 5.4, 7.4, 4.5, 8.5, 4.5)
      ..lineTo(16.5, 4.5)
      ..cubicTo(17.6, 4.5, 18.5, 5.4, 18.5, 6.5)
      ..lineTo(18.5, 16.8)
      ..cubicTo(18.5, 18.0, 17.5, 19.0, 16.3, 19.0)
      ..lineTo(7.7, 19.0)
      ..cubicTo(6.5, 19.0, 5.5, 18.0, 5.5, 16.8)
      ..cubicTo(5.5, 15.8, 6.3, 15.0, 7.3, 15.0)
      ..lineTo(16.5, 15.0);
    canvas.drawPath(body, scrollStroke);
    canvas.drawLine(const Offset(6.5, 6.5), const Offset(6.5, 15.2), scrollStroke);

    final textLines = Paint()
      ..color = gold.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(9.5, 8.3), const Offset(15.2, 8.3), textLines);
    canvas.drawLine(const Offset(9.5, 11.0), const Offset(13.8, 11.0), textLines);

    final ribbonPaint = Paint()
      ..color = rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(14.5, 16.5), const Offset(13.7, 19.6), ribbonPaint);
    canvas.drawLine(const Offset(16.3, 16.5), const Offset(17.1, 19.6), ribbonPaint);

    canvas.drawCircle(
      const Offset(15.4, 14.5),
      2.15,
      Paint()..color = rose,
    );
    canvas.drawCircle(
      const Offset(15.4, 14.5),
      2.15,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScrollSealPainter oldDelegate) =>
      oldDelegate.gold != gold || oldDelegate.rose != rose;
}

/// Plume dorée vintage pour le bouton « تَرْجَمَة ».
class VintageQuillIcon extends StatelessWidget {
  final double size;
  final bool isNightMode;

  const VintageQuillIcon({
    super.key,
    this.size = 18,
    required this.isNightMode,
  });

  @override
  Widget build(BuildContext context) {
    final gold =
        isNightMode ? const Color(0xFFE6C98A) : const Color(0xFFA98042);
    final rose =
        isNightMode ? const Color(0xFFDF9BB1) : const Color(0xFFDA93A9);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _QuillPainter(gold: gold, rose: rose),
      ),
    );
  }
}

class _QuillPainter extends CustomPainter {
  final Color gold;
  final Color rose;

  const _QuillPainter({required this.gold, required this.rose});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);

    final feather = Path()
      ..moveTo(19.2, 4.6)
      ..cubicTo(15.0, 5.0, 11.1, 7.6, 8.6, 11.8)
      ..lineTo(6.5, 15.4)
      ..cubicTo(6.1, 16.0, 6.5, 16.8, 7.2, 16.7)
      ..lineTo(11.2, 15.9)
      ..cubicTo(15.5, 14.9, 18.8, 10.6, 19.2, 4.6)
      ..close();

    canvas.drawPath(
      feather,
      Paint()..color = rose.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      feather,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35
        ..strokeJoin = StrokeJoin.round,
    );

    final spine = Path()
      ..moveTo(5.0, 19.3)
      ..cubicTo(7.2, 17.0, 11.8, 12.2, 18.5, 5.4);
    canvas.drawPath(
      spine,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round,
    );

    final vein = Path()
      ..moveTo(11.6, 9.8)
      ..cubicTo(12.2, 11.2, 13.1, 12.1, 14.4, 12.6);
    canvas.drawPath(
      vein,
      Paint()
        ..color = gold.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round,
    );

    final star = Path()
      ..moveTo(5.2, 6.8)
      ..lineTo(5.7, 8.1)
      ..lineTo(7.0, 8.6)
      ..lineTo(5.7, 9.1)
      ..lineTo(5.2, 10.4)
      ..lineTo(4.7, 9.1)
      ..lineTo(3.4, 8.6)
      ..lineTo(4.7, 8.1)
      ..close();
    canvas.drawPath(star, Paint()..color = gold);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _QuillPainter oldDelegate) =>
      oldDelegate.gold != gold || oldDelegate.rose != rose;
}
