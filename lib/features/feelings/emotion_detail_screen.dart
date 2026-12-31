import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/design_system.dart';
import '../../core/models.dart';
import '../../core/repository.dart';
import '../../shared/scaffold_with_background.dart';
import '../../shared/vintage_action_icons.dart';
import '../../core/theme_service.dart';
import '../../core/transitions.dart';
import '../../core/utils.dart';
import '../dhikr_detail/dhikr_detail_screen.dart';

class EmotionDetailScreen extends StatelessWidget {
  final String emotionTag;
  final String emotionLabel;

  const EmotionDetailScreen({
    super.key,
    required this.emotionTag,
    required this.emotionLabel,
  });

  static const Map<String, ({String verse, String ref, String comfort})>
      _welcomeByEmotion = {
    'sad': (
      verse: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
      ref: 'سُورَةُ الشَّرْحِ: 5',
      comfort: 'لَا بَأْسَ يَا غَالِيَةُ، لِكُلِّ ضِيقٍ فَرَجٌ قَرِيبٌ بِإِذْنِ اللَّهِ.',
    ),
    'anxious': (
      verse: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      ref: 'سُورَةُ الرَّعْدِ: 28',
      comfort: 'خُذِي نَفَسًا هَادِئًا، وَدَعِي طُمَأْنِينَةَ الذِّكْرِ تَنْسَكِبُ عَلَى قَلْبِكِ.',
    ),
    'tired': (
      verse: 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
      ref: 'سُورَةُ الْبَقَرَةِ: 286',
      comfort: 'ارْفُقِي بِنَفْسِكِ؛ فَتَعَبُكِ مَأْجُورٌ وَرَحْمَةُ اللَّهِ أَوْسَعُ مِنْ طَاقَتِكِ.',
    ),
    'happy': (
      verse: 'لَئِنْ شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
      ref: 'سُورَةُ إِبْرَاهِيمَ: 7',
      comfort: 'هَنِيئًا لِقَلْبِكِ؛ حَصِّنِي فَرْحَتَكِ بِالْحَمْدِ وَالشُّكْرِ لِتَدُومَ بَرَكَتُهَا.',
    ),
    'angry': (
      verse: 'وَالْكَاظِمِينَ الْغَيْظَ وَالْعَافِينَ عَنِ النَّاسِ',
      ref: 'سُورَةُ آلِ عِمْرَانَ: 134',
      comfort: 'الْهُدُوءُ فِي هَذِهِ اللَّحْظَةِ قُوَّةٌ عَظِيمَةٌ وَسَلَامٌ لِقَلْبِكِ.',
    ),
    'lost': (
      verse: 'وَمَنْ يَتَّقِ اللَّهَ يَجْعَلْ لَهُ مَخْرَجًا',
      ref: 'سُورَةُ الطَّلَاقِ: 2',
      comfort: 'حَيْرَتُكِ لَنْ تَطُولَ؛ مَنِ اسْتَعَانَتْ بِاللَّهِ أَنَارَ لَهَا دَرْبَهَا.',
    ),
    'lonely': (
      verse: 'وَهُوَ مَعَكُمْ أَيْنَ مَا كُنْتُمْ',
      ref: 'سُورَةُ الْحَدِيدِ: 4',
      comfort: 'لَسْتِ وَحْدَكِ أَبَدًا؛ أُنْسُ اللَّهِ وَقُرْبُهُ أَقْرَبُ إِلَيْكِ مِمَّا تَتَصَوَّرِينَ.',
    ),
    'regret': (
      verse: 'لَا تَقْنَطُوا مِنْ رَحْمَةِ اللَّهِ ۚ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا',
      ref: 'سُورَةُ الزُّمَرِ: 53',
      comfort: 'نَدَمُكِ الصَّادِقُ بِدَايَةُ رَحْمَةٍ، وَبَابُ التَّوْبَةِ مَفْتُوحٌ دَائِمًا.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final adhkars = DhikrRepository.getByEmotion(emotionTag);
    final welcome = _welcomeByEmotion[emotionTag];

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor = isNightMode
            ? const Color(0xFFF5F5DC)
            : const Color(0xFF5D4037);

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              emotionLabel.preventOrphan(),
              style: AppTypography.header(
                fontSize: 24,
              ).copyWith(color: primaryColor),
            ),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
          ),
          body: SafeArea(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: adhkars.length + (welcome != null ? 1 : 0),
              itemBuilder: (context, rawIndex) {
                if (welcome != null && rawIndex == 0) {
                  return _EmotionWelcomeBanner(
                    verse: welcome.verse,
                    verseRef: welcome.ref,
                    comfort: welcome.comfort,
                    isNightMode: isNightMode,
                  );
                }
                final index = welcome != null ? rawIndex - 1 : rawIndex;
                final dhikr = adhkars[index];
                return _DuaCard(
                  dhikr: dhikr,
                  dhikrList: adhkars,
                  dhikrIndex: index,
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _EmotionWelcomeBanner extends StatelessWidget {
  final String verse;
  final String verseRef;
  final String comfort;
  final bool isNightMode;

  const _EmotionWelcomeBanner({
    required this.verse,
    required this.verseRef,
    required this.comfort,
    required this.isNightMode,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = isNightMode
        ? const Color(0xFFF6EFE6)
        : const Color(0xFF4D342E);
    final deepGold = isNightMode
        ? const Color(0xFFE6C98A)
        : const Color(0xFFA0793C);
    final secondaryColor = isNightMode
        ? const Color(0xFFD8C7B6)
        : const Color(0xFF7D5F57);
    final goldOuter = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.56)
        : const Color(0xFFC9A66B).withValues(alpha: 0.68);
    final goldSoft = const Color(0xFFE6C98A).withValues(
      alpha: isNightMode ? 0.36 : 0.48,
    );
    final leafColor = isNightMode
        ? const Color(0xFF8FB198)
        : const Color(0xFF7EA085);
    final roseColor = isNightMode
        ? const Color(0xFFD490A6)
        : const Color(0xFFD994AA);
    final sprigGold = isNightMode
        ? const Color(0xFFDAB47B)
        : const Color(0xFFB98B52);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.rtl,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CustomPaint(
                  size: const Size(44, 19),
                  painter: _EmotionSprigPainter(
                    leafColor: leafColor,
                    roseColor: roseColor,
                    goldColor: sprigGold,
                    flip: true,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  verse,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.scheherazade(
                    fontSize: 23,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ).copyWith(height: 1.72),
                ),
                const SizedBox(width: 10),
                CustomPaint(
                  size: const Size(44, 19),
                  painter: _EmotionSprigPainter(
                    leafColor: leafColor,
                    roseColor: roseColor,
                    goldColor: sprigGold,
                    flip: false,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              Container(
                width: 34,
                height: 0.75,
                color: goldOuter.withValues(alpha: 0.55),
              ),
              const SizedBox(width: 8),
              Text(
                verseRef,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTypography.uiBody(
                  fontSize: 11.5,
                  color: secondaryColor.withValues(
                    alpha: isNightMode ? 0.85 : 0.90,
                  ),
                ).copyWith(height: 1.25),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 0.75,
                color: goldOuter.withValues(alpha: 0.55),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            comfort.preventOrphan(),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.arabic(fontSize: 14.5).copyWith(
              color: secondaryColor,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 56, height: 0.9, color: goldSoft),
              const SizedBox(width: 8),
              Transform.rotate(
                angle: 0.785398, // 45 deg diamond
                child: Container(
                  width: 6,
                  height: 6,
                  color: deepGold.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(width: 8),
              Container(width: 56, height: 0.9, color: goldSoft),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmotionSprigPainter extends CustomPainter {
  final Color leafColor;
  final Color roseColor;
  final Color goldColor;
  final bool flip;

  const _EmotionSprigPainter({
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
    canvas.drawCircle(
      Offset(w * 0.89, cy + h * 0.04),
      h * 0.07,
      Paint()..color = goldColor.withValues(alpha: 0.82),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EmotionSprigPainter oldDelegate) =>
      oldDelegate.leafColor != leafColor ||
      oldDelegate.roseColor != roseColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.flip != flip;
}

enum LanguageMode { arabic, english, french, phonetic }

class _DuaCard extends StatefulWidget {
  final Dhikr dhikr;
  final List<Dhikr> dhikrList;
  final int dhikrIndex;

  const _DuaCard({
    required this.dhikr,
    required this.dhikrList,
    required this.dhikrIndex,
  });

  @override
  State<_DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends State<_DuaCard> {
  LanguageMode languageMode = LanguageMode.arabic;

  void _toggleLanguage() {
    setState(() {
      if (languageMode == LanguageMode.arabic) {
        languageMode = LanguageMode.phonetic;
      } else if (languageMode == LanguageMode.phonetic) {
        languageMode = LanguageMode.french;
      } else if (languageMode == LanguageMode.french) {
        languageMode = LanguageMode.english;
      } else {
        languageMode = LanguageMode.arabic;
      }
    });
    // Haptic removed
  }

  String _getDisplayText() {
    switch (languageMode) {
      case LanguageMode.english:
        return widget.dhikr.englishText;
      case LanguageMode.french:
        return widget.dhikr.frenchText;
      case LanguageMode.phonetic:
        return widget.dhikr.phoneticText.isEmpty
            ? "Transcription en cours..."
            : widget.dhikr.phoneticText;
      case LanguageMode.arabic:
        return widget.dhikr.arabicText.preventOrphan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final textColor = isNightMode
            ? const Color(0xFFF5F5DC)
            : const Color(0xFF5D4037);
        const accentColor = Color(0xFFE6C98A);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isNightMode
                ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
                : const Color(0xFFFCF7F4).withValues(alpha: 0.84),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isNightMode
                  ? const Color(0xFFE6C98A).withValues(alpha: 0.65)
                  : const Color(0xFFC9A66B).withValues(alpha: 0.78),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isNightMode
                    ? Colors.black.withValues(alpha: 0.25)
                    : const Color(0xFFC09D63).withValues(alpha: 0.14),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isNightMode
                    ? const Color(0xFFE6C98A).withValues(alpha: 0.24)
                    : const Color(0xFFE6C98A).withValues(alpha: 0.48),
                width: 0.8,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _getDisplayText(),
                  textAlign: TextAlign.center,
                  style:
                      (languageMode == LanguageMode.arabic
                              ? AppTypography.arabic(fontSize: 22)
                              : languageMode == LanguageMode.phonetic
                              ? AppTypography.phonetic(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                )
                              : AppTypography.uiBody(fontSize: 16))
                          .copyWith(
                            color: textColor,
                            height: languageMode == LanguageMode.arabic
                                ? 1.5
                                : 1.3,
                          ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Fadl Dua Button
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.push(
                          context,
                          BookPageRoute(
                            page: DhikrDetailScreen(
                              dhikr: widget.dhikr,
                              dhikrList: widget.dhikrList,
                              initialIndex: widget.dhikrIndex,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.78),
                            width: 1.1,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'فَضْلُ الدُّعَاءِ',
                              style: AppTypography.arabic(fontSize: 12.5)
                                  .copyWith(
                                    color: isNightMode
                                        ? accentColor
                                        : const Color(0xFF7D5F57),
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                            ),
                            const SizedBox(width: 7),
                            VintageScrollSealIcon(
                              size: 19,
                              isNightMode: isNightMode,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Translation Button
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _toggleLanguage,
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.78),
                            width: 1.1,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'تَرْجَمَة',
                              style: AppTypography.arabic(fontSize: 12.5)
                                  .copyWith(
                                    color: isNightMode
                                        ? accentColor
                                        : const Color(0xFF7D5F57),
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                            ),
                            const SizedBox(width: 7),
                            VintageQuillIcon(
                              size: 19,
                              isNightMode: isNightMode,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
