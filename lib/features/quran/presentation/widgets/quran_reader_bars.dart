import 'package:flutter/material.dart';

import '../../../../core/design_system.dart';
import '../../../quran_audio/services/quran_audio_service.dart';
import 'quran_theme_palette.dart';

class MushafBottomBar extends StatelessWidget {
  final QuranThemePalette palette;
  final double wirdProgress;
  final VoidCallback onMenu;
  final VoidCallback onWird;
  final VoidCallback onFocus;
  final VoidCallback onRecitation;
  final VoidCallback onDisplay;

  const MushafBottomBar({
    super.key,
    required this.palette,
    required this.wirdProgress,
    required this.onMenu,
    required this.onWird,
    required this.onFocus,
    required this.onRecitation,
    required this.onDisplay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 2, 8, 5),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: palette.barBackground,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.cardBorder, width: 1.1),
        boxShadow: palette.softShadow,
      ),
      child: Row(
        children: [
          _BottomBarAction(
            icon: Icons.menu_rounded,
            label: 'القائمة',
            fg: palette.barForeground,
            accent: palette.deepGold,
            onTap: onMenu,
          ),
          _BottomBarAction(
            icon: Icons.fullscreen_rounded,
            label: 'التركيز',
            fg: palette.barForeground,
            accent: palette.deepGold,
            onTap: onFocus,
          ),
          // زر التلاوة المميّز بلمسة وردية-ذهبية في الوسط
          Expanded(
            flex: 2,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onRecitation,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      palette.blushRose.withValues(alpha: 0.75),
                      palette.accentGold.withValues(alpha: 0.45),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: palette.goldBorder),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.headphones_rounded,
                      color: palette.barForeground,
                      size: 19,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'التلاوة',
                      style: AppTypography.uiBody(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: palette.barForeground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onWird,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        value: wirdProgress.clamp(0.0, 1.0),
                        strokeWidth: 2.6,
                        backgroundColor: palette.blushRose.withValues(alpha: 0.5),
                        valueColor: AlwaysStoppedAnimation(palette.deepGold),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'الورد اليومي',
                      style: AppTypography.uiBody(
                        fontSize: 9,
                        color: palette.barForeground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
          _BottomBarAction(
            icon: Icons.tune_rounded,
            label: 'العرض',
            fg: palette.barForeground,
            accent: palette.deepGold,
            onTap: onDisplay,
          ),
        ],
      ),
    );
  }
}

