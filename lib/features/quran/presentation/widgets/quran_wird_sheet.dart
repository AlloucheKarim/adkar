import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../core/transitions.dart';
import '../../../hifz/domain/hifz_models.dart';
import '../../../hifz/presentation/providers/hifz_providers.dart';
import '../../../hifz/presentation/screens/hifz_home_screen.dart';
import '../../../hifz/presentation/widgets/hifz_floral_widgets.dart';
import '../../../hifz/services/hifz_progress_service.dart';
import '../providers/quran_providers.dart';
import '../widgets/quran_theme_palette.dart';
import '../widgets/quran_vintage_chrome.dart';

/// نافذة أنيقة ومبسّطة تضم فقط:
/// 1. `الورد اليومي` مع زر واضح لإنهاء قراءة اليوم.
/// 2. `ختمة الحفظ • رِحْلَتِي مَعَ الْقُرْآنِ` مع زر مباشر لإنهاء حفظ اليوم.
class QuranWirdSheet extends ConsumerWidget {
  final int? currentPage;
  final String? currentVerseKey;
  final ValueChanged<int>? onOpenPage;

  const QuranWirdSheet({
    super.key,
    this.currentPage,
    this.currentVerseKey,
    this.onOpenPage,
  });

  static const List<({int pages, String label})> _goalPresets = [
    (pages: 1, label: 'صفحة'),
    (pages: 2, label: 'صفحتان'),
    (pages: 4, label: '4 ص'),
    (pages: 10, label: 'نصف جزء'),
    (pages: 20, label: 'جزء'),
  ];

