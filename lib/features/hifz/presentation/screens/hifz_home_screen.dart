import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../core/transitions.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../../../shared/share_card_sheet.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../../domain/hifz_models.dart';
import '../../services/hifz_progress_service.dart';
import '../../services/hifz_review_scheduler.dart';
import '../providers/hifz_providers.dart';
import '../widgets/hifz_floral_widgets.dart';
import 'hifz_heart_tab.dart';
import 'hifz_map_screen.dart';
import 'hifz_wizard_screen.dart';

/// المساحة المبسّطة بملء الشاشة لختمة الحفظ: « رحلتي مع القرآن ».
/// 3 أقسام واضحة لا تنقطع على الشاشات الصغيرة: اليوم • الخريطة • تقدّمي.
class HifzHomeScreen extends ConsumerStatefulWidget {
  const HifzHomeScreen({super.key});

  @override
  ConsumerState<HifzHomeScreen> createState() => _HifzHomeScreenState();
}

class _HifzHomeScreenState extends ConsumerState<HifzHomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final TabController _tabController;
  bool _inlineMapMode = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(hifzPlansProvider.notifier).refreshForNewDay();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  void _openWizard({HifzPlan? editPlan}) {
    Navigator.push(
      context,
      BookPageRoute(page: HifzWizardScreen(existingPlanToEdit: editPlan)),
    );
  }

  void _openPlansSheet(QuranThemePalette palette) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (ctx, modalRef, _) {
          final st = modalRef.watch(hifzPlansProvider);
          final selectedId = st.selectedPlan?.id;
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.78,
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              decoration: BoxDecoration(
                color: palette.sheetBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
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
                        Icon(
                          Icons.bookmarks_outlined,
                          size: 20,
                          color: palette.deepGold,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'خطط الحفظ (${st.plans.length})',
                            style: AppTypography.header(
                              fontSize: 20,
                              color: palette.textPrimary,
                            ),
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
                    const SizedBox(height: 12),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: st.plans.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final p = st.plans[idx];
                          final isSelected = p.id == selectedId;
                          final prog = HifzProgressService.progressForPlan(p);
                          return _SoftCard(
                            palette: palette,
                            highlighted: isSelected,
                            onTap: () {
                              modalRef
                                  .read(hifzPlansProvider.notifier)
                                  .selectPlan(p.id);
                              Navigator.pop(ctx);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        p.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.uiBody(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (p.paused)
                                      _StatusBadge(
                                        label: 'متوقفة',
                                        bg: palette.cardBorder,
                                        fg: palette.textPrimary,
                                      )
                                    else if (isSelected)
                                      _StatusBadge(
                                        label: 'النشطة',
                                        bg: palette.deepGold,
                                        fg: Colors.white,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${p.target.summaryAr} • ${p.schedule.paceSummaryAr}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBody(
                                    fontSize: 11.5,
                                    color: palette.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: LinearProgressIndicator(
                                    value: prog.completionRatio,
                                    minHeight: 6,
                                    backgroundColor: palette.cardBorder,
                                    valueColor: AlwaysStoppedAnimation(
                                      palette.deepGold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      textDirection: TextDirection.ltr,
                                      children: [
                                        Text(
                                          '${prog.memorizedAyahs}',
                                          style: AppTypography.phonetic(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: palette.deepGold,
                                          ),
                                        ),
                                        Text(
                                          ' / ',
                                          style: AppTypography.phonetic(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: palette.deepGold,
                                          ),
                                        ),
                                        Text(
                                          '${prog.totalAyahs}',
                                          style: AppTypography.phonetic(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: palette.deepGold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (prog.estimatedFinishDateIso != null) ...[
                                      Text(
                                        '  •  الإتمام: ${formatShortArabicDate(prog.estimatedFinishDateIso!)}',
                                        style: AppTypography.uiBody(
                                          fontSize: 11,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: p.paused ? 'استئناف' : 'إيقاف مؤقت',
                                      icon: Icon(
                                        p.paused
                                            ? Icons.play_arrow_rounded
                                            : Icons.pause_rounded,
                                        color: palette.deepGold,
                                        size: 20,
                                      ),
                                      onPressed: () => modalRef
                                          .read(hifzPlansProvider.notifier)
                                          .togglePause(p.id),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'تعديل وإعادة تنظيم',
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        color: palette.deepGold,
                                        size: 19,
                                      ),
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        _openWizard(editPlan: p);
                                      },
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'حذف الخطة',
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color: palette.textSecondary,
                                        size: 19,
                                      ),
                                      onPressed: () async {
                                        final confirmed =
                                            await showDialog<bool>(
                                          context: ctx,
                                          builder: (dCtx) => Directionality(
                                            textDirection: TextDirection.rtl,
                                            child: AlertDialog(
                                              backgroundColor:
                                                  palette.sheetBackground,
                                              title: Text(
                                                'حذف الخطة؟',
                                                style: AppTypography.header(
                                                  fontSize: 19,
                                                  color: palette.textPrimary,
                                                ),
                                              ),
                                              content: Text(
                                                'سيتم حذف خطة «${p.name}» مع جدولها وتقدّمها نهائيًا.',
                                                style: AppTypography.uiBody(
                                                  fontSize: 13.5,
                                                  color: palette.textSecondary,
                                                ),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(dCtx, false),
                                                  child: const Text('إلغاء'),
                                                ),
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.redAccent,
                                                    foregroundColor:
                                                        Colors.white,
                                                  ),
                                                  onPressed: () =>
                                                      Navigator.pop(dCtx, true),
                                                  child: const Text('حذف'),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                        if (confirmed == true) {
                                          await modalRef
                                              .read(hifzPlansProvider.notifier)
                                              .deletePlan(p.id);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openWizard();
                      },
                      icon: const Icon(Icons.add_rounded, size: 19),
                      label: const Text('إنشاء خطة حفظ جديدة'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.deepGold,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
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

  void _openReviewSettingsSheet(QuranThemePalette palette, String planId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (ctx, modalRef, _) {
          final plan = modalRef
              .watch(hifzPlansProvider)
              .plans
              .where((p) => p.id == planId)
              .firstOrNull;
          if (plan == null) return const SizedBox.shrink();

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
              decoration: BoxDecoration(
                color: palette.sheetBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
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
                        Icon(Icons.tune_rounded, color: palette.deepGold, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'إعدادات المراجعة المتباعدة',
                            style: AppTypography.header(
                              fontSize: 19,
                              color: palette.textPrimary,
                            ),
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
                    const SizedBox(height: 8),
                    Text(
                      'اختاري الفترات التي تُذكّركِ فيها الخطة بمراجعة كل مقطع حفظتِه:',
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: const [1, 3, 7, 14, 21, 30].map((d) {
                        final active =
                            plan.schedule.reviewIntervalsDays.contains(d);
                        final label = switch (d) {
                          1 => 'بعد يوم',
                          3 => 'بعد 3 أيام',
                          7 => 'بعد أسبوع',
                          14 => 'بعد أسبوعين',
                          21 => 'بعد 3 أسابيع',
                          30 => 'بعد شهر',
                          _ => 'بعد $d يومًا',
                        };
                        return FilterChip(
                          label: Text(
                            label,
                            style: AppTypography.uiBody(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color:
                                  active ? Colors.white : palette.textPrimary,
                            ),
                          ),
                          selected: active,
                          selectedColor: palette.deepGold,
                          backgroundColor: palette.softSurface,
                          side: BorderSide(
                            color:
                                active ? palette.deepGold : palette.cardBorder,
                          ),
                          checkmarkColor: Colors.white,
                          visualDensity: VisualDensity.compact,
                          onSelected: (checked) {
                            final next = [...plan.schedule.reviewIntervalsDays];
                            if (checked) {
                              if (!next.contains(d)) next.add(d);
                            } else if (next.length > 1) {
                              next.remove(d);
                            }
                            next.sort();
                            modalRef
                                .read(hifzPlansProvider.notifier)
                                .updateReviewSettings(
                                  planId: plan.id,
                                  reviewIntervalsDays: next,
                                );
                          },
                        );
                      }).toList(growable: false),
                    ),
                    const SizedBox(height: 12),
                    _StepperRow(
                      palette: palette,
                      label: 'المراجعة الدورية كل:',
                      valueText: '${plan.schedule.periodicReviewIntervalDays} يوم',
                      onMinus: plan.schedule.periodicReviewIntervalDays <= 7
                          ? null
                          : () => modalRef
                              .read(hifzPlansProvider.notifier)
                              .updateReviewSettings(
                                planId: plan.id,
                                periodicReviewIntervalDays:
                                    plan.schedule.periodicReviewIntervalDays -
                                        7,
                              ),
                      onPlus: () => modalRef
                          .read(hifzPlansProvider.notifier)
                          .updateReviewSettings(
                            planId: plan.id,
                            periodicReviewIntervalDays:
                                plan.schedule.periodicReviewIntervalDays + 7,
                          ),
                    ),
                    const SizedBox(height: 4),
                    _StepperRow(
                      palette: palette,
                      label: 'الحد الأقصى للمراجعات يوميًا:',
                      valueText: '${plan.schedule.maxDailyReviews}',
                      onMinus: plan.schedule.maxDailyReviews <= 1
                          ? null
                          : () => modalRef
                              .read(hifzPlansProvider.notifier)
                              .updateReviewSettings(
                                planId: plan.id,
                                maxDailyReviews:
                                    plan.schedule.maxDailyReviews - 1,
                              ),
                      onPlus: () => modalRef
                          .read(hifzPlansProvider.notifier)
                          .updateReviewSettings(
                            planId: plan.id,
                            maxDailyReviews:
                                plan.schedule.maxDailyReviews + 1,
                          ),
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

  @override
  Widget build(BuildContext context) {
    final hifzState = ref.watch(hifzPlansProvider);
    final activePlan = hifzState.selectedPlan;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: ScaffoldWithBackground(
            body: SafeArea(
              child: Column(
                children: [
                  QuranVintageHeader(
                    palette: palette,
                    title: 'رِحْلَتِي مَعَ الْقُرْآنِ',
                    fontSize: 25,
                    dividerBottomPadding: 6,
                    trailing: activePlan != null
                        ? QuranCircleIconButton(
                            palette: palette,
                            icon: Icons.edit_outlined,
                            tooltip: 'تعديل الخطة',
                            onTap: () => _openWizard(editPlan: activePlan),
                          )
                        : QuranCircleIconButton(
                            palette: palette,
                            icon: Icons.add_rounded,
                            tooltip: 'خطة حفظ جديدة',
                            onTap: () => _openWizard(),
                          ),
                  ),
                  // 4 أقسام رئيسية واضحة ومتوازنة بدون تمرير أفقي (قلبي متاح دائمًا حتى دون خطة نشطة)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: palette.cardBackground.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: palette.goldBorder.withValues(alpha: 0.6),
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        dividerHeight: 0,
                        indicator: BoxDecoration(
                          color: palette.deepGold,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: Colors.white,
                        unselectedLabelColor: palette.textPrimary,
                        labelPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        labelStyle: AppTypography.uiBody(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                        unselectedLabelStyle: AppTypography.uiBody(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        tabs: const [
                          Tab(height: 36, text: 'اليوم'),
                          Tab(height: 36, text: 'الخريطة'),
                          Tab(height: 36, text: 'تقدّمي'),
                          Tab(height: 36, text: 'قلبي'),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        if (!hifzState.loaded)
                          Center(
                            child: CircularProgressIndicator(
                              color: palette.deepGold,
                            ),
                          )
                        else if (hifzState.plans.isEmpty)
                          _buildEmptyPlanState(palette)
                        else
                          _buildTodayTab(palette, hifzState, activePlan!),
                        if (!hifzState.loaded)
                          Center(
                            child: CircularProgressIndicator(
                              color: palette.deepGold,
                            ),
                          )
                        else if (hifzState.plans.isEmpty)
                          _buildEmptyPlanState(palette)
                        else
                          _buildMapTab(palette, activePlan!),
                        if (!hifzState.loaded)
                          Center(
                            child: CircularProgressIndicator(
                              color: palette.deepGold,
                            ),
                          )
                        else if (hifzState.plans.isEmpty)
                          _buildEmptyPlanState(palette)
                        else
                          _buildProgressTab(palette, hifzState),
                        const HifzHeartTab(),
                      ],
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

  Widget _buildEmptyPlanState(QuranThemePalette palette) {
    return QuranEmptyStateCard(
      palette: palette,
      icon: Icons.local_florist_outlined,
      title: 'ابدئي رحلتكِ مع حفظ كتاب الله',
      subtitle:
          'صمّمي خطة حفظ مخصّصة بسكينة وهدوء: اختاري السور أو الأجزاء أو الأحزاب، الوتيرة اليومية أو الأسبوعية، وأيام المراجعة والراحة.',
      action: ElevatedButton.icon(
        onPressed: () => _openWizard(),
        icon: const Icon(
          Icons.auto_awesome_rounded,
          size: 18,
        ),
        label: const Text('إنشاء خطة حفظ جديدة'),
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.deepGold,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  // -------------------- 1. اليوم (الخطة النشطة + ورد اليوم + المراجعات المستحقة) --------------------
  Widget _buildTodayTab(
    QuranThemePalette palette,
    HifzState hifzState,
    HifzPlan plan,
  ) {
    final prog = HifzProgressService.progressForPlan(plan);
    final current = plan.currentSession;
    final cats = HifzReviewScheduler.categorize(plan);
    final allReviews = [...plan.reviews]
      ..sort((a, b) => a.dueDateIso.compareTo(b.dueDateIso));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      children: [
        // بطاقة الخطة النشطة مع مبدّل الخطط وتاريخ الإتمام المتوقع مباشرةً
        QuranDoubleGoldCard(
          palette: palette,
          highlighted: true,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  HifzFlowerBadge(
                    status: plan.isCompleted
                        ? HifzSessionStatus.mastered
                        : (prog.memorizedAyahs > 0
                            ? HifzSessionStatus.inProgress
                            : HifzSessionStatus.pending),
                    palette: palette,
                    size: 46,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _openPlansSheet(palette),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    plan.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.header(
                                      fontSize: 18.5,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: palette.deepGold,
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${plan.schedule.paceSummaryAr} • ',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.uiBody(
                                      fontSize: 11.5,
                                      color: palette.deepGold,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  textDirection: TextDirection.ltr,
                                  children: [
                                    Text(
                                      '${prog.memorizedAyahs}',
                                      style: AppTypography.phonetic(
                                        fontSize: 11.5,
                                        color: palette.deepGold,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      ' / ',
                                      style: AppTypography.phonetic(
                                        fontSize: 11.5,
                                        color: palette.deepGold,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${prog.totalAyahs}',
                                      style: AppTypography.phonetic(
                                        fontSize: 11.5,
                                        color: palette.deepGold,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  ' آية',
                                  style: AppTypography.uiBody(
                                    fontSize: 11.5,
                                    color: palette.deepGold,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(prog.completionRatio * 100).round()}%',
                    style: AppTypography.phonetic(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: palette.deepGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: prog.completionRatio,
                  minHeight: 7,
                  backgroundColor: palette.cardBorder,
                  valueColor: AlwaysStoppedAnimation(palette.deepGold),
                ),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Icon(
                    Icons.flag_outlined,
                    size: 14,
                    color: palette.deepGold,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      prog.estimatedFinishDateIso != null
                          ? 'تاريخ الإتمام المتوقع: ${formatShortArabicDate(prog.estimatedFinishDateIso!)}'
                          : 'مبارك لكِ! اكتملت جميع جلسات الحفظ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBody(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                  if (hifzState.plans.length > 1)
                    InkWell(
                      onTap: () => _openPlansSheet(palette),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          'تبديل (${hifzState.plans.length})',
                          style: AppTypography.uiBody(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: palette.deepGold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        // رسالة الغياب اللطيفة دون أي تعنيف أو مضاعفة عبء
        if (plan.hasMissedSessions) ...[
          const SizedBox(height: 12),
          _SoftCard(
            palette: palette,
            backgroundColor: palette.roseWash,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'لا بأس يا غالية، يمكنكِ دائمًا العودة إلى رحلتكِ مع القرآن 🤍',
                  style: AppTypography.uiBody(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ).copyWith(height: 1.5),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        await ref
                            .read(hifzPlansProvider.notifier)
                            .reorganizePlan(
                              planId: plan.id,
                              resumeDateIso: todayIso(),
                            );
                        if (mounted) {
                          final updatedPlan = ref
                                  .read(hifzPlansProvider)
                                  .plans
                                  .where((p) => p.id == plan.id)
                                  .firstOrNull ??
                              plan;
                          await HifzSessionActions.resumeMushafAtPlanPosition(
                            context,
                            ref,
                            updatedPlan,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.deepGold,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('متابعة الحفظ من حيث توقفتُ'),
                    ),
                    OutlinedButton(
                      onPressed: () => _openWizard(editPlan: plan),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: palette.goldBorder),
                        foregroundColor: palette.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('إعادة تنظيم الخطة'),
                    ),
                    OutlinedButton(
                      onPressed: () => ref
                          .read(hifzPlansProvider.notifier)
                          .dedicateTodayToReview(plan.id),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: palette.goldBorder),
                        foregroundColor: palette.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('تخصيص اليوم للمراجعة'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        // ورد الحفظ الجديد
        _SectionTitle(
          palette: palette,
          title: 'ورد الحفظ اليوم',
          icon: Icons.menu_book_rounded,
        ),
        const SizedBox(height: 6),
        if (plan.isCompleted)
          QuranEmptyStateCard(
            palette: palette,
            icon: Icons.celebration_outlined,
            title: 'مبارك لكِ! أتممتِ حفظ هذه الخطة',
            subtitle: 'واصلي التثبيت والمراجعة من قسم المراجعة أدناه.',
          )
        else if (current != null)
          _DailyPortionCard(
            palette: palette,
            plan: plan,
            session: current,
          ),
        const SizedBox(height: 16),
        // قسم المراجعة والتثبيت المدمج (بدون تكرار تبويب منفصل!)
        Row(
          children: [
            Expanded(
              child: _SectionTitle(
                palette: palette,
                title: 'المراجعة والتثبيت',
                icon: Icons.spa_outlined,
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'إعدادات المراجعة المتباعدة',
              onPressed: () => _openReviewSettingsSheet(palette, plan.id),
              icon: Icon(
                Icons.tune_rounded,
                size: 19,
                color: palette.deepGold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        _ReviewBucket(
          palette: palette,
          plan: plan,
          title: 'مراجعة الأمس',
          reviews: cats.yesterday,
        ),
        _ReviewBucket(
          palette: palette,
          plan: plan,
          title: 'المراجعة القريبة',
          reviews: cats.recent,
        ),
        _ReviewBucket(
          palette: palette,
          plan: plan,
          title: 'المراجعة البعيدة',
          reviews: cats.distant,
        ),
        _ReviewBucket(
          palette: palette,
          plan: plan,
          title: 'التثبيت',
          reviews: cats.consolidation,
        ),
        if (cats.yesterday.isEmpty &&
            cats.recent.isEmpty &&
            cats.distant.isEmpty &&
            cats.consolidation.isEmpty)
          _SoftCard(
            palette: palette,
            backgroundColor: palette.softSurface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  allReviews.isEmpty
                      ? 'لا توجد مراجعات مستحقة اليوم. ستظهر تلقائيًا بعد تثبيت أول جلسة حفظ.'
                      : 'لا توجد مراجعات مستحقة اليوم. المراجعة القادمة: ${formatShortArabicDate(allReviews.first.dueDateIso)}.',
                  textAlign: TextAlign.center,
                  style: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary,
                  ).copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        HifzFlaggedVersesCard(
          palette: palette,
          margin: const EdgeInsets.only(top: 12),
        ),
      ],
    );
  }

  // -------------------- 2. الخريطة (شريط تحكم واحد مدمج) --------------------
  Widget _buildMapTab(QuranThemePalette palette, HifzPlan plan) {
    return HifzMapBody(
      plan: plan,
      palette: palette,
      isMapMode: _inlineMapMode,
      onToggleMapMode: (next) => setState(() => _inlineMapMode = next),
      onOpenFullscreen: () => Navigator.push(
        context,
        BookPageRoute(page: HifzMapScreen(planId: plan.id)),
      ),
    );
  }

  // -------------------- 3. تقدّمي (حديقة حفظي + إحصائياتي) --------------------
  Widget _buildProgressTab(QuranThemePalette palette, HifzState state) {
    final stats = state.globalStats;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      children: [
        HifzGardenWidget(stats: stats, palette: palette),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ShareCardSheet.show(
                context,
                text:
                    'بحمد الله أتممتُ حفظ ${stats.memorizedAyahs} آية • ${stats.completedSurahs} سورة • ${stats.memorizedJuz} جزء\nنسبة الإنجاز: ${(stats.completionRatio * 100).round()}%',
                sourceLabel: 'اللهم ثبّت القرآن في قلبي واجعله نورًا لدربي',
                badgeLabel: 'رِحْلَتِي مَعَ الْقُرْآنِ',
              );
            },
            icon: const Icon(Icons.share_rounded, size: 17),
            label: Text(
              'مشاركة إنجازي',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.uiBody(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.deepGold,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                vertical: 11,
                horizontal: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (stats.estimatedFinishDateIso != null) ...[
          _SoftCard(
            palette: palette,
            backgroundColor: palette.softSurface,
            child: Row(
              children: [
                Icon(Icons.flag_outlined, color: palette.deepGold, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'تاريخ الإتمام المتوقع:',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.uiBody(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    formatShortArabicDate(stats.estimatedFinishDateIso!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.left,
                    style: AppTypography.uiBody(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.deepGold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        // ثنائي «المحفوظ / المتبقي» الواضح (Option 1) مع بقاء حديقة حفظي بالأعلى
        Row(
          children: [
            Expanded(
              child: _SoftCard(
                palette: palette,
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: palette.sageText,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'المحفوظ',
                          style: AppTypography.uiBody(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: palette.sageText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _countWithWord(
                        stats.memorizedAyahs,
                        singular: 'آية',
                        dual: 'آيتان',
                        plural: 'آيات',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBody(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '• ${_countWithWord(stats.masteredAyahs, singular: 'آية متقنة', dual: 'آيتان متقنتان', plural: 'آيات متقنة')}\n'
                      '• ${_countWithWord(stats.memorizedPages, singular: 'صفحة', dual: 'صفحتان', plural: 'صفحات')}\n'
                      '• ${_countWithWord(stats.activeDays, singular: 'يوم حفظ', dual: 'يوما حفظ', plural: 'أيام حفظ')}',
                      style: AppTypography.uiBody(
                        fontSize: 11,
                        color: palette.textSecondary,
                      ).copyWith(height: 1.55),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SoftCard(
                palette: palette,
                backgroundColor: palette.softSurface,
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.timelapse_rounded,
                          size: 16,
                          color: palette.deepGold,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'المتبقي',
                          style: AppTypography.uiBody(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: palette.deepGold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _countWithWord(
                        stats.remainingAyahs,
                        singular: 'آية',
                        dual: 'آيتان',
                        plural: 'آيات',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBody(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '• ${_countWithWord(stats.remainingPages, singular: 'صفحة', dual: 'صفحتان', plural: 'صفحات')}\n'
                      '• ${_countWithWord(stats.remainingSessions, singular: 'جلسة', dual: 'جلستان', plural: 'جلسات')}\n'
                      '• ${_countWithWord(stats.remainingDays, singular: 'يوم', dual: 'يومان', plural: 'أيام')}',
                      style: AppTypography.uiBody(
                        fontSize: 11,
                        color: palette.textSecondary,
                      ).copyWith(height: 1.55),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // شريط تقدّم موحّد مع نسبة الإنجاز والإتقان باتجاه LTR صحيح للأرقام
        _SoftCard(
          palette: palette,
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'تقدّم الخطة',
                      style: AppTypography.uiBody(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${stats.memorizedAyahs} / ${stats.totalTargetAyahs}',
                      style: AppTypography.phonetic(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: palette.deepGold,
                      ),
                    ),
                  ),
                  Text(
                    ' آية (${(stats.completionRatio * 100).round()}%)',
                    style: AppTypography.uiBody(
                      fontSize: 11.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: stats.completionRatio,
                  minHeight: 8,
                  backgroundColor: palette.cardBorder.withValues(alpha: 0.55),
                  valueColor: AlwaysStoppedAnimation(palette.deepGold),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MiniMetricColumn(
                      palette: palette,
                      value: '${(stats.masteryRatio * 100).round()}%',
                      label: 'نسبة الإتقان',
                      icon: Icons.verified_outlined,
                    ),
                  ),
                  _VerticalHairline(palette: palette),
                  Expanded(
                    child: _MiniMetricColumn(
                      palette: palette,
                      value: '${stats.completedSurahs}',
                      label: 'سورة مكتملة',
                      icon: Icons.auto_stories_rounded,
                    ),
                  ),
                  _VerticalHairline(palette: palette),
                  Expanded(
                    child: _MiniMetricColumn(
                      palette: palette,
                      value: '${stats.memorizedAthman}',
                      label: 'ثمن محفوظ',
                      icon: Icons.grid_view_rounded,
                    ),
                  ),
                  _VerticalHairline(palette: palette),
                  Expanded(
                    child: _MiniMetricColumn(
                      palette: palette,
                      value: '${stats.pendingReviews}',
                      label: 'مراجعة اليوم',
                      icon: Icons.repeat_rounded,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Divider(
                  height: 1,
                  color: palette.goldBorder.withValues(alpha: 0.25),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _MiniMetricColumn(
                      palette: palette,
                      value: '${stats.memorizedAhzab}',
                      label: 'حزب محفوظ',
                      icon: Icons.menu_book_rounded,
                    ),
                  ),
                  _VerticalHairline(palette: palette),
                  Expanded(
                    child: _MiniMetricColumn(
                      palette: palette,
                      value: '${stats.memorizedJuz}',
                      label: 'جزء محفوظ',
                      icon: Icons.bookmark_added_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _countWithWord(
    int count, {
    required String singular,
    required String dual,
    required String plural,
  }) {
    if (count == 2) return dual;
    if (count >= 3 && count <= 10) return '$count $plural';
    return '$count $singular';
  }
}

class _SoftCard extends StatelessWidget {
  final QuranThemePalette palette;
  final Widget child;
  final Color? backgroundColor;
  final bool highlighted;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const _SoftCard({
    required this.palette,
    required this.child,
    this.backgroundColor,
    this.highlighted = false,
    this.padding = const EdgeInsets.all(13),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Material(
      color: backgroundColor ?? palette.cardBackground,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: highlighted
                  ? palette.deepGold
                  : palette.goldBorder.withValues(alpha: 0.42),
              width: highlighted ? 1.4 : 1.0,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _StatusBadge({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final String valueText;
  final VoidCallback? onMinus;
  final VoidCallback onPlus;

  const _StepperRow({
    required this.palette,
    required this.label,
    required this.valueText,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 12.5,
              color: palette.textPrimary,
            ),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(
            Icons.remove_circle_outline_rounded,
            color: onMinus == null ? palette.cardBorder : palette.deepGold,
          ),
          onPressed: onMinus,
        ),
        Text(
          valueText,
          style: AppTypography.uiBody(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: palette.deepGold,
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.add_circle_outline_rounded, color: palette.deepGold),
          onPressed: onPlus,
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final QuranThemePalette palette;
  final String title;
  final IconData icon;

  const _SectionTitle({
    required this.palette,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: palette.deepGold),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.uiBody(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyPortionCard extends ConsumerWidget {
  final QuranThemePalette palette;
  final HifzPlan plan;
  final HifzSession session;

  const _DailyPortionCard({
    required this.palette,
    required this.plan,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final endVerse = session.portions.isNotEmpty &&
            session.portions.first.chapterId == session.firstChapterId
        ? session.portions.first.endVerse
        : null;

    return QuranDoubleGoldCard(
      palette: palette,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HifzFlowerBadge(
                status: session.status,
                palette: palette,
                size: 42,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.titleAr,
                      style: AppTypography.uiBody(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      '${session.totalVerses} آية • صفحة ${session.firstPage} • ${formatShortArabicDate(session.scheduledDateIso)}',
                      style: AppTypography.uiBody(
                        fontSize: 11.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // صف الأدوات السريعة
          Row(
            children: [
              Expanded(
                child: _QuickActionPill(
                  palette: palette,
                  icon: Icons.menu_book_rounded,
                  label: 'المصحف',
                  onTap: () => HifzSessionActions.openMushafForPortion(
                    context,
                    ref,
                    chapterId: session.firstChapterId,
                    verseNumber: session.firstVerse,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickActionPill(
                  palette: palette,
                  icon: Icons.headphones_rounded,
                  label: 'استماع',
                  onTap: () => HifzSessionActions.openAudioRepeatForSession(
                    context,
                    ref,
                    session: session,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickActionPill(
                  palette: palette,
                  icon: Icons.visibility_off_outlined,
                  label: 'اختبار',
                  onTap: () => HifzSessionActions.openInteractiveHifzTest(
                    context,
                    ref: ref,
                    chapterId: session.firstChapterId,
                    startVerse: session.firstVerse,
                    endVerse: endVerse ?? session.firstVerse,
                    planId: plan.id,
                    sessionId: session.id,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // زر الإنجاز الأساسي بضغطة واحدة + تقييم مفصّل جانبي
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await ref.read(hifzPlansProvider.notifier).validateSession(
                          planId: plan.id,
                          sessionId: session.id,
                          outcome: HifzSessionStatus.memorized,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'ما شاء الله! تم تسجيل حفظ اليوم وجدولة المراجعة تلقائيًا.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('تمّ الحفظ'),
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
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => HifzSessionActions.showSessionEvaluationSheet(
                  context,
                  ref,
                  plan: plan,
                  session: session,
                  palette: palette,
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: palette.goldBorder),
                  foregroundColor: palette.textPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('تقييم مفصّل'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionPill({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.softSurface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: palette.goldBorder.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: palette.deepGold),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBody(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewBucket extends StatelessWidget {
  final QuranThemePalette palette;
  final HifzPlan plan;
  final String title;
  final List<HifzReview> reviews;

  const _ReviewBucket({
    required this.palette,
    required this.plan,
    required this.title,
    required this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTypography.uiBody(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: palette.deepGold,
            ),
          ),
          const SizedBox(height: 6),
          for (final rev in reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ReviewActionCard(palette: palette, plan: plan, review: rev),
            ),
        ],
      ),
    );
  }
}

class _ReviewActionCard extends ConsumerWidget {
  final QuranThemePalette palette;
  final HifzPlan plan;
  final HifzReview review;

  const _ReviewActionCard({
    required this.palette,
    required this.plan,
    required this.review,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = review.portions.isNotEmpty ? review.portions.first : null;

    return _SoftCard(
      palette: palette,
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HifzFlowerBadge(
                status: review.isConsolidated
                    ? HifzSessionStatus.mastered
                    : HifzSessionStatus.reviewing,
                palette: palette,
                size: 34,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.titleAr,
                      style: AppTypography.uiBody(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      'الموعد: ${formatShortArabicDate(review.dueDateIso)} • ${review.isConsolidated ? 'مثبّت' : 'قيد التثبيت'}',
                      style: AppTypography.uiBody(
                        fontSize: 11,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (first != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'فتح المصحف',
                  icon: Icon(
                    Icons.menu_book_rounded,
                    color: palette.deepGold,
                    size: 19,
                  ),
                  onPressed: () => HifzSessionActions.openMushafForPortion(
                    context,
                    ref,
                    chapterId: first.chapterId,
                    verseNumber: first.startVerse,
                    enableHifzTestMask: true,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: HifzReviewRating.values.map((rating) {
              // إبراز التقييم فقط إن كان مُسجَّلًا اليوم حتى لا يبدو تقييم أمس نشطًا غدًا
              final selected =
                  review.isReviewedToday && review.lastRating == rating;
              return ActionChip(
                label: Text(
                  rating.labelAr,
                  style: AppTypography.uiBody(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : (rating == HifzReviewRating.forgotten
                            ? Colors.redAccent
                            : (rating == HifzReviewRating.mastered
                                ? palette.sageText
                                : palette.textPrimary)),
                  ),
                ),
                backgroundColor: selected
                    ? (rating == HifzReviewRating.forgotten
                        ? Colors.redAccent
                        : palette.deepGold)
                    : palette.softSurface,
                side: BorderSide(
                  color: selected ? palette.deepGold : palette.cardBorder,
                ),
                onPressed: () =>
                    ref.read(hifzPlansProvider.notifier).rateReview(
                          planId: plan.id,
                          reviewId: review.id,
                          rating: rating,
                        ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _MiniMetricColumn extends StatelessWidget {
  final QuranThemePalette palette;
  final String value;
  final String label;
  final IconData icon;

  const _MiniMetricColumn({
    required this.palette,
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: palette.deepGold.withValues(alpha: 0.85)),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.phonetic(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.uiBody(
            fontSize: 10.5,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _VerticalHairline extends StatelessWidget {
  final QuranThemePalette palette;

  const _VerticalHairline({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0.8,
      height: 34,
      color: palette.goldBorder.withValues(alpha: 0.28),
    );
  }
}
