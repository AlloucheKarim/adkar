import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../../domain/hifz_models.dart';
import '../providers/hifz_providers.dart';
import '../widgets/hifz_floral_widgets.dart';

/// خريطة حفظي — مسار عمودي متموّج بأزهار فينتاج ناعمة + تبديل `الخريطة | القائمة`.
class HifzMapScreen extends ConsumerStatefulWidget {
  final String planId;

  const HifzMapScreen({super.key, required this.planId});

  @override
  ConsumerState<HifzMapScreen> createState() => _HifzMapScreenState();
}

class _HifzMapScreenState extends ConsumerState<HifzMapScreen> {
  bool _isMapMode = true;
  final ScrollController _scrollController = ScrollController();
  bool _autoScrolled = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToCurrentIfNeeded(HifzPlan plan) {
    if (_autoScrolled) return;
    _autoScrolled = true;
    final current = plan.currentSession;
    if (current == null || current.index <= 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final estimatedOffset = (current.index * 76.0) - 100.0;
      _scrollController.animateTo(
        estimatedOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hifzPlansProvider);
    final plan = state.plans.where((p) => p.id == widget.planId).firstOrNull;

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
                    title: 'خَرِيطَةُ حِفْظِي',
                    dividerBottomPadding: 6,
                  ),
                  if (plan == null)
                    Expanded(
                      child: QuranEmptyStateCard(
                        palette: palette,
                        icon: Icons.map_outlined,
                        title: 'الخطة غير متوفرة',
                      ),
                    )
                  else
                    Expanded(
                      child: HifzMapBody(
                        plan: plan,
                        palette: palette,
                        isMapMode: _isMapMode,
                        onToggleMapMode: (next) =>
                            setState(() => _isMapMode = next),
                        scrollController: _scrollController,
                        onReady: () => _scrollToCurrentIfNeeded(plan),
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

/// جسم الخريطة القابل لإعادة الاستخدام داخل التبويب الرئيسي أو الشاشة الكاملة
/// بشريط تحكم واحد مدمج + بطاقات مراجعة رشيقة تميّز جلسات الحفظ الجديدة.
class HifzMapBody extends ConsumerStatefulWidget {
  final HifzPlan plan;
  final QuranThemePalette palette;
  final bool isMapMode;
  final ValueChanged<bool>? onToggleMapMode;
  final VoidCallback? onOpenFullscreen;
  final ScrollController? scrollController;
  final VoidCallback? onReady;

  const HifzMapBody({
    super.key,
    required this.plan,
    required this.palette,
    required this.isMapMode,
    this.onToggleMapMode,
    this.onOpenFullscreen,
    this.scrollController,
    this.onReady,
  });

  @override
  ConsumerState<HifzMapBody> createState() => _HifzMapBodyState();
}

class _HifzMapBodyState extends ConsumerState<HifzMapBody> {
  HifzSessionStatus? _statusFilter;
  bool _showLegend = false;
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final palette = widget.palette;
    widget.onReady?.call();
    final allSessions = plan.sessions;
    if (allSessions.isEmpty) {
      return QuranEmptyStateCard(
        palette: palette,
        icon: Icons.local_florist_outlined,
        title: 'لا توجد محطات في هذه الخطة بعد',
      );
    }

    final sessions = _statusFilter == null
        ? allSessions
        : allSessions
            .where((s) => s.status == _statusFilter)
            .toList(growable: false);
    final currentId = plan.currentSession?.id;

    return Column(
      children: [
        // صف تحكم واحد نظيف ومدمج
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
          child: Row(
            children: [
              if (widget.onToggleMapMode != null) ...[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: palette.goldBorder.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: _CompactModePill(
                              palette: palette,
                              label: 'الخريطة',
                              icon: Icons.route_rounded,
                              selected: widget.isMapMode,
                              onTap: () => widget.onToggleMapMode!(true),
                            ),
                          ),
                          Flexible(
                            child: _CompactModePill(
                              palette: palette,
                              label: 'القائمة',
                              icon: Icons.view_list_rounded,
                              selected: !widget.isMapMode,
                              onTap: () => widget.onToggleMapMode!(false),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ] else
                const Spacer(),
              _ToolbarIconButton(
                palette: palette,
                icon: Icons.local_florist_outlined,
                tooltip: 'دليل الأزهار',
                active: _showLegend,
                onTap: () => setState(() {
                  _showLegend = !_showLegend;
                  if (_showLegend) _showFilters = false;
                }),
              ),
              const SizedBox(width: 6),
              _ToolbarIconButton(
                palette: palette,
                icon: Icons.filter_list_rounded,
                tooltip: 'تصفية حسب الحالة',
                active: _showFilters || _statusFilter != null,
                onTap: () => setState(() {
                  _showFilters = !_showFilters;
                  if (_showFilters) _showLegend = false;
                }),
              ),
              if (widget.onOpenFullscreen != null) ...[
                const SizedBox(width: 6),
                _ToolbarIconButton(
                  palette: palette,
                  icon: Icons.open_in_full_rounded,
                  tooltip: 'ملء الشاشة',
                  active: false,
                  onTap: widget.onOpenFullscreen!,
                ),
              ],
            ],
          ),
        ),
        if (_statusFilter != null && !_showFilters)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Align(
              alignment: Alignment.centerRight,
              child: InputChip(
                label: Text(
                  'الحالة: ${_statusFilter!.labelAr}',
                  style: AppTypography.uiBody(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                backgroundColor: palette.deepGold,
                deleteIconColor: Colors.white,
                visualDensity: VisualDensity.compact,
                onDeleted: () => setState(() => _statusFilter = null),
              ),
            ),
          ),
        if (_showFilters)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.softSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: palette.goldBorder.withValues(alpha: 0.45),
                ),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _FilterChoiceChip(
                    palette: palette,
                    label: 'الكل (${allSessions.length})',
                    selected: _statusFilter == null,
                    onTap: () => setState(() => _statusFilter = null),
                  ),
                  for (final st in HifzSessionStatus.values)
                    _FilterChoiceChip(
                      palette: palette,
                      label: st.labelAr,
                      selected: _statusFilter == st,
                      onTap: () => setState(() => _statusFilter = st),
                    ),
                ],
              ),
            ),
          ),
        if (_showLegend)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: palette.softSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: palette.goldBorder.withValues(alpha: 0.45),
                ),
              ),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: HifzSessionStatus.values.map((st) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HifzFlowerBadge(status: st, palette: palette, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        st.labelAr,
                        style: AppTypography.uiBody(
                          fontSize: 10.5,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  );
                }).toList(growable: false),
              ),
            ),
          ),
        Expanded(
          child: sessions.isEmpty
              ? QuranEmptyStateCard(
                  palette: palette,
                  icon: Icons.filter_list_off_rounded,
                  title: 'لا توجد محطات بهذه الحالة بعد',
                )
              : ListView.builder(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
                  itemCount: sessions.length,
                  itemBuilder: (context, idx) {
                    final s = sessions[idx];
                    final isCurrent = s.id == currentId;
                    final isReview = s.kind != HifzSessionKind.newHifz;
                    final offsetX = widget.isMapMode
                        ? math.sin(idx * 0.9) * (isReview ? 10.0 : 14.0)
                        : 0.0;

                    if (!widget.isMapMode) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: isReview ? 5 : 8),
                        child: isReview
                            ? _ReviewPillCard(
                                palette: palette,
                                plan: plan,
                                session: s,
                              )
                            : _StationCard(
                                palette: palette,
                                plan: plan,
                                session: s,
                                isCurrent: isCurrent,
                              ),
                      );
                    }

                    return SizedBox(
                      height: isReview ? 50 : 88,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _WavySegmentPainter(
                                index: idx,
                                isFirst: idx == 0,
                                isLast: idx == sessions.length - 1,
                                color:
                                    palette.goldBorder.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 48,
                                child: Center(
                                  child: Transform.translate(
                                    offset: Offset(offsetX, 0),
                                    child: isReview
                                        ? Container(
                                            width: 14,
                                            height: 14,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: s.status.isValidated
                                                  ? palette.sageText
                                                  : palette.softSurface,
                                              border: Border.all(
                                                color: palette.goldBorder,
                                                width: 1.4,
                                              ),
                                            ),
                                          )
                                        : HifzFlowerBadge(
                                            status: s.status,
                                            palette: palette,
                                            size: isCurrent ? 46 : 40,
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: isReview
                                    ? _ReviewPillCard(
                                        palette: palette,
                                        plan: plan,
                                        session: s,
                                      )
                                    : _StationCard(
                                        palette: palette,
                                        plan: plan,
                                        session: s,
                                        isCurrent: isCurrent,
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ReviewPillCard extends ConsumerWidget {
  final QuranThemePalette palette;
  final HifzPlan plan;
  final HifzSession session;

  const _ReviewPillCard({
    required this.palette,
    required this.plan,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = session.status.isValidated;
    return Material(
      color: done
          ? palette.sagePastel.withValues(alpha: 0.45)
          : palette.softSurface.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openStationDetailSheet(
          context: context,
          ref: ref,
          palette: palette,
          plan: plan,
          session: session,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: palette.goldBorder.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle_rounded : Icons.spa_outlined,
                size: 14,
                color: done ? palette.sageText : palette.deepGold,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  session.titleAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBody(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              Text(
                formatShortArabicDate(session.scheduledDateIso),
                style: AppTypography.uiBody(
                  fontSize: 10.5,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StationCard extends ConsumerWidget {
  final QuranThemePalette palette;
  final HifzPlan plan;
  final HifzSession session;
  final bool isCurrent;

  const _StationCard({
    required this.palette,
    required this.plan,
    required this.session,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      session.titleAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBody(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  if (isCurrent) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: palette.deepGold,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'الآن',
                        style: TextStyle(fontSize: 9.5, color: Colors.white),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '${session.status.labelAr} • ${formatShortArabicDate(session.status.isValidated ? (session.completedAtIso ?? session.scheduledDateIso) : session.scheduledDateIso)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.uiBody(
                  fontSize: 11,
                  color: session.status.isSkipped
                      ? (palette.isNightMode
                          ? const Color(0xFFC9A6A6)
                          : const Color(0xFF9A7777))
                      : palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Icon(
            Icons.chevron_left_rounded,
            color: palette.deepGold,
            size: 19,
          ),
        ),
      ],
    );

    if (isCurrent) {
      return QuranDoubleGoldCard(
        palette: palette,
        highlighted: true,
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: () => _openStationDetailSheet(
          context: context,
          ref: ref,
          palette: palette,
          plan: plan,
          session: session,
        ),
        child: content,
      );
    }

    return Material(
      color: session.status.isSkipped
          ? palette.softSurface.withValues(alpha: 0.72)
          : palette.cardBackground,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _openStationDetailSheet(
          context: context,
          ref: ref,
          palette: palette,
          plan: plan,
          session: session,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: session.status.isSkipped
                  ? (palette.isNightMode
                      ? const Color(0xFFB38A8A).withValues(alpha: 0.45)
                      : const Color(0xFFA98888).withValues(alpha: 0.45))
                  : palette.goldBorder.withValues(alpha: 0.42),
            ),
          ),
          child: content,
        ),
      ),
    );
  }
}

void _openStationDetailSheet({
  required BuildContext context,
  required WidgetRef ref,
  required QuranThemePalette palette,
  required HifzPlan plan,
  required HifzSession session,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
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
                    status: session.status,
                    palette: palette,
                    size: 44,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.titleAr,
                          style: AppTypography.header(
                            fontSize: 19,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          '${session.kind.labelAr} • ${session.status.labelAr}',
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
              const SizedBox(height: 12),
              Text(
                'التاريخ المجدول: ${formatShortArabicDate(session.scheduledDateIso)} • ${session.totalVerses} آية • صفحة ${session.firstPage}',
                style: AppTypography.uiBody(
                  fontSize: 12.5,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      HifzSessionActions.openMushafForPortion(
                        context,
                        ref,
                        chapterId: session.firstChapterId,
                        verseNumber: session.firstVerse,
                      );
                    },
                    icon: const Icon(Icons.menu_book_rounded, size: 17),
                    label: const Text('فتح المصحف'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.deepGold,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      HifzSessionActions.openAudioRepeatForSession(
                        context,
                        ref,
                        session: session,
                      );
                    },
                    icon: Icon(
                      Icons.headphones_rounded,
                      size: 17,
                      color: palette.deepGold,
                    ),
                    label: const Text('استماع وتكرار'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      HifzSessionActions.openInteractiveHifzTest(
                        context,
                        ref: ref,
                        chapterId: session.firstChapterId,
                        startVerse: session.firstVerse,
                        endVerse: session.portions.isNotEmpty &&
                                session.portions.first.chapterId ==
                                    session.firstChapterId
                            ? session.portions.first.endVerse
                            : session.firstVerse,
                        planId: plan.id,
                        sessionId: session.id,
                      );
                    },
                    icon: Icon(
                      Icons.visibility_off_outlined,
                      size: 17,
                      color: palette.deepGold,
                    ),
                    label: const Text('اختبار تفاعلي'),
                  ),
                  if (session.kind == HifzSessionKind.newHifz) ...[
                    ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await ref
                            .read(hifzPlansProvider.notifier)
                            .validateSession(
                              planId: plan.id,
                              sessionId: session.id,
                              outcome: HifzSessionStatus.memorized,
                            );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'ما شاء الله! تم تسجيل الحفظ وتحديث تاريخ الإتمام المتوقع.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('تمّ الحفظ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.sageText,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        HifzSessionActions.showSessionEvaluationSheet(
                          context,
                          ref,
                          plan: plan,
                          session: session,
                          palette: palette,
                        );
                      },
                      icon: Icon(
                        Icons.tune_rounded,
                        size: 17,
                        color: palette.deepGold,
                      ),
                      label: const Text('تقييم مفصّل'),
                    ),
                  ] else
                    ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await ref
                            .read(hifzPlansProvider.notifier)
                            .validateSession(
                              planId: plan.id,
                              sessionId: session.id,
                              outcome: HifzSessionStatus.mastered,
                            );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'بارك الله فيكِ! تم تسجيل المراجعة.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('تمّت المراجعة'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.sageText,
                        foregroundColor: Colors.white,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _WavySegmentPainter extends CustomPainter {
  final int index;
  final bool isFirst;
  final bool isLast;
  final Color color;

  const _WavySegmentPainter({
    required this.index,
    required this.isFirst,
    required this.isLast,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // في واجهة RTL، تقع الزهرة في الجهة اليمنى عند مركز العمود (8 + 24 = 32 من اليمين)
    final centerX = size.width - 32.0;
    final currX = centerX + math.sin(index * 0.9) * 12.0;
    final prevX = centerX + math.sin((index - 1) * 0.9) * 12.0;
    final nextX = centerX + math.sin((index + 1) * 0.9) * 12.0;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (!isFirst) {
      final top = Path()
        ..moveTo((prevX + currX) / 2, 0)
        ..quadraticBezierTo(currX, size.height * 0.25, currX, size.height * 0.5);
      canvas.drawPath(top, paint);
    }
    if (!isLast) {
      final bot = Path()
        ..moveTo(currX, size.height * 0.5)
        ..quadraticBezierTo(
          currX,
          size.height * 0.75,
          (currX + nextX) / 2,
          size.height,
        );
      canvas.drawPath(bot, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavySegmentPainter old) =>
      old.index != index || old.color != color;
}

class _CompactModePill extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CompactModePill({
    required this.palette,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? palette.deepGold : Colors.transparent,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : palette.deepGold,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBody(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : palette.textPrimary,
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

class _ToolbarIconButton extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  const _ToolbarIconButton({
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? palette.deepGold : palette.softSurface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active
                    ? palette.deepGold
                    : palette.goldBorder.withValues(alpha: 0.48),
              ),
            ),
            child: Icon(
              icon,
              size: 17,
              color: active ? Colors.white : palette.deepGold,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChoiceChip extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChoiceChip({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: AppTypography.uiBody(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : palette.textPrimary,
        ),
      ),
      selected: selected,
      selectedColor: palette.deepGold,
      backgroundColor: palette.cardBackground,
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: selected ? palette.deepGold : palette.cardBorder,
      ),
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onTap(),
    );
  }
}