  Future<void> _completeTodayWird(
    BuildContext context,
    WidgetRef ref, {
    required int currentRead,
    required int goalPages,
  }) async {
    final repo = ref.read(quranRepositoryProvider);
    if (currentVerseKey != null) {
      final chId = int.tryParse(currentVerseKey!.split(':').first);
      if (chId != null) {
        await repo.saveReadingProgress(
          chapterId: chId,
          verseKey: currentVerseKey!,
        );
      }
    }
    await repo.completeTodayWird(
      goalPages: goalPages,
      pageNumber: currentPage,
      verseKey: currentVerseKey,
    );
    ref.invalidate(quranReadingProgressProvider);
    ref.invalidate(quranTodayWirdProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ما شاء الله! تم إنهاء ورد اليوم.'),
        ),
      );
    }
  }

  Future<void> _confirmAndResetTodayWird(
    BuildContext context,
    WidgetRef ref, {
    required QuranThemePalette palette,
    required int goalPages,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: palette.sheetBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: palette.goldBorder),
          ),
          title: Text(
            'إعادة ضبط عدّاد اليوم؟',
            style: AppTypography.header(
              fontSize: 19,
              color: palette.textPrimary,
            ),
          ),
          content: Text(
            'سيتم إرجاع عدّاد ورد اليوم إلى 0 مع الإبقاء على هدفكِ اليومي ($goalPages صفحة).',
            style: AppTypography.uiBody(
              fontSize: 13,
              color: palette.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'إلغاء',
                style: AppTypography.uiBody(
                  fontSize: 13,
                  color: palette.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.deepGold,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('إعادة ضبط'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      await ref
          .read(quranRepositoryProvider)
          .resetTodayWird(defaultGoalPages: goalPages);
      ref.invalidate(quranTodayWirdProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تمت إعادة ضبط عدّاد ورد اليوم إلى 0.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wirdAsync = ref.watch(quranTodayWirdProvider);
    final hifzState = ref.watch(hifzPlansProvider);
    final activePlan = hifzState.selectedPlan;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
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
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      QuranGoldMedallion(
                        palette: palette,
                        icon: Icons.auto_awesome_rounded,
                        size: 38,
                        iconSize: 19,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'الْوِرْدُ الْيَوْمِيُّ',
                          style: AppTypography.thuluth(
                            fontSize: 24,
                            color: palette.textPrimary,
                          ).copyWith(height: 1.2),
                        ),
                      ),
                      QuranCircleIconButton(
                        palette: palette,
                        icon: Icons.close_rounded,
                        size: 34,
                        tooltip: 'إغلاق',
                        onTap: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ---------------- 1. الورد اليومي ----------------
                          wirdAsync.when(
                            loading: () => Center(
                              heightFactor: 2,
                              child: CircularProgressIndicator(
                                color: palette.deepGold,
                              ),
                            ),
                            error: (_, _) => const SizedBox.shrink(),
                            data: (wird) {
                              final goal = wird.goalPages.clamp(1, 60);
                              final done = wird.pagesRead >= goal;
                              final progress =
                                  (wird.pagesRead / goal).clamp(0.0, 1.0);

                              return QuranDoubleGoldCard(
                                palette: palette,
                                highlighted: !done,
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          done
                                              ? Icons.check_circle_rounded
                                              : Icons.menu_book_rounded,
                                          size: 19,
                                          color: done
                                              ? palette.sageText
                                              : palette.deepGold,
                                        ),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: Text(
                                            done
                                                ? 'ما شاء الله، أتممتِ ورد اليوم'
                                                : 'الورد اليومي',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.uiBody(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (wird.streakDays > 0) ...[
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: palette.accentGold
                                                  .withValues(alpha: 0.22),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              '${wird.streakDays} يوم',
                                              style: AppTypography.uiBody(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w600,
                                                color: palette.deepGold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            done
                                                ? '$goal / $goal'
                                                : '${wird.pagesRead} / $goal',
                                            style: AppTypography.phonetic(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: done
                                                  ? palette.sageText
                                                  : palette.deepGold,
                                            ),
                                          ),
                                        ),
                                        if (wird.pagesRead > 0)
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            constraints: const BoxConstraints(
                                              minWidth: 28,
                                              minHeight: 28,
                                            ),
                                            padding: const EdgeInsets.only(
                                              right: 4,
                                            ),
                                            tooltip: 'إعادة ضبط عدّاد اليوم',
                                            icon: Icon(
                                              Icons.restart_alt_rounded,
                                              size: 18,
                                              color: palette.textSecondary,
                                            ),
                                            onPressed: () =>
                                                _confirmAndResetTodayWird(
                                              context,
                                              ref,
                                              palette: palette,
                                              goalPages: goal,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 7.5,
                                        backgroundColor: palette.cardBorder,
                                        valueColor: AlwaysStoppedAnimation(
                                          done
                                              ? palette.sageText
                                              : palette.deepGold,
                                        ),
                                      ),
                                    ),
                                    if (done && wird.pagesRead > goal) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        'إجمالي الصفحات المقروءة اليوم: ${wird.pagesRead} صفحة',
                                        style: AppTypography.uiBody(
                                          fontSize: 11.2,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 12),
                                    // زر واضح لإنهاء قراءة الورد اليوم
                                    if (!done)
                                      ElevatedButton.icon(
                                        onPressed: () => _completeTodayWird(
                                          context,
                                          ref,
                                          currentRead: wird.pagesRead,
                                          goalPages: goal,
                                        ),
                                        icon: const Icon(
                                          Icons.check_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'إنهاء قراءة الورد اليوم',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: palette.deepGold,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                      )
                                    else if (currentPage != null)
                                      OutlinedButton.icon(
                                        onPressed: () async {
                                          final repo = ref
                                              .read(quranRepositoryProvider);
                                          if (currentVerseKey != null) {
                                            final chId = int.tryParse(
                                              currentVerseKey!.split(':').first,
                                            );
                                            if (chId != null) {
                                              await repo.saveReadingProgress(
                                                chapterId: chId,
                                                verseKey: currentVerseKey!,
                                              );
                                            }
                                          }
                                          await repo.recordWirdPageRead(
                                            pageNumber: currentPage!,
                                            verseKey: currentVerseKey,
                                            defaultGoalPages: goal,
                                            increment: true,
                                          );
                                          ref.invalidate(
                                            quranReadingProgressProvider,
                                          );
                                          ref.invalidate(quranTodayWirdProvider);
                                        },
                                        icon: Icon(
                                          Icons.add_rounded,
                                          size: 17,
                                          color: palette.deepGold,
                                        ),
                                        label: Text(
                                          'تسجيل قراءة ص $currentPage',
                                          style: AppTypography.uiBody(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: palette.textPrimary,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: palette.goldBorder,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 9,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 10),
                                    // اختيار الهدف اليومي بضغطة واحدة
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: _goalPresets.map((preset) {
                                        final selected = goal == preset.pages;
                                        return ChoiceChip(
                                          label: Text(
                                            preset.label,
                                            style: AppTypography.uiBody(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: selected
                                                  ? Colors.white
                                                  : palette.textPrimary,
                                            ),
                                          ),
                                          selected: selected,
                                          selectedColor: palette.deepGold,
                                          backgroundColor: palette.softSurface,
                                          checkmarkColor: Colors.white,
                                          side: BorderSide(
                                            color: selected
                                                ? palette.deepGold
                                                : palette.cardBorder,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          onSelected: (_) async {
                                            await ref
                                                .read(quranRepositoryProvider)
                                                .setWirdGoal(preset.pages);
                                            ref.invalidate(
                                              quranTodayWirdProvider,
                                            );
                                          },
                                        );
                                      }).toList(growable: false),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          // ---------------- 2. الحفظ (رحلتي مع القرآن) ----------------
                          Row(
                            children: [
                              QuranGoldMedallion(
                                palette: palette,
                                icon: Icons.local_florist_outlined,
                                size: 32,
                                iconSize: 17,
                              ),
                              const SizedBox(width: 9),
                              Text(
                                'الْحِفْظُ',
                                style: AppTypography.thuluth(
                                  fontSize: 22,
                                  color: palette.textPrimary,
                                ).copyWith(height: 1.2),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _HifzQuickCard(
                            palette: palette,
                            plan: activePlan,
                            onOpenHifz: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(page: const HifzHomeScreen()),
                              );
                            },
                            onResumeHifz: activePlan == null
                                ? null
                                : () async {
                                    await HifzSessionActions
                                        .resumeMushafAtPlanPosition(
                                      context,
                                      ref,
                                      activePlan,
                                    );
                                  },
                            onCompleteTodayHifz: activePlan?.currentSession ==
                                    null
                                ? null
                                : () async {
                                    final session = activePlan!.currentSession!;
                                    await ref
                                        .read(hifzPlansProvider.notifier)
                                        .validateSession(
                                          planId: activePlan.id,
                                          sessionId: session.id,
                                          outcome: HifzSessionStatus.memorized,
                                        );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'ما شاء الله! تم إنهاء حفظ اليوم وجدولة المراجعة تلقائيًا.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HifzQuickCard extends StatelessWidget {
  final QuranThemePalette palette;
  final HifzPlan? plan;
  final VoidCallback onOpenHifz;
  final VoidCallback? onResumeHifz;
  final VoidCallback? onCompleteTodayHifz;

  const _HifzQuickCard({
    required this.palette,
    required this.plan,
    required this.onOpenHifz,
    this.onResumeHifz,
    this.onCompleteTodayHifz,
  });

  @override
  Widget build(BuildContext context) {
    if (plan == null) {
      return QuranDoubleGoldCard(
        palette: palette,
        borderRadius: 18,
        padding: const EdgeInsets.all(14),
        onTap: onOpenHifz,
        child: Row(
          children: [
            QuranGoldMedallion(
              palette: palette,
              icon: Icons.local_florist_outlined,
              size: 42,
              iconSize: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ختمة الحفظ • رِحْلَتِي مَعَ الْقُرْآنِ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.uiBody(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'ابدئي خطة حفظ مخصّصة مع خريطة ومراجعة متباعدة',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

    final activePlan = plan!;
    final prog = HifzProgressService.progressForPlan(activePlan);
    final current = activePlan.currentSession;

    return QuranDoubleGoldCard(
      palette: palette,
      borderRadius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onOpenHifz,
            child: Row(
              children: [
                HifzFlowerBadge(
                  status: activePlan.isCompleted
                      ? HifzSessionStatus.mastered
                      : (prog.memorizedAyahs > 0
                          ? HifzSessionStatus.inProgress
                          : HifzSessionStatus.pending),
                  palette: palette,
                  size: 40,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ختمة الحفظ • ${activePlan.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBody(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        current != null
                            ? 'ورد اليوم: ${current.titleAr}'
                            : 'مبارك لكِ! أتممتِ حفظ هذه الخطة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBody(
                          fontSize: 11.5,
                          color: palette.deepGold,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(prog.completionRatio * 100).round()}%',
                  style: AppTypography.phonetic(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.deepGold,
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 19,
                    color: palette.deepGold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: prog.completionRatio,
              minHeight: 7,
              backgroundColor: palette.cardBorder,
              valueColor: AlwaysStoppedAnimation(palette.sageText),
            ),
          ),
          const SizedBox(height: 12),
          // أزرار مباشرة: إنهاء حفظ اليوم + متابعة الحفظ في المصحف + فتح رحلتي
          Row(
            children: [
              if (onResumeHifz != null && !activePlan.isCompleted) ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onResumeHifz,
                    icon: const Icon(Icons.menu_book_rounded, size: 16),
                    label: const Text(
                      'متابعة الحفظ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.deepGold,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (onCompleteTodayHifz != null && !activePlan.isCompleted) ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onCompleteTodayHifz,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text(
                      'إنهاء حفظ اليوم',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.sageText,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              OutlinedButton(
                onPressed: onOpenHifz,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: palette.goldBorder),
                  foregroundColor: palette.textPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('رحلتي'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
