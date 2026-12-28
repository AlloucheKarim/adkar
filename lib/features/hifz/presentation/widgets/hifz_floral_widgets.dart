import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/transitions.dart';
import '../../../quran/presentation/providers/quran_providers.dart';
import '../../../quran/presentation/screens/quran_reader_screen.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../../../quran_audio/presentation/recitation_panel_sheet.dart';
import '../../data/quran_hafs_metadata.dart';
import '../../domain/hifz_models.dart';
import '../providers/hifz_providers.dart';

/// زهرة / ورقة ناعمة تمثّل حالة كل محطة على خريطة الحفظ.
class HifzFlowerBadge extends StatelessWidget {
  final HifzSessionStatus status;
  final QuranThemePalette palette;
  final double size;

  const HifzFlowerBadge({
    super.key,
    required this.status,
    required this.palette,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FlowerStatePainter(
          status: status,
          isNightMode: palette.isNightMode,
        ),
      ),
    );
  }
}

class _FlowerStatePainter extends CustomPainter {
  final HifzSessionStatus status;
  final bool isNightMode;

  const _FlowerStatePainter({
    required this.status,
    required this.isNightMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.44;
    final gold = isNightMode ? const Color(0xFFE8CA92) : const Color(0xFFC59657);
    final rose = isNightMode ? const Color(0xFFD691A7) : const Color(0xFFE8A4BA);
    final roseLight =
        isNightMode ? const Color(0xFFE7B6C6) : const Color(0xFFF6D5E0);
    final sage = isNightMode ? const Color(0xFF7CA586) : const Color(0xFF6B9475);
    final budClosed =
        isNightMode ? const Color(0xFF6C4A51) : const Color(0xFFDDC8CF);
    final skippedColor =
        isNightMode ? const Color(0xFFB38A8A) : const Color(0xFFA98888);

    final bgPaint = Paint()
      ..color = (isNightMode ? const Color(0xFF392326) : const Color(0xFFFFFBF7));
    final ringPaint = Paint()
      ..color = status == HifzSessionStatus.notMemorized
          ? skippedColor.withValues(alpha: 0.65)
          : gold.withValues(
              alpha: status == HifzSessionStatus.pending ? 0.35 : 0.78,
            )
      ..style = PaintingStyle.stroke
      ..strokeWidth = status == HifzSessionStatus.mastered ? 2.0 : 1.3;

    canvas.drawCircle(c, r, bgPaint);
    canvas.drawCircle(c, r, ringPaint);

    switch (status) {
      case HifzSessionStatus.pending:
        // برعم زهري مغلق
        final p = Path()
          ..moveTo(c.dx, c.dy - r * 0.48)
          ..quadraticBezierTo(c.dx + r * 0.34, c.dy, c.dx, c.dy + r * 0.36)
          ..quadraticBezierTo(c.dx - r * 0.34, c.dy, c.dx, c.dy - r * 0.48);
        canvas.drawPath(p, Paint()..color = budClosed);
        final stem = Paint()
          ..color = sage.withValues(alpha: 0.7)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(c.dx, c.dy + r * 0.32),
          Offset(c.dx, c.dy + r * 0.62),
          stem,
        );
      case HifzSessionStatus.notMemorized:
        // برعم مؤجّل بخط لطيف هادئ (دون تعنيف)
        final p = Path()
          ..moveTo(c.dx, c.dy - r * 0.42)
          ..quadraticBezierTo(c.dx + r * 0.32, c.dy, c.dx, c.dy + r * 0.34)
          ..quadraticBezierTo(c.dx - r * 0.32, c.dy, c.dx, c.dy - r * 0.42);
        canvas.drawPath(
          p,
          Paint()..color = skippedColor.withValues(alpha: 0.22),
        );
        canvas.drawPath(
          p,
          Paint()
            ..color = skippedColor.withValues(alpha: 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3,
        );
        canvas.drawLine(
          Offset(c.dx - r * 0.24, c.dy + r * 0.48),
          Offset(c.dx + r * 0.24, c.dy + r * 0.48),
          Paint()
            ..color = skippedColor.withValues(alpha: 0.75)
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round,
        );
      case HifzSessionStatus.inProgress:
        // زهرة وردية في طور التفتّح (3 بتلات)
        for (final angle in [-0.55, 0.0, 0.55]) {
          canvas.save();
          canvas.translate(c.dx, c.dy + r * 0.14);
          canvas.rotate(angle);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(0, -r * 0.25),
              width: r * 0.38,
              height: r * 0.64,
            ),
            Paint()..color = angle == 0 ? rose : roseLight,
          );
          canvas.restore();
        }
        canvas.drawCircle(
          Offset(c.dx, c.dy + r * 0.18),
          r * 0.11,
          Paint()..color = gold,
        );
      case HifzSessionStatus.memorized:
        // زهرة متفتحة (5 بتلات)
        _drawBlossom(canvas, c, r * 0.62, rose, gold, false);
      case HifzSessionStatus.needsReview:
        // ورقة ذهبية
        _drawLeaf(canvas, c, r * 0.66, gold);
      case HifzSessionStatus.reviewing:
        // ورقة خضراء مريمية
        _drawLeaf(canvas, c, r * 0.66, sage);
      case HifzSessionStatus.mastered:
        // زهرة متفتحة بتفاصيل ذهبية
        _drawBlossom(canvas, c, r * 0.66, rose, gold, true);
    }
  }

  void _drawBlossom(
    Canvas canvas,
    Offset c,
    double radius,
    Color petalColor,
    Color centerColor,
    bool goldenTrim,
  ) {
    final petalPaint = Paint()..color = petalColor;
    final trimPaint = Paint()
      ..color = centerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var i = 0; i < 5; i++) {
      final a = (i * 2 * math.pi / 5) - math.pi / 2;
      final pc = Offset(
        c.dx + math.cos(a) * radius * 0.48,
        c.dy + math.sin(a) * radius * 0.48,
      );
      canvas.drawCircle(pc, radius * 0.38, petalPaint);
      if (goldenTrim) canvas.drawCircle(pc, radius * 0.38, trimPaint);
    }
    canvas.drawCircle(c, radius * 0.25, Paint()..color = centerColor);
    if (goldenTrim) {
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 2 + math.pi / 4;
        canvas.drawCircle(
          Offset(c.dx + math.cos(a) * radius * 0.92, c.dy + math.sin(a) * radius * 0.92),
          1.4,
          Paint()..color = centerColor,
        );
      }
    }
  }

  void _drawLeaf(Canvas canvas, Offset c, double radius, Color color) {
    final path = Path()
      ..moveTo(c.dx - radius * 0.48, c.dy + radius * 0.45)
      ..quadraticBezierTo(
        c.dx - radius * 0.46,
        c.dy - radius * 0.42,
        c.dx + radius * 0.52,
        c.dy - radius * 0.48,
      )
      ..quadraticBezierTo(
        c.dx + radius * 0.44,
        c.dy + radius * 0.44,
        c.dx - radius * 0.48,
        c.dy + radius * 0.45,
      );
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.88));
    canvas.drawLine(
      Offset(c.dx - radius * 0.34, c.dy + radius * 0.34),
      Offset(c.dx + radius * 0.3, c.dy - radius * 0.28),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _FlowerStatePainter old) =>
      old.status != status || old.isNightMode != isNightMode;
}

