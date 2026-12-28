import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../domain/hifz_heart_models.dart';
import '../providers/hifz_heart_providers.dart';
import '../widgets/hifz_heart_painter.dart';
import '../widgets/hifz_heart_sheets.dart';

/// تبويب « قلبي » المستقل بالكامل عن خطط الحفظ اليومية.
/// يضم القلب التشريحي التفاعلي (114 سورة) مع التكبير، البحث، التحديد المتعدد،
/// تخصيص الألوان، الإحصاءات، التهنئة عند الإتمام، ومشاركة صورة 9:16.
class HifzHeartTab extends ConsumerStatefulWidget {
  const HifzHeartTab({super.key});

  @override
  ConsumerState<HifzHeartTab> createState() => _HifzHeartTabState();
}

class _HifzHeartTabState extends ConsumerState<HifzHeartTab>
    with TickerProviderStateMixin {
  final TransformationController _transformCtrl = TransformationController();
  late final AnimationController _fillAnimCtrl;
  late final AnimationController _zoomAnimCtrl;
  late final AnimationController _celebrationCtrl;

  Animation<Matrix4>? _zoomAnim;
  Map<int, Color> _fromColors = const {};
  Map<int, Color> _toColors = const {};
  int? _highlightedSurah;
  Timer? _highlightTimer;
  double _currentScale = 1.0;
  Size _heartBoxSize = Size.zero;
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _fillAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    )..value = 1.0;
    _zoomAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(() {
        if (_zoomAnim != null) {
          _transformCtrl.value = _zoomAnim!.value;
        }
      });
    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    _transformCtrl.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    final s = _transformCtrl.value.getMaxScaleOnAxis();
    if ((s - _currentScale).abs() > 0.03 && mounted) {
      setState(() => _currentScale = s);
    }
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _transformCtrl.removeListener(_onTransformChanged);
    _transformCtrl.dispose();
    _fillAnimCtrl.dispose();
    _zoomAnimCtrl.dispose();
    _celebrationCtrl.dispose();
    super.dispose();
  }

  Map<int, Color> _buildTargetColors(HifzHeartState state, bool isNight) {
    final baseIvory =
        isNight ? const Color(0xFFF6EFE4) : const Color(0xFFFFFDF8);
    return {
      for (var i = 1; i <= 114; i++)
        i: state.isMemorized(i) ? state.displayColorFor(i) : baseIvory,
    };
  }

  void _animateFillTransition(
    Map<int, Color> previous,
    Map<int, Color> next,
  ) {
    _fromColors = Map<int, Color>.from(previous);
    _toColors = Map<int, Color>.from(next);
    _fillAnimCtrl.forward(from: 0.0);
  }

  Map<int, Color> _currentInterpolatedColors(
    HifzHeartState state,
    bool isNight,
  ) {
    final target = _buildTargetColors(state, isNight);
    if (_fillAnimCtrl.value >= 0.999 || _fromColors.isEmpty) {
      return target;
    }
    final t = Curves.easeInOutCubic.transform(_fillAnimCtrl.value);
    return {
      for (var i = 1; i <= 114; i++)
        i: Color.lerp(_fromColors[i] ?? target[i], _toColors[i] ?? target[i], t) ??
            target[i]!,
    };
  }

  void _animateToMatrix(Matrix4 end) {
    _zoomAnim = Matrix4Tween(begin: _transformCtrl.value, end: end).animate(
      CurvedAnimation(parent: _zoomAnimCtrl, curve: Curves.easeOutCubic),
    );
    _zoomAnimCtrl.forward(from: 0.0);
  }

  void _resetZoom() {
    _animateToMatrix(Matrix4.identity());
  }

  void _handleDoubleTap() {
    if (_currentScale > 1.25) {
      _resetZoom();
      return;
    }
    final pos = _doubleTapDetails?.localPosition ??
        Offset(_heartBoxSize.width / 2, _heartBoxSize.height / 2);
    const targetScale = 2.4;
    final tx = pos.dx - pos.dx * targetScale;
    final ty = pos.dy - pos.dy * targetScale;
    final m = Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(targetScale, targetScale, 1, 1);
    _animateToMatrix(m);
  }

  void _focusOnSurah(HeartLayoutData layout, int surahNumber) {
    final geom = layout.byNumber(surahNumber);
    if (geom == null || _heartBoxSize.isEmpty) return;

    final fitScale = math.min(
      _heartBoxSize.width / layout.viewBoxWidth,
      _heartBoxSize.height / layout.viewBoxHeight,
    );
    final dx = (_heartBoxSize.width - layout.viewBoxWidth * fitScale) / 2;
    final dy = (_heartBoxSize.height - layout.viewBoxHeight * fitScale) / 2;
    final targetPt = Offset(
      dx + geom.labelX * fitScale,
      dy + geom.labelY * fitScale,
    );

    const zoom = 2.8;
    var tx = _heartBoxSize.width / 2 - targetPt.dx * zoom;
    var ty = _heartBoxSize.height / 2 - targetPt.dy * zoom;
    tx = tx.clamp(-_heartBoxSize.width * (zoom - 1), 0.0);
    ty = ty.clamp(-_heartBoxSize.height * (zoom - 1), 0.0);

    final matrix = Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(zoom, zoom, 1, 1);
    _animateToMatrix(matrix);
    _flashHighlight(surahNumber);
  }

  void _flashHighlight(int surahNumber) {
    _highlightTimer?.cancel();
    setState(() => _highlightedSurah = surahNumber);
    _highlightTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _highlightedSurah = null);
    });
  }

  void _showBarakahSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 2200),
          backgroundColor: const Color(0xFF6B5349),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Text(
            text,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: AppTypography.uiBody(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFFFFDF8),
            ),
          ),
        ),
      );
  }

  void _triggerCelebration() {
    _celebrationCtrl.forward(from: 0.0);
    showHeartCompletionDialog(context);
  }

  Future<void> _onTapHeart(
    TapUpDetails details,
    HeartLayoutData layout,
    HifzHeartState heartState,
    bool isNight,
  ) async {
    if (_heartBoxSize.isEmpty) return;
    final scenePoint = _transformCtrl.toScene(details.localPosition);
    final hitSurah = HifzHeartPainter.hitTestSurah(
      localPosition: scenePoint,
      widgetSize: _heartBoxSize,
      layout: layout,
    );
    if (hitSurah == null) return;

    _flashHighlight(hitSurah);
    final prevColors = _buildTargetColors(heartState, isNight);
    final notifier = ref.read(hifzHeartProvider.notifier);

    await HeartSurahActionSheet.show(
      context,
      surahNumber: hitSurah,
      record: heartState.recordFor(hitSurah),
      defaultColorHex: heartState.activeColorHex,
      colorMode: heartState.colorMode,
      onMarkMemorized: (hex) async {
        final completedAll = await notifier.markMemorized(
          surahNumber: hitSurah,
          colorHex: hex,
        );
        final nextState = ref.read(hifzHeartProvider);
        _animateFillTransition(prevColors, _buildTargetColors(nextState, isNight));
        if (completedAll && mounted) {
          _triggerCelebration();
        } else {
          _showBarakahSnack('بارك الله فيكِ وثبّت حفظكِ 🌸');
        }
      },
      onChangeColor: (hex) async {
        await notifier.updateSurahColor(surahNumber: hitSurah, colorHex: hex);
        if (heartState.colorMode == HeartColorMode.unified) {
          await notifier.setColorMode(HeartColorMode.multi);
        }
        final nextState = ref.read(hifzHeartProvider);
        _animateFillTransition(prevColors, _buildTargetColors(nextState, isNight));
      },
      onChangeDate: (date) async {
        await notifier.updateMemorizedDate(
          surahNumber: hitSurah,
          memorizedAt: date,
        );
      },
      onUnmark: () async {
        await notifier.unmarkSurah(hitSurah);
        final nextState = ref.read(hifzHeartProvider);
        _animateFillTransition(prevColors, _buildTargetColors(nextState, isNight));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNight = ThemeService().isNightMode;
    final palette = QuranThemePalette(isNight);
    final heartState = ref.watch(hifzHeartProvider);
    final layoutAsync = ref.watch(hifzHeartLayoutProvider);

    return layoutAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator(color: palette.deepGold),
      ),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'تعذّر تحميل رسم القلب حاليًا. حاولي إعادة فتح الصفحة.',
            textAlign: TextAlign.center,
            style: AppTypography.uiBody(color: palette.textSecondary),
          ),
        ),
      ),
      data: (layout) => Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // A. Titre principal en calligraphie arabe
                Text(
                  'قَلْبِي بِالْقُرْآنِ يَحْيَا',
                  textAlign: TextAlign.center,
                  style: AppTypography.thuluth(
                    fontSize: 28,
                    color: palette.textPrimary,
                  ),
                ),
                // B. Basmala en doré
                Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: AppTypography.uthmanicHafs(
                    fontSize: 18,
                    color: palette.deepGold,
                  ),
                ),
                const SizedBox(height: 4),
                // C. Invocation centrée
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Text(
                    'اللَّهُمَّ اجْعَلِ الْقُرْآنَ الْعَظِيمَ رَبِيعَ قَلْبِي،\nوَنُورَ صَدْرِي، وَجَلَاءَ حُزْنِي، وَذَهَابَ هَمِّي',
                    textAlign: TextAlign.center,
                    style: AppTypography.scheherazade(
                      fontSize: 15.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),

                // D. Le grand cœur anatomique interactif (92-95% largeur, sans grosse carte blanche)
                FractionallySizedBox(
                  widthFactor: 0.96,
                  child: AspectRatio(
                    aspectRatio: layout.viewBoxWidth / layout.viewBoxHeight,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        _heartBoxSize =
                            Size(constraints.maxWidth, constraints.maxHeight);
                        return Stack(
                          children: [
                            // Composition florale aquarelle délicate derrière le cœur
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: HeartFloralBackdropPainter(
                                    isNight: isNight,
                                  ),
                                ),
                              ),
                            ),
                            // Zone interactive zoomable et cliquable
                            Positioned.fill(
                              child: GestureDetector(
                                onDoubleTapDown: (d) => _doubleTapDetails = d,
                                onDoubleTap: _handleDoubleTap,
                                onTapUp: (d) => _onTapHeart(
                                  d,
                                  layout,
                                  heartState,
                                  isNight,
                                ),
                                child: InteractiveViewer(
                                  transformationController: _transformCtrl,
                                  minScale: 1.0,
                                  maxScale: 4.5,
                                  boundaryMargin: const EdgeInsets.all(20),
                                  clipBehavior: Clip.none,
                                  child: AnimatedBuilder(
                                    animation: Listenable.merge(
                                      [_fillAnimCtrl, _celebrationCtrl],
                                    ),
                                    builder: (context, _) {
                                      final glow = heartState.memorizedCount ==
                                              114
                                          ? (0.45 +
                                              0.45 *
                                                  math.sin(
                                                    _celebrationCtrl.value *
                                                        math.pi,
                                                  ))
                                          : 0.0;
                                      return CustomPaint(
                                        painter: HifzHeartPainter(
                                          layout: layout,
                                          fillColors:
                                              _currentInterpolatedColors(
                                            heartState,
                                            isNight,
                                          ),
                                          highlightedSurah: _highlightedSurah,
                                          isNight: isNight,
                                          glowStrength: glow,
                                        ),
                                        child: const SizedBox.expand(),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            // Icône de recherche discrète
                            Positioned(
                              top: 6,
                              left: 4,
                              child: _FloatingMiniTool(
                                palette: palette,
                                icon: Icons.search_rounded,
                                tooltip: 'بحث عن سورة',
                                onTap: () => HeartSearchSheet.show(
                                  context,
                                  state: heartState,
                                  onPickSurah: (id) =>
                                      _focusOnSurah(layout, id),
                                ),
                              ),
                            ),
                            // Bouton discret de réinitialisation du zoom (visible quand zoomé)
                            if (_currentScale > 1.08)
                              Positioned(
                                top: 6,
                                right: 4,
                                child: _FloatingMiniTool(
                                  palette: palette,
                                  icon: Icons.zoom_out_map_rounded,
                                  tooltip: 'إعادة الضبط',
                                  onTap: _resetZoom,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // E. Petite instruction
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: Text(
                    'اضغطي على اسم السورة لتلوينها بعد إتمام حفظها',
                    textAlign: TextAlign.center,
                    style: AppTypography.uiBody(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                // F. Palette de couleurs personnalisable + mode unifié / varié
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: _HeartPaletteBar(
                    palette: palette,
                    heartState: heartState,
                    onModeChanged: (mode) {
                      final prev = _buildTargetColors(heartState, isNight);
                      ref.read(hifzHeartProvider.notifier).setColorMode(mode);
                      final next = _buildTargetColors(
                        heartState.copyWith(colorMode: mode),
                        isNight,
                      );
                      _animateFillTransition(prev, next);
                    },
                    onColorPicked: (hex) {
                      final prev = _buildTargetColors(heartState, isNight);
                      ref.read(hifzHeartProvider.notifier).setActiveColor(hex);
                      if (heartState.colorMode == HeartColorMode.unified) {
                        final next = _buildTargetColors(
                          heartState.copyWith(activeColorHex: hex),
                          isNight,
                        );
                        _animateFillTransition(prev, next);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Option discrète « تحديد عدة سور »
                TextButton.icon(
                  onPressed: () {
                    final prev = _buildTargetColors(heartState, isNight);
                    HeartMultiSelectSheet.show(
                      context,
                      initialState: heartState,
                      onConfirm: (ids, hex, recolorExisting) async {
                        final notifier = ref.read(hifzHeartProvider.notifier);
                        if (recolorExisting &&
                            heartState.colorMode == HeartColorMode.unified) {
                          await notifier.setActiveColor(hex);
                        }
                        final res = await notifier.applyBatchSelection(
                          selectedSurahs: ids,
                          colorHex: hex,
                          recolorExisting: recolorExisting,
                        );
                        final nextState = ref.read(hifzHeartProvider);
                        _animateFillTransition(
                          prev,
                          _buildTargetColors(nextState, isNight),
                        );
                        if (res.justCompletedAll && mounted) {
                          _triggerCelebration();
                        } else if (res.addedCount > 0) {
                          _showBarakahSnack(
                            'بارك الله فيكِ وثبّت حفظكِ 🌸',
                          );
                        } else if (res.removedCount > 0) {
                          _showBarakahSnack('تمّ تحديث قلبكِ بنجاح');
                        }
                      },
                    );
                  },
                  icon: Icon(
                    Icons.checklist_rounded,
                    size: 16,
                    color: palette.deepGold,
                  ),
                  label: Text(
                    'تحديد عدة سور',
                    style: AppTypography.uiBody(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: palette.deepGold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // G. Suivi de progression : « مَا حَفِظْتُ مِنْ كِتَابِ اللَّهِ »
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: _HeartStatsSection(
                    palette: palette,
                    state: heartState,
                  ),
                ),
                const SizedBox(height: 14),

                // H. Bouton de partage discret « مشاركة قلبي »
                OutlinedButton.icon(
                  onPressed: () => HeartShareSheet.show(
                    context,
                    layout: layout,
                    state: heartState,
                  ),
                  icon: Icon(
                    Icons.ios_share_rounded,
                    size: 16,
                    color: palette.deepGold,
                  ),
                  label: Text(
                    'مشاركة قلبي',
                    style: AppTypography.uiBody(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.deepGold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: palette.goldBorder),
                    backgroundColor:
                        palette.cardBackground.withValues(alpha: 0.75),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Pétales animés discrets lors de la célébration 114/114
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _celebrationCtrl,
                builder: (_, _) => CustomPaint(
                  painter: HeartPetalsCelebrationPainter(
                    progress: _celebrationCtrl.value,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingMiniTool extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _FloatingMiniTool({
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.cardBackground.withValues(alpha: 0.88),
        shape: CircleBorder(
          side: BorderSide(color: palette.goldBorder.withValues(alpha: 0.7)),
        ),
        elevation: 1,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(icon, size: 18, color: palette.deepGold),
          ),
        ),
      ),
    );
  }
}

class _HeartPaletteBar extends StatelessWidget {
  final QuranThemePalette palette;
  final HifzHeartState heartState;
  final ValueChanged<HeartColorMode> onModeChanged;
  final ValueChanged<String> onColorPicked;

  const _HeartPaletteBar({
    required this.palette,
    required this.heartState,
    required this.onModeChanged,
    required this.onColorPicked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: palette.cardBackground.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: palette.goldBorder.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: HeartColorMode.values.map((m) {
              final active = heartState.colorMode == m;
              return ChoiceChip(
                label: Text(
                  m.labelAr,
                  style: AppTypography.uiBody(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : palette.textPrimary,
                  ),
                ),
                selected: active,
                selectedColor: palette.deepGold,
                backgroundColor: palette.softSurface,
                side: BorderSide(
                  color: palette.goldBorder.withValues(alpha: 0.55),
                ),
                visualDensity: VisualDensity.compact,
                onSelected: (_) => onModeChanged(m),
              );
            }).toList(growable: false),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: HeartPaletteColor.presets.map((p) {
              final selected =
                  heartState.activeColorHex.toUpperCase() ==
                      p.hex.toUpperCase();
              return Semantics(
                label: p.labelAr,
                button: true,
                selected: selected,
                child: GestureDetector(
                  onTap: () => onColorPicked(p.hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: p.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? const Color(0xFF9F7033)
                            : const Color(0xFFD7B574).withValues(alpha: 0.65),
                        width: selected ? 2.4 : 1.1,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Color(0xFF59433B),
                          )
                        : null,
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _HeartStatsSection extends StatelessWidget {
  final QuranThemePalette palette;
  final HifzHeartState state;

  const _HeartStatsSection({
    required this.palette,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final barColor = state.colorMode == HeartColorMode.unified
        ? HeartPaletteColor.parseHex(state.activeColorHex)
        : const Color(0xFFD99AA8);
    final barBorder = palette.goldBorder.withValues(alpha: 0.55);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: palette.cardBackground.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: barBorder),
      ),
      child: Column(
        children: [
          Text(
            'مَا حَفِظْتُ مِنْ كِتَابِ اللَّهِ',
            textAlign: TextAlign.center,
            style: AppTypography.uthmanicHafs(
              fontSize: 17,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatMetric(
                  palette: palette,
                  label: 'السور المحفوظة',
                  value: '${state.memorizedCount} / 114',
                  forceLtr: true,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: barBorder,
              ),
              Expanded(
                child: _StatMetric(
                  palette: palette,
                  label: 'السور المتبقية',
                  value: '${state.remainingCount}',
                  forceLtr: true,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: barBorder,
              ),
              Expanded(
                child: _StatMetric(
                  palette: palette,
                  label: 'نسبة السور المحفوظة',
                  value: '${state.memorizedSurahsPercent} %',
                  forceLtr: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: state.memorizedSurahsRatio,
              minHeight: 7,
              backgroundColor: palette.softSurface,
              valueColor: AlwaysStoppedAnimation<Color>(
                barColor.computeLuminance() > 0.85
                    ? palette.deepGold
                    : barColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final String value;
  final bool forceLtr;

  const _StatMetric({
    required this.palette,
    required this.label,
    required this.value,
    this.forceLtr = false,
  });

  @override
  Widget build(BuildContext context) {
    final valueWidget = Text(
      value,
      maxLines: 1,
      style: AppTypography.phonetic(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: palette.deepGold,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          forceLtr
              ? Directionality(
                  textDirection: TextDirection.ltr,
                  child: valueWidget,
                )
              : valueWidget,
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: AppTypography.uiBody(
              fontSize: 10.5,
              color: palette.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