class _BottomBarAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color fg;
  final Color accent;
  final VoidCallback onTap;

  const _BottomBarAction({
    required this.icon,
    required this.label,
    required this.fg,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: accent, size: 19),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTypography.uiBody(fontSize: 9.5, color: fg),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class MushafPageNavBar extends StatelessWidget {
  final QuranThemePalette palette;
  final int currentIndex;
  final int totalPages;
  final int? currentPageNumber;
  final bool verticalScroll;
  final String previousLabel;
  final String nextLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const MushafPageNavBar({
    super.key,
    required this.palette,
    required this.currentIndex,
    required this.totalPages,
    required this.currentPageNumber,
    this.verticalScroll = false,
    this.previousLabel = 'الصفحة السابقة',
    this.nextLabel = 'الصفحة التالية',
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _PageNavPill(
            palette: palette,
            label: previousLabel,
            icon: verticalScroll
                ? Icons.keyboard_arrow_up_rounded
                : Icons.chevron_right_rounded,
            iconFirst: true,
            onTap: onPrevious,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: palette.roseWash,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.cardBorder),
            ),
            child: currentPageNumber != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'صفحة ',
                        style: AppTypography.uiBody(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '$currentPageNumber / 604',
                          style: AppTypography.uiBody(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'صفحة ',
                        style: AppTypography.uiBody(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${currentIndex + 1} / $totalPages',
                          style: AppTypography.uiBody(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          _PageNavPill(
            palette: palette,
            label: nextLabel,
            icon: verticalScroll
                ? Icons.keyboard_arrow_down_rounded
                : Icons.chevron_left_rounded,
            iconFirst: false,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _PageNavPill extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final IconData icon;
  final bool iconFirst;
  final VoidCallback? onTap;

  const _PageNavPill({
    required this.palette,
    required this.label,
    required this.icon,
    required this.iconFirst,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = onTap != null
        ? palette.deepGold
        : palette.textSecondary.withValues(alpha: 0.35);
    final iconWidget = Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(icon, size: 17, color: color),
    );
    final children = iconFirst
        ? [
            iconWidget,
            const SizedBox(width: 2),
            Text(
              label,
              style: AppTypography.uiBody(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ]
        : [
            Text(
              label,
              style: AppTypography.uiBody(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(width: 2),
            iconWidget,
          ];
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: palette.cardBackground.withValues(alpha: onTap != null ? 0.9 : 0.45),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.cardBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}


class MiniAudioBar extends StatelessWidget {
  final QuranAudioPlaybackState state;
  final QuranThemePalette palette;
  final QuranAudioService service;
  final VoidCallback onOpenSettings;
  final bool showTooltips;

  const MiniAudioBar({
    super.key,
    required this.state,
    required this.palette,
    required this.service,
    required this.onOpenSettings,
    this.showTooltips = true,
  });

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static const List<double> _speedSteps = [0.75, 1.0, 1.25, 1.5, 2.0];

  String _formatSpeed(double speed) {
    if (speed == speed.roundToDouble()) return '${speed.toInt()}x';
    return '${speed.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '')}x';
  }

  void _cycleSpeed() {
    final current = state.speed;
    final idx = _speedSteps.indexWhere((s) => (s - current).abs() < 0.01);
    final next = idx == -1 ? 1.25 : _speedSteps[(idx + 1) % _speedSteps.length];
    service.setSpeed(next);
  }

  @override
  Widget build(BuildContext context) {
    final maxMs = state.duration.inMilliseconds.clamp(1, 1 << 30);
    final posMs = state.position.inMilliseconds.clamp(0, maxMs);
    final repeatInfo = state.totalVerseRepeats != 1
        ? ' • تكرار ${state.currentVerseRepeat}/${state.totalVerseRepeats == 0 ? '∞' : state.totalVerseRepeats}'
        : '';
    final rangeInfo = state.totalRangeRepeats != 1
        ? ' • مقطع ${state.currentRangeRepeat}/${state.totalRangeRepeats == 0 ? '∞' : state.totalRangeRepeats}'
        : '';

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 2, 10, 2),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
      decoration: BoxDecoration(
        color: palette.sheetBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.goldBorder),
        boxShadow: palette.softShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.errorMessage != null)
            Text(
              state.errorMessage!,
              style: AppTypography.uiBody(
                fontSize: 12,
                color: Colors.redAccent,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.reciterName ?? 'التلاوة'}${state.chapterName != null ? ' • سورة ${state.chapterName}' : ''}${state.verseKey != null ? ' (${state.verseKey})' : ''}',
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${state.isPausingBetweenRepeats ? 'انتظار بين التكرار • ' : state.isOfflineSource ? 'دون إنترنت • ' : ''}${_fmt(state.position)} / ${_fmt(state.duration)}'
                      '$repeatInfo$rangeInfo'
                      '${state.sleepTimerMinutes != null ? ' • ${state.sleepTimerMinutes} د' : ''}',
                      style: AppTypography.uiBody(
                        fontSize: 11,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 32, height: 36),
                icon: Icon(
                  state.repeatMode == QuranRepeatMode.repeatVerse
                      ? Icons.repeat_one_rounded
                      : Icons.repeat_rounded,
                  color: state.repeatMode == QuranRepeatMode.off
                      ? palette.textSecondary
                      : palette.deepGold,
                  size: 19,
                ),
                tooltip: showTooltips
                    ? switch (state.repeatMode) {
                        QuranRepeatMode.off => 'تفعيل التكرار',
                        QuranRepeatMode.repeatVerse => 'تكرار الآية الحالية',
                        QuranRepeatMode.repeatChapter =>
                          'تكرار المقطع / السورة',
                      }
                    : null,
                onPressed: service.cycleRepeatMode,
              ),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _cycleSpeed,
                child: Container(
                  height: 24,
                  constraints: const BoxConstraints(minWidth: 32),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (state.speed - 1.0).abs() > 0.01
                        ? palette.deepGold.withValues(alpha: 0.16)
                        : palette.roseWash,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: (state.speed - 1.0).abs() > 0.01
                          ? palette.deepGold
                          : palette.cardBorder,
                      width: 0.8,
                    ),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      _formatSpeed(state.speed),
                      style: AppTypography.phonetic(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: (state.speed - 1.0).abs() > 0.01
                            ? palette.deepGold
                            : palette.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              // أزرار التحكم بالصوت باتجاه القراءة العربي RTL: (|◀ التالي • تشغيل • ▶| السابق)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints.tightFor(width: 32, height: 36),
                      icon: Icon(
                        Icons.skip_previous_rounded,
                        color: palette.textPrimary,
                        size: 23,
                      ),
                      tooltip: showTooltips ? 'الآية التالية' : null,
                      onPressed: service.skipNext,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints.tightFor(width: 38, height: 38),
                      icon: state.isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: palette.deepGold,
                              ),
                            )
                          : Icon(
                              state.isPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_filled_rounded,
                              color: palette.deepGold,
                              size: 29,
                            ),
                      onPressed: service.togglePlayPause,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints.tightFor(width: 32, height: 36),
                      icon: Icon(
                        Icons.skip_next_rounded,
                        color: palette.textPrimary,
                        size: 23,
                      ),
                      tooltip: showTooltips ? 'الآية السابقة' : null,
                      onPressed: service.skipPrevious,
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 32, height: 36),
                icon: Icon(
                  Icons.tune_rounded,
                  color: palette.deepGold,
                  size: 19,
                ),
                tooltip: showTooltips ? 'إعدادات التلاوة' : null,
                onPressed: onOpenSettings,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 30, height: 36),
                icon: Icon(
                  Icons.stop_rounded,
                  color: Colors.redAccent.shade200,
                  size: 20,
                ),
                tooltip: showTooltips ? 'إيقاف' : null,
                onPressed: service.stop,
              ),
            ],
          ),
          if (showTooltips)
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.5,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              ),
              child: Slider(
                value: posMs.toDouble(),
                max: maxMs.toDouble(),
                activeColor: palette.deepGold,
                inactiveColor: palette.cardBorder,
                onChanged: (v) =>
                    service.seek(Duration(milliseconds: v.round())),
              ),
            )
          else
            _OverlayFreeSeekBar(
              progress: (posMs / maxMs).clamp(0.0, 1.0),
              activeColor: palette.deepGold,
              inactiveColor: palette.cardBorder,
              onSeekFraction: (fraction) {
                final targetMs = (fraction * maxMs).round().clamp(0, maxMs);
                service.seek(Duration(milliseconds: targetMs));
              },
            ),
        ],
      ),
    );
  }
}

/// شريط تقدّم وتقديم تفاعلي خفيف بدون OverlayPortal (آمن تماماً فوق Navigator).
class _OverlayFreeSeekBar extends StatelessWidget {
  final double progress;
  final Color activeColor;
  final Color inactiveColor;
  final ValueChanged<double> onSeekFraction;

  const _OverlayFreeSeekBar({
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
    required this.onSeekFraction,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(1.0, double.infinity);

        void handleLocal(double dx) {
          final raw = (dx / width).clamp(0.0, 1.0);
          onSeekFraction(isRtl ? (1.0 - raw) : raw);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => handleLocal(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => handleLocal(d.localPosition.dx),
          child: SizedBox(
            height: 20,
            width: double.infinity,
            child: Center(
              child: Stack(
                alignment:
                    isRtl ? Alignment.centerRight : Alignment.centerLeft,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 3,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: inactiveColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: activeColor,
                        borderRadius: BorderRadius.circular(2),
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

class ActionChipButton extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ActionChipButton({
    super.key,
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.softSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.cardBorder),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: palette.deepGold),
                const SizedBox(width: 5),
                Text(
                  label,
                  maxLines: 1,
                  style: AppTypography.uiBody(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