/// حديقة حفظي — حديقة زهور ناعمة تتفتّح تدريجيًا مع المحفوظ الحقيقي.
class HifzGardenWidget extends StatelessWidget {
  final HifzStatistics stats;
  final QuranThemePalette palette;

  const HifzGardenWidget({
    super.key,
    required this.stats,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    const totalPlots = 12;
    final ratio = stats.completionRatio.clamp(0.0, 1.0);
    final bloomed = stats.memorizedAyahs == 0
        ? 0
        : (ratio * totalPlots).ceil().clamp(1, totalPlots);
    final masteredPlots = stats.masteredAyahs == 0
        ? 0
        : ((stats.masteredAyahs / (stats.totalTargetAyahs <= 0 ? 1 : stats.totalTargetAyahs)) * totalPlots)
            .floor()
            .clamp(0, bloomed);

    return QuranDoubleGoldCard(
      palette: palette,
      backgroundColor: palette.softSurface,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.local_florist_rounded, size: 19, color: palette.deepGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'حَدِيقَةُ حِفْظِي',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.header(
                    fontSize: 18,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '$bloomed / $totalPlots',
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: palette.deepGold,
                      ),
                    ),
                  ),
                  Text(
                    ' زهرة',
                    style: AppTypography.uiBody(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.deepGold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // صفّان متوازنان (6 × 2) بدل صف طويل بزهرات منفردة
          Column(
            children: [
              for (var row = 0; row < 2; row++) ...[
                if (row > 0) const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, (col) {
                    final idx = row * 6 + col;
                    final HifzSessionStatus st;
                    if (idx < masteredPlots) {
                      st = HifzSessionStatus.mastered;
                    } else if (idx < bloomed) {
                      st = HifzSessionStatus.memorized;
                    } else if (idx == bloomed && stats.memorizedAyahs > 0) {
                      st = HifzSessionStatus.inProgress;
                    } else {
                      st = HifzSessionStatus.pending;
                    }
                    return AnimatedScale(
                      scale: st == HifzSessionStatus.pending ? 0.92 : 1.0,
                      duration: const Duration(milliseconds: 300),
                      child: HifzFlowerBadge(
                        status: st,
                        palette: palette,
                        size: 38,
                      ),
                    );
                  }),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            bloomed == 0
                ? 'كل آية تحفظينها تُنبت زهرةً في حديقتكِ المباركة.'
                : 'تتفتّح أزهار حديقتكِ مع كل مقطعٍ تحفظينه وتُتقنينه.',
            textAlign: TextAlign.center,
            style: AppTypography.uiBody(
              fontSize: 12,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// إجراءات عملية موحّدة لفتح المصحف أو الاستماع/التكرار أو الاختبار أو التقييم.
class HifzSessionActions {
  HifzSessionActions._();

  /// يفتح المصحف مباشرةً عند الموضع الذي توقّفت عنده المستخدِمة في خطة الحفظ
  /// (الآية التالية لآخر آية محفوظة جزئيًا، أو بداية الجلسة الحالية).
  static Future<void> resumeMushafAtPlanPosition(
    BuildContext context,
    WidgetRef ref,
    HifzPlan plan,
  ) async {
    final session = plan.currentSession;
    int chapterId;
    int verseNumber;
    if (session != null) {
      final partialLast = session.lastMemorizedGlobalAyah;
      if (partialLast != null) {
        final nextGlobal = (partialLast + 1).clamp(1, QuranHafsMetadata.totalAyahs);
        final nextRef = QuranHafsMetadata.fromGlobalAyahId(nextGlobal);
        chapterId = nextRef.chapterId;
        verseNumber = nextRef.verse;
      } else {
        chapterId = session.firstChapterId;
        verseNumber = session.firstVerse;
      }
    } else if (plan.sessions.isNotEmpty) {
      chapterId = plan.sessions.last.firstChapterId;
      verseNumber = plan.sessions.last.firstVerse;
    } else {
      chapterId = plan.target.startChapterId;
      verseNumber = plan.target.startVerse;
    }

    await openMushafForPortion(
      context,
      ref,
      chapterId: chapterId,
      verseNumber: verseNumber,
    );
  }

  static Future<void> openMushafForPortion(
    BuildContext context,
    WidgetRef ref, {
    required int chapterId,
    required int verseNumber,
    bool enableHifzTestMask = false,
  }) async {
    if (enableHifzTestMask) {
      await ref.read(quranReadingSettingsProvider.notifier).setHifzMode(true);
    }
    final chapter =
        await ref.read(quranRepositoryProvider).getChapterById(chapterId);
    if (!context.mounted) return;
    if (chapter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'سورة ${QuranHafsMetadata.surahById(chapterId).nameAr} غير متوفرة محليًا بعد. يمكنكِ مزامنتها من صفحة المزامنة.',
          ),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      BookPageRoute(
        page: QuranReaderScreen(
          chapter: chapter,
          initialVerseKey: '$chapterId:$verseNumber',
        ),
      ),
    );
  }

  static Future<void> openAudioRepeatForSession(
    BuildContext context,
    WidgetRef ref, {
    required HifzSession session,
  }) async {
    if (session.portions.isEmpty) return;
    // تجميع المقاطع حسب السورة مع الحفاظ على الترتيب
    final distinctChapters = <int, ({int startVerse, int endVerse})>{};
    for (final p in session.portions) {
      final existing = distinctChapters[p.chapterId];
      if (existing == null) {
        distinctChapters[p.chapterId] = (
          startVerse: p.startVerse,
          endVerse: p.endVerse,
        );
      } else {
        distinctChapters[p.chapterId] = (
          startVerse: existing.startVerse < p.startVerse
              ? existing.startVerse
              : p.startVerse,
          endVerse: existing.endVerse > p.endVerse
              ? existing.endVerse
              : p.endVerse,
        );
      }
    }
    if (distinctChapters.length == 1) {
      final e = distinctChapters.entries.first;
      await openAudioRepeatForPortion(
        context,
        ref,
        chapterId: e.key,
        startVerse: e.value.startVerse,
        endVerse: e.value.endVerse,
      );
      return;
    }
    // جلسة متعددة السور: إتاحة اختيار السورة بوضوح للاستماع والتكرار
    final chosen = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'اختاري السورة للاستماع والتكرار',
                  style: AppTypography.header(fontSize: 18),
                ),
                const SizedBox(height: 10),
                for (final e in distinctChapters.entries)
                  ListTile(
                    leading: const Icon(Icons.headphones_rounded),
                    title: Text(
                      'سورة ${QuranHafsMetadata.surahById(e.key).nameAr}',
                    ),
                    subtitle: Text(
                      'الآيات ${e.value.startVerse}–${e.value.endVerse}',
                    ),
                    onTap: () => Navigator.pop(ctx, e.key),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    final range = distinctChapters[chosen]!;
    await openAudioRepeatForPortion(
      context,
      ref,
      chapterId: chosen,
      startVerse: range.startVerse,
      endVerse: range.endVerse,
    );
  }

  static Future<void> openAudioRepeatForPortion(
    BuildContext context,
    WidgetRef ref, {
    required int chapterId,
    required int startVerse,
    int? endVerse,
  }) async {
    final chapter =
        await ref.read(quranRepositoryProvider).getChapterById(chapterId);
    if (!context.mounted) return;
    if (chapter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى مزامنة السورة أولًا للاستماع وتكرار الآيات.'),
        ),
      );
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecitationPanelSheet(
        chapter: chapter,
        initialStartVerse: startVerse,
        initialEndVerse: endVerse,
      ),
    );
  }

  static Future<void> openInteractiveHifzTest(
    BuildContext context, {
    required WidgetRef ref,
    required int chapterId,
    required int startVerse,
    required int endVerse,
    String? planId,
    String? sessionId,
  }) async {
    await openMushafForPortion(
      context,
      ref,
      chapterId: chapterId,
      verseNumber: startVerse,
      enableHifzTestMask: true,
    );
  }

  static Future<void> _syncDailyWirdAndNotify(
    BuildContext context,
    WidgetRef ref, {
    required HifzSession session,
    required HifzSessionStatus outcome,
  }) async {
    if (outcome.isValidated) {
      final settings = ref.read(quranReadingSettingsProvider);
      await ref.read(quranRepositoryProvider).recordWirdPageRead(
            pageNumber: session.firstPage,
            verseKey: '${session.firstChapterId}:${session.firstVerse}',
            defaultGoalPages: settings.dailyWirdGoalPages,
            increment: true,
          );
      ref.invalidate(quranTodayWirdProvider);
    }
    if (!context.mounted) return;
    final msg = switch (outcome) {
      HifzSessionStatus.mastered =>
        'ما شاء الله! أُزهر هذا المقطع في حديقة حفظكِ وتم تحديث ورد اليوم.',
      HifzSessionStatus.needsReview =>
        'بارك الله في جهدكِ! سُجِّل محفوظًا وسيُدرَج قريبًا للمراجعة والتثبيت.',
      HifzSessionStatus.notMemorized =>
        'لا بأس يا غالية، تبقى المحطة في مكانها ورُحِّلت الآيات لليوم التالي بهدوء 🤍',
      _ => 'تم حفظ تقدّمكِ الجزئي بهدوء — أكملي متى تيسّر لكِ.',
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// نافذة التقييم الصادق في نهاية كل جلسة: «كيف كان حفظكِ اليوم؟» + تحديد آخر آية.
  static Future<void> showSessionEvaluationSheet(
    BuildContext context,
    WidgetRef ref, {
    required HifzPlan plan,
    required HifzSession session,
    required QuranThemePalette palette,
  }) async {
    // جمع جميع الآيات المتاحة لتحديد التقدّم الجزئي عند الحاجة
    final allGlobals = <int>[];
    for (final p in session.portions) {
      for (var g = p.startGlobal; g <= p.endGlobal; g++) {
        allGlobals.add(g);
      }
    }
    int? selectedPartial =
        session.lastMemorizedGlobalAyah ?? (allGlobals.isNotEmpty ? allGlobals.last : null);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: palette.sheetBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(color: palette.goldBorder),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        HifzFlowerBadge(
                          status: HifzSessionStatus.memorized,
                          palette: palette,
                          size: 38,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'كيف كان حفظكِ اليوم؟',
                                style: AppTypography.header(
                                  fontSize: 20,
                                  color: palette.textPrimary,
                                ),
                              ),
                              Text(
                                session.titleAr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.uiBody(
                                  fontSize: 12,
                                  color: palette.deepGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        QuranCircleIconButton(
                          palette: palette,
                          icon: Icons.close_rounded,
                          size: 34,
                          onTap: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    if (allGlobals.length > 1) ...[
                      const SizedBox(height: 14),
                      Text(
                        'آخر آية أتممتِ حفظها (اختياري عند التوقّف الجزئي)',
                        style: AppTypography.uiBody(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: palette.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: palette.cardBorder),
                        ),
                        child: DropdownButton<int>(
                          value: allGlobals.contains(selectedPartial)
                              ? selectedPartial
                              : allGlobals.last,
                          isExpanded: true,
                          underline: const SizedBox.shrink(),
                          dropdownColor: palette.sheetBackground,
                          iconEnabledColor: palette.deepGold,
                          style: AppTypography.uiBody(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                          items: allGlobals.map((g) {
                            final r = QuranHafsMetadata.fromGlobalAyahId(g);
                            final name =
                                QuranHafsMetadata.surahById(r.chapterId).nameAr;
                            return DropdownMenuItem(
                              value: g,
                              child: Text(
                                'سورة $name • الآية ${r.verse}',
                                style: AppTypography.uiBody(
                                  fontSize: 13.5,
                                  color: palette.textPrimary,
                                ),
                              ),
                            );
                          }).toList(growable: false),
                          onChanged: (v) =>
                              setSheetState(() => selectedPartial = v),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _EvalOptionTile(
                      palette: palette,
                      icon: Icons.verified_rounded,
                      color: palette.sageText,
                      title: 'أتقنتُ الحفظ',
                      subtitle: 'سيُعتمد المقطع ويُجدوَل للمراجعة المتباعدة',
                      onTap: () async {
                        await ref
                            .read(hifzPlansProvider.notifier)
                            .validateSession(
                              planId: plan.id,
                              sessionId: session.id,
                              outcome: HifzSessionStatus.mastered,
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          await _syncDailyWirdAndNotify(
                            context,
                            ref,
                            session: session,
                            outcome: HifzSessionStatus.mastered,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    _EvalOptionTile(
                      palette: palette,
                      icon: Icons.spa_outlined,
                      color: palette.deepGold,
                      title: 'حفظتُ وأحتاج إلى مراجعة',
                      subtitle: 'يُسجَّل محفوظًا مع أولوية قريبة للتثبيت',
                      onTap: () async {
                        await ref
                            .read(hifzPlansProvider.notifier)
                            .validateSession(
                              planId: plan.id,
                              sessionId: session.id,
                              outcome: HifzSessionStatus.needsReview,
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          await _syncDailyWirdAndNotify(
                            context,
                            ref,
                            session: session,
                            outcome: HifzSessionStatus.needsReview,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    _EvalOptionTile(
                      palette: palette,
                      icon: Icons.timelapse_rounded,
                      color: palette.textSecondary,
                      title: 'لم أُكمل بعد',
                      subtitle: 'يُحفَظ تقدّمكِ الجزئي عند الآية المحددة دون ضغط',
                      onTap: () async {
                        final partial = selectedPartial != null &&
                                allGlobals.isNotEmpty &&
                                selectedPartial! < allGlobals.last
                            ? selectedPartial
                            : null;
                        await ref
                            .read(hifzPlansProvider.notifier)
                            .validateSession(
                              planId: plan.id,
                              sessionId: session.id,
                              outcome: HifzSessionStatus.inProgress,
                              partialLastGlobalAyah: partial,
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          await _syncDailyWirdAndNotify(
                            context,
                            ref,
                            session: session,
                            outcome: HifzSessionStatus.inProgress,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    _EvalOptionTile(
                      palette: palette,
                      icon: Icons.event_repeat_rounded,
                      color: palette.isNightMode
                          ? const Color(0xFFBFA0A0)
                          : const Color(0xFF9C7B7B),
                      title: 'لم أحفظ',
                      subtitle:
                          'تبقى المحطة ظاهرةً في الخريطة وتُرحَّل الآيات لليوم التالي',
                      onTap: () async {
                        await ref
                            .read(hifzPlansProvider.notifier)
                            .validateSession(
                              planId: plan.id,
                              sessionId: session.id,
                              outcome: HifzSessionStatus.notMemorized,
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          await _syncDailyWirdAndNotify(
                            context,
                            ref,
                            session: session,
                            outcome: HifzSessionStatus.notMemorized,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EvalOptionTile extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _EvalOptionTile({
    required this.palette,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return QuranDoubleGoldCard(
      palette: palette,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.uiBody(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTypography.uiBody(
                    fontSize: 11.5,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Icon(
              Icons.chevron_left_rounded,
              color: palette.deepGold,
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة مشتركة ومضغوطة للآيات التي علّمتها المستخدِمة للمراجعة أثناء اختبار الحفظ.
/// تختفي تلقائيًا عند عدم وجود أي آية معلّمة.
class HifzFlaggedVersesCard extends ConsumerWidget {
  final QuranThemePalette palette;
  final EdgeInsetsGeometry margin;

  const HifzFlaggedVersesCard({
    super.key,
    required this.palette,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flagged = ref.watch(hifzFlaggedVersesProvider);
    if (flagged.isEmpty) return const SizedBox.shrink();

    final sorted = flagged.toList()..sort();

    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.redAccent.withValues(alpha: 0.45),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.flag_rounded,
                size: 16,
                color: Colors.redAccent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'آيات علّمتِها للمراجعة (${sorted.length})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBody(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(hifzFlaggedVersesProvider.notifier).clear(),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: Text(
                  'مسح الكل',
                  style: AppTypography.uiBody(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: sorted.map((vk) {
              final parts = vk.split(':');
              final chId = int.tryParse(parts.first) ?? 1;
              final vNum = parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) : 1;
              final sName = QuranHafsMetadata.surahById(chId).nameAr;
              return InputChip(
                label: Text(
                  '$sName • $vNum',
                  style: AppTypography.uiBody(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                backgroundColor: palette.softSurface,
                side: BorderSide(
                  color: Colors.redAccent.withValues(alpha: 0.45),
                ),
                deleteIconColor: Colors.redAccent,
                visualDensity: VisualDensity.compact,
                onPressed: () => HifzSessionActions.openMushafForPortion(
                  context,
                  ref,
                  chapterId: chId,
                  verseNumber: vNum,
                ),
                onDeleted: () =>
                    ref.read(hifzFlaggedVersesProvider.notifier).remove(vk),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}
