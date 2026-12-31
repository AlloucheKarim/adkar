import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/storage/quran_preferences_store.dart';
import '../../../core/theme_service.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../data/everyayah_reciters.dart';
import '../services/quran_audio_service.dart';

/// Panneau avancé `التلاوة الصوتية` pour l'écoute, la mémorisation et la révision.
/// Fermer le panneau (`×`) n'interrompt JAMAIS la lecture en cours.
class RecitationPanelSheet extends ConsumerStatefulWidget {
  final QuranChapter chapter;
  final int initialStartVerse;
  final int? initialEndVerse;
  final int? lastVerseOnCurrentPage;
  final int? lastVerseInCurrentJuz;

  const RecitationPanelSheet({
    super.key,
    required this.chapter,
    this.initialStartVerse = 1,
    this.initialEndVerse,
    this.lastVerseOnCurrentPage,
    this.lastVerseInCurrentJuz,
  });

  @override
  ConsumerState<RecitationPanelSheet> createState() =>
      _RecitationPanelSheetState();
}

class _RecitationPanelSheetState extends ConsumerState<RecitationPanelSheet> {
  late int _startChapterId;
  late int _startVerse;
  late RecitationEndMode _endMode;
  int? _customEndVerse;
  late int _repeatPerVerse;
  late int _pausePerVerseSec;
  late int _repeatRange;
  late int _pauseRangeSec;
  int? _selectedReciterId;
  int _sleepMinutes = 0; // -1 = نهاية السورة
  late double _selectedSpeed;
  bool _hydrated = false;
  bool _configDirty = false;

  @override
  void initState() {
    super.initState();
    _startChapterId = widget.chapter.id;
    _startVerse = widget.initialStartVerse.clamp(1, widget.chapter.versesCount);
    final settings = ref.read(quranReadingSettingsProvider);
    _endMode = widget.initialEndVerse != null
        ? RecitationEndMode.customVerse
        : settings.recitationEndMode;
    _repeatPerVerse = settings.repeatPerVerse;
    _pausePerVerseSec = settings.pausePerVerseSec;
    _repeatRange = settings.repeatRange;
    _pauseRangeSec = settings.pauseRangeSec;
    _selectedReciterId = settings.selectedReciterId;
    _selectedSpeed = settings.playbackSpeed;
    _customEndVerse = (widget.initialEndVerse ?? _startVerse)
        .clamp(_startVerse, widget.chapter.versesCount);
    _hydrated = true;
  }

  Future<void> _persistPrefs() async {
    await ref
        .read(quranReadingSettingsProvider.notifier)
        .setAudioRepeatPreferences(
          repeatPerVerse: _repeatPerVerse,
          pausePerVerseSec: _pausePerVerseSec,
          repeatRange: _repeatRange,
          pauseRangeSec: _pauseRangeSec,
          endMode: _endMode,
        );
  }

  Future<void> _openReciterPicker(
    List<QuranReciter> reciters,
    QuranThemePalette palette,
  ) async {
    final chosen = await showModalBottomSheet<QuranReciter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ReciterPickerSheet(
        reciters: reciters,
        selectedId: _selectedReciterId,
        palette: palette,
      ),
    );
    if (chosen != null && mounted) {
      setState(() {
        _selectedReciterId = chosen.id;
        _configDirty = true;
      });
      await ref
          .read(quranReadingSettingsProvider.notifier)
          .selectReciter(chosen.id);
    }
  }

  String _endModeLabel(RecitationEndMode mode) => switch (mode) {
        RecitationEndMode.singleVerse => 'الآية المختارة فقط',
        RecitationEndMode.customVerse => 'آية محددة',
        RecitationEndMode.endOfSurah => 'نهاية السورة',
        RecitationEndMode.endOfPage => 'نهاية الصفحة',
        RecitationEndMode.endOfJuz => 'نهاية الجزء',
        RecitationEndMode.endOfQuran => 'نهاية المصحف',
      };

  @override
  Widget build(BuildContext context) {
    if (!_hydrated) return const SizedBox.shrink();
    final settings = ref.watch(quranReadingSettingsProvider);
    final chapters = ref.watch(quranChaptersProvider).value ?? [widget.chapter];
    final ayahRecitersAsync = ref.watch(quranAyahRecitersProvider);
    final chapterRecitersAsync = ref.watch(quranChapterRecitersProvider);
    final audioState = ref.watch(quranAudioStateProvider).value;
    final audioService = ref.read(quranAudioServiceProvider);

    final activeChapter = chapters.firstWhere(
      (c) => c.id == _startChapterId,
      orElse: () => widget.chapter,
    );
    final safeStartVerse = _startVerse.clamp(1, activeChapter.versesCount);
    final safeCustomEnd =
        (_customEndVerse ?? safeStartVerse).clamp(safeStartVerse, activeChapter.versesCount);

    final isPlayingCurrentStart = audioState != null &&
        audioState.isPlaying &&
        audioState.chapterId == activeChapter.id &&
        audioState.verseKey == '${activeChapter.id}:$safeStartVerse';
    final isPausedCurrent = audioState != null &&
        !audioState.isPlaying &&
        !audioState.isLoading &&
        audioState.chapterId == activeChapter.id &&
        audioState.verseKey != null;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return DraggableScrollableSheet(
          initialChildSize: 0.82,
          minChildSize: 0.45,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: palette.sheetBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
                border: Border.all(color: palette.cardBorder),
              ),
              child: ListView(
                controller: scrollController,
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
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'التلاوة الصوتية',
                        style: AppTypography.header(
                          fontSize: 22,
                          color: palette.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: palette.textSecondary,
                        ),
                        tooltip: 'إغلاق دون إيقاف التلاوة',
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ayahRecitersAsync.when(
                    loading: () => LinearProgressIndicator(
                      color: palette.deepGold,
                    ),
                    error: (_, _) => Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'تعذّر تحميل قائمة القرّاء. تحققي من اتصال الإنترنت.',
                              style: AppTypography.uiBody(
                                fontSize: 13,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                ref.invalidate(quranAyahRecitersProvider),
                            child: const Text('إعادة'),
                          ),
                        ],
                      ),
                    ),
                    data: (ayahReciters) {
                      final chapterReciters =
                          chapterRecitersAsync.value ?? const [];
                      final rawAvailable = ayahReciters.isNotEmpty
                          ? ayahReciters
                          : chapterReciters;
                      // فصل صارم بين القرّاء حسب الرواية المفعّلة:
                      // في مصحف ورش: قرّاء ورش فقط؛ وفي مصحف حفص: قرّاء حفص فقط.
                      final filteredByRiwaya = settings.isWarsh
                          ? [
                              ...rawAvailable.where((r) =>
                                  EveryAyahReciters.isQuranHubWarsh(r.id)),
                              ...rawAvailable.where((r) =>
                                  !EveryAyahReciters.isQuranHubWarsh(r.id) &&
                                  EveryAyahReciters.isWarsh(r)),
                            ]
                          : rawAvailable
                              .where((r) => !EveryAyahReciters.isWarsh(r))
                              .toList(growable: false);
                      final available = filteredByRiwaya.isNotEmpty
                          ? filteredByRiwaya
                          : rawAvailable;
                      if (available.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: palette.softSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'لا يوجد قارئ متاح حالياً. تأكدي من اتصال الإنترنت ومزامنة خادم القرآن.',
                            style: AppTypography.uiBody(
                              fontSize: 13,
                              color: palette.textSecondary,
                            ),
                          ),
                        );
                      }

                      final requestedId =
                          _selectedReciterId ?? settings.selectedReciterId;
                      final activeReciter = available.firstWhere(
                        (r) => r.id == requestedId,
                        orElse: () => settings.isWarsh
                            ? available.firstWhere(
                                (r) =>
                                    r.id ==
                                    EveryAyahReciters.defaultQuranHubWarshId,
                                orElse: () => available.first,
                              )
                            : available.first,
                      );
                      final riwayaLabel =
                          (activeReciter.style != null &&
                                  activeReciter.style!.trim().isNotEmpty)
                              ? activeReciter.style!
                              : 'حفص عن عاصم';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Bouton principal dynamique (تشغيل / إيقاف مؤقت / متابعة)
                          ElevatedButton.icon(
                            onPressed: () async {
                              if (isPlayingCurrentStart) {
                                await audioService.pause();
                                return;
                              }
                              if (isPausedCurrent &&
                                  !_configDirty &&
                                  audioState.verseKey ==
                                      '${activeChapter.id}:$safeStartVerse') {
                                await audioService.togglePlayPause();
                                if (context.mounted) Navigator.pop(context);
                                return;
                              }

                              await _persistPrefs();
                              await ref
                                  .read(quranReadingSettingsProvider.notifier)
                                  .selectReciter(activeReciter.id);
                              await ref
                                  .read(quranReadingSettingsProvider.notifier)
                                  .setPlaybackSpeed(_selectedSpeed);
                              await audioService.playChapter(
                                reciter: activeReciter,
                                chapterId: activeChapter.id,
                                chapterName: activeChapter.nameArabic,
                                startVerseKey:
                                    '${activeChapter.id}:$safeStartVerse',
                                playbackSpeed: _selectedSpeed,
                                lastVerseOnPage: activeChapter.id == widget.chapter.id
                                    ? widget.lastVerseOnCurrentPage
                                    : null,
                                lastVerseInJuz: activeChapter.id == widget.chapter.id
                                    ? widget.lastVerseInCurrentJuz
                                    : null,
                                repeatConfig:
                                    activeReciter.scope == RecitationScope.ayah
                                        ? RecitationRepeatConfig(
                                            startChapterId: activeChapter.id,
                                            startVerse: safeStartVerse,
                                            endMode: _endMode,
                                            endVerse: _endMode ==
                                                    RecitationEndMode.customVerse
                                                ? safeCustomEnd
                                                : null,
                                            repeatPerVerse: _repeatPerVerse,
                                            pauseBetweenVersesSec:
                                                _pausePerVerseSec,
                                            repeatRange: _repeatRange,
                                            pauseBetweenRangesSec:
                                                _pauseRangeSec,
                                          )
                                        : null,
                              );
                            if (_sleepMinutes == -1) {
                              audioService.setSleepAtEndOfSurah(true);
                            } else {
                              audioService.setSleepTimer(
                                _sleepMinutes > 0 ? _sleepMinutes : null,
                              );
                            }
                              if (context.mounted) Navigator.pop(context);
                            },
                            icon: Icon(
                              isPlayingCurrentStart
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              isPlayingCurrentStart
                                  ? 'إيقاف مؤقت • سورة ${activeChapter.nameArabic} آية $safeStartVerse'
                                  : (isPausedCurrent &&
                                          audioState.verseKey ==
                                              '${activeChapter.id}:$safeStartVerse'
                                      ? 'متابعة • سورة ${activeChapter.nameArabic} آية $safeStartVerse'
                                      : 'تشغيل من سورة ${activeChapter.nameArabic} آية $safeStartVerse'),
                              style: AppTypography.uiBody(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: palette.deepGold,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Carte récitateur cliquable -> ouvre la liste complète
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _openReciterPicker(available, palette),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: palette.cardBackground,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: palette.cardBorder),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: palette.accentGold
                                        .withValues(alpha: 0.22),
                                    child: Icon(
                                      Icons.mic_rounded,
                                      color: palette.deepGold,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          activeReciter.name,
                                          style: AppTypography.uiBody(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: palette.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '$riwayaLabel • ${activeReciter.scope == RecitationScope.ayah ? 'آية بآية' : 'سورة كاملة'}',
                                          style: AppTypography.uiBody(
                                            fontSize: 12,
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
                            ),
                          ),
                          if (activeReciter.scope != RecitationScope.ayah) ...[
                            const SizedBox(height: 8),
                            Text(
                              'ملاحظة: التكرار الدقيق لكل آية يتطلب قارئاً بوضع (آية بآية).',
                              style: AppTypography.uiBody(
                                fontSize: 11,
                                color: Colors.orangeAccent,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  // Section المقطع
                  Text(
                    'المقطع',
                    style: AppTypography.uiBody(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.deepGold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.cardBorder),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              'من:',
                              style: AppTypography.uiBody(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 3,
                              child: DropdownButtonFormField<int>(
                                key: ValueKey('start_chapter_${activeChapter.id}'),
                                initialValue: activeChapter.id,
                                dropdownColor: palette.sheetBackground,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                                items: chapters
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c.id,
                                        child: Text(
                                          'سورة ${c.nameArabic}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (id) {
                                  if (id == null) return;
                                  setState(() {
                                    _startChapterId = id;
                                    _startVerse = 1;
                                    _customEndVerse = 1;
                                    _configDirty = true;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<int>(
                                key: ValueKey(
                                  'start_verse_${activeChapter.id}_$safeStartVerse',
                                ),
                                initialValue: safeStartVerse,
                                dropdownColor: palette.sheetBackground,
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                                items: List.generate(
                                  activeChapter.versesCount,
                                  (i) => DropdownMenuItem(
                                    value: i + 1,
                                    child: Text('آية ${i + 1}'),
                                  ),
                                ),
                                onChanged: (v) {
                                  if (v == null) return;
                                  setState(() {
                                    _startVerse = v;
                                    if (_customEndVerse != null &&
                                        _customEndVerse! < v) {
                                      _customEndVerse = v;
                                    }
                                    _configDirty = true;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              'إلى:',
                              style: AppTypography.uiBody(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<RecitationEndMode>(
                                key: ValueKey('end_mode_${_endMode.name}'),
                                initialValue: _endMode,
                                dropdownColor: palette.sheetBackground,
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                                items: RecitationEndMode.values
                                    .map(
                                      (m) => DropdownMenuItem(
                                        value: m,
                                        child: Text(_endModeLabel(m)),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (m) {
                                  if (m == null) return;
                                  setState(() {
                                    _endMode = m;
                                    _configDirty = true;
                                  });
                                  _persistPrefs();
                                },
                              ),
                            ),
                          ],
                        ),
                        if (_endMode == RecitationEndMode.customVerse) ...[
                          const SizedBox(height: 10),
                          DropdownButtonFormField<int>(
                            key: ValueKey(
                              'end_verse_${activeChapter.id}_${safeStartVerse}_$safeCustomEnd',
                            ),
                            initialValue: safeCustomEnd,
                            dropdownColor: palette.sheetBackground,
                            decoration: const InputDecoration(
                              labelText: 'آية النهاية',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            items: List.generate(
                              activeChapter.versesCount,
                              (i) => i + 1,
                            )
                                .where((n) => n >= safeStartVerse)
                                .map(
                                  (n) => DropdownMenuItem(
                                    value: n,
                                    child: Text('آية $n'),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() {
                                  _customEndVerse = v;
                                  _configDirty = true;
                                });
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Section التكرار
                  Text(
                    'التكرار (للحفظ والمراجعة)',
                    style: AppTypography.uiBody(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.deepGold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _RepeatConfigCard(
                    palette: palette,
                    icon: Icons.repeat_one_rounded,
                    title: 'تكرار كل آية',
                    repeatValue: _repeatPerVerse,
                    pauseSec: _pausePerVerseSec,
                    onRepeatChanged: (v) {
                      setState(() {
                        _repeatPerVerse = v;
                        _configDirty = true;
                      });
                      _persistPrefs();
                    },
                    onPauseChanged: (v) {
                      setState(() {
                        _pausePerVerseSec = v;
                        _configDirty = true;
                      });
                      _persistPrefs();
                    },
                  ),
                  const SizedBox(height: 10),
                  _RepeatConfigCard(
                    palette: palette,
                    icon: Icons.repeat_rounded,
                    title: 'تكرار المقطع كله',
                    repeatValue: _repeatRange,
                    pauseSec: _pauseRangeSec,
                    onRepeatChanged: (v) {
                      setState(() {
                        _repeatRange = v;
                        _configDirty = true;
                      });
                      _persistPrefs();
                    },
                    onPauseChanged: (v) {
                      setState(() {
                        _pauseRangeSec = v;
                        _configDirty = true;
                      });
                      _persistPrefs();
                    },
                  ),
                  const SizedBox(height: 12),
                  // سرعة التلاوة
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: palette.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.speed_rounded,
                          color: palette.deepGold,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'سرعة التلاوة',
                          style: AppTypography.uiBody(
                            fontSize: 14,
                            color: palette.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        DropdownButton<double>(
                          value: _selectedSpeed,
                          underline: const SizedBox.shrink(),
                          dropdownColor: palette.sheetBackground,
                          items: const [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
                              .map(
                                (s) => DropdownMenuItem<double>(
                                  value: s,
                                  child: Text('${s}x'),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _selectedSpeed = v);
                            ref
                                .read(quranReadingSettingsProvider.notifier)
                                .setPlaybackSpeed(v);
                            audioService.setSpeed(v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // مؤقت النوم الصوتي (مباشر مع عدّاد تنازلي + نهاية السورة)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: palette.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.bedtime_outlined,
                              color: palette.deepGold,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'مؤقت النوم الصوتي',
                              style: AppTypography.uiBody(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            if (audioState?.sleepAtEndOfSurah == true)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.accentGold
                                      .withValues(alpha: 0.24),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'نهاية السورة',
                                  style: AppTypography.uiBody(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: palette.deepGold,
                                  ),
                                ),
                              )
                            else if ((audioState?.sleepTimerRemainingSec ?? 0) >
                                0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.accentGold
                                      .withValues(alpha: 0.24),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  QuranAudioService.formatSleepRemaining(
                                    audioState!.sleepTimerRemainingSec!,
                                  ),
                                  style: AppTypography.phonetic(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: palette.deepGold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final opt in const [
                              (value: 0, label: 'إيقاف'),
                              (value: 15, label: '15 د'),
                              (value: 30, label: '30 د'),
                              (value: 45, label: '45 د'),
                              (value: 60, label: '60 د'),
                              (value: -1, label: 'نهاية السورة'),
                            ])
                              ChoiceChip(
                                label: Text(
                                  opt.label,
                                  style: AppTypography.uiBody(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: ((audioState?.sleepAtEndOfSurah ==
                                                    true &&
                                                opt.value == -1) ||
                                            (audioState?.sleepAtEndOfSurah !=
                                                    true &&
                                                (audioState?.sleepTimerMinutes ??
                                                        _sleepMinutes) ==
                                                    opt.value))
                                        ? Colors.white
                                        : palette.textPrimary,
                                  ),
                                ),
                                selected: (audioState?.sleepAtEndOfSurah ==
                                            true &&
                                        opt.value == -1) ||
                                    (audioState?.sleepAtEndOfSurah != true &&
                                        (audioState?.sleepTimerMinutes ??
                                                _sleepMinutes) ==
                                            opt.value),
                                selectedColor: palette.deepGold,
                                backgroundColor: palette.softSurface,
                                side: BorderSide(
                                  color: palette.cardBorder,
                                ),
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) {
                                  setState(() => _sleepMinutes = opt.value);
                                  if (opt.value == -1) {
                                    audioService.setSleepAtEndOfSurah(true);
                                  } else {
                                    audioService.setSleepTimer(
                                      opt.value > 0 ? opt.value : null,
                                    );
                                  }
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Switch surlignage
                  Container(
                    decoration: BoxDecoration(
                      color: palette.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.cardBorder),
                    ),
                    child: SwitchListTile(
                      title: Text(
                        'تظليل الآية المتلوة في المصحف',
                        style: AppTypography.uiBody(
                          fontSize: 14,
                          color: palette.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'مع المزامنة والانتقال التلقائي للصفحة التالية دون إخفاء ألوان التجويد',
                        style: AppTypography.uiBody(
                          fontSize: 11,
                          color: palette.textSecondary,
                        ),
                      ),
                      activeThumbColor: palette.deepGold,
                      value: settings.highlightPlayingVerse,
                      onChanged: (_) => ref
                          .read(quranReadingSettingsProvider.notifier)
                          .toggleHighlightPlayingVerse(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _RepeatConfigCard extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String title;
  final int repeatValue;
  final int pauseSec;
  final ValueChanged<int> onRepeatChanged;
  final ValueChanged<int> onPauseChanged;

  const _RepeatConfigCard({
    required this.palette,
    required this.icon,
    required this.title,
    required this.repeatValue,
    required this.pauseSec,
    required this.onRepeatChanged,
    required this.onPauseChanged,
  });

  static const _repeatItems = [
    DropdownMenuItem(value: 1, child: Text('مرة واحدة')),
    DropdownMenuItem(value: 2, child: Text('مرتان')),
    DropdownMenuItem(value: 3, child: Text('3 مرات')),
    DropdownMenuItem(value: 5, child: Text('5 مرات')),
    DropdownMenuItem(value: 7, child: Text('7 مرات')),
    DropdownMenuItem(value: 10, child: Text('10 مرات')),
    DropdownMenuItem(value: 20, child: Text('20 مرة')),
    DropdownMenuItem(value: 0, child: Text('بلا نهاية')),
  ];

  static const _pauseItems = [
    DropdownMenuItem(value: 0, child: Text('بدون انتظار')),
    DropdownMenuItem(value: 2, child: Text('ثانيتان')),
    DropdownMenuItem(value: 5, child: Text('5 ثوانٍ')),
    DropdownMenuItem(value: 10, child: Text('10 ثوانٍ')),
    DropdownMenuItem(value: 15, child: Text('15 ثانية')),
    DropdownMenuItem(value: 30, child: Text('30 ثانية')),
    DropdownMenuItem(
      value: QuranReadingSettings.pauseEqualToVerseDuration,
      child: Text('بقدر مدة الآية'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: palette.deepGold, size: 19),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTypography.uiBody(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey('repeat_${title}_$repeatValue'),
                  initialValue: repeatValue,
                  dropdownColor: palette.sheetBackground,
                  decoration: const InputDecoration(
                    labelText: 'عدد المرات',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items: _repeatItems,
                  onChanged: (v) {
                    if (v != null) onRepeatChanged(v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey('pause_${title}_$pauseSec'),
                  initialValue: pauseSec,
                  dropdownColor: palette.sheetBackground,
                  decoration: const InputDecoration(
                    labelText: 'الانتظار بينها',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items: _pauseItems,
                  onChanged: (v) {
                    if (v != null) onPauseChanged(v);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReciterPickerSheet extends StatefulWidget {
  final List<QuranReciter> reciters;
  final int? selectedId;
  final QuranThemePalette palette;

  const _ReciterPickerSheet({
    required this.reciters,
    required this.selectedId,
    required this.palette,
  });

  @override
  State<_ReciterPickerSheet> createState() => _ReciterPickerSheetState();
}

class _ReciterPickerSheetState extends State<_ReciterPickerSheet> {
  String _query = '';
  int _riwayaFilter = 0; // 0 = الكل, 1 = حفص, 2 = ورش

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final hafsCount =
        widget.reciters.where((r) => !(r.style ?? '').contains('ورش')).length;
    final warshCount =
        widget.reciters.where((r) => (r.style ?? '').contains('ورش')).length;

    final filtered = widget.reciters.where((r) {
      final isWarsh = (r.style ?? '').contains('ورش');
      if (_riwayaFilter == 1 && isWarsh) return false;
      if (_riwayaFilter == 2 && !isWarsh) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return r.name.toLowerCase().contains(q) ||
          (r.arabicName?.contains(_query) ?? false) ||
          (r.style?.toLowerCase().contains(q) ?? false);
    }).toList(growable: false);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.72,
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: palette.goldBorder),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: palette.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                children: [
                  const SizedBox(width: 36),
                  Expanded(
                    child: Text(
                      'اختيار القارئ',
                      textAlign: TextAlign.center,
                      style: AppTypography.header(
                        fontSize: 20,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.close_rounded,
                      color: palette.textSecondary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // أزرار تصفية الرواية: الكل | حفص عن عاصم | ورش عن نافع
              Row(
                children: [
                  for (final opt in [
                    (idx: 0, label: 'الكل (${widget.reciters.length})'),
                    (idx: 1, label: 'حفص ($hafsCount)'),
                    (idx: 2, label: 'ورش ($warshCount)'),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Material(
                          color: _riwayaFilter == opt.idx
                              ? palette.deepGold
                              : palette.softSurface,
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: _riwayaFilter == opt.idx
                                  ? palette.deepGold
                                  : palette.cardBorder,
                              width: _riwayaFilter == opt.idx ? 1.1 : 0.9,
                            ),
                          ),
                          child: InkWell(
                            customBorder: const StadiumBorder(),
                            onTap: () =>
                                setState(() => _riwayaFilter = opt.idx),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  opt.label,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.uiBody(
                                    fontSize: 12,
                                    fontWeight: _riwayaFilter == opt.idx
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: _riwayaFilter == opt.idx
                                        ? const Color(0xFFFFFCF5)
                                        : palette.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _query = v.trim()),
                style: AppTypography.uiBody(
                  fontSize: 14,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'ابحثي عن قارئ أو رواية…',
                  hintStyle: AppTypography.uiBody(
                    fontSize: 13,
                    color: palette.textSecondary,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: palette.deepGold,
                  ),
                  filled: true,
                  fillColor: palette.cardBackground,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: palette.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: palette.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: palette.deepGold,
                      width: 1.3,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'لا توجد نتائج مطابقة للبحث',
                          style: AppTypography.uiBody(
                            fontSize: 13.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final r = filtered[index];
                          final selected = r.id == widget.selectedId;
                          final isWarsh = (r.style ?? '').contains('ورش');
                          final riwaya =
                              (r.style != null && r.style!.isNotEmpty)
                                  ? r.style!
                                  : 'حفص عن عاصم';
                          return Container(
                            decoration: BoxDecoration(
                              color: selected
                                  ? palette.accentGold.withValues(alpha: 0.16)
                                  : palette.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? palette.deepGold
                                    : palette.cardBorder,
                                width: selected ? 1.4 : 1.0,
                              ),
                            ),
                            child: ListTile(
                              title: Text(
                                r.name,
                                style: AppTypography.uiBody(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isWarsh
                                            ? palette.sagePastel
                                            : palette.roseWash,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        riwaya,
                                        style: AppTypography.uiBody(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: isWarsh
                                              ? palette.sageText
                                              : palette.deepGold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'آية بآية',
                                      style: AppTypography.uiBody(
                                        fontSize: 11,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: selected
                                  ? Icon(
                                      Icons.check_circle_rounded,
                                      color: palette.deepGold,
                                    )
                                  : null,
                              onTap: () => Navigator.pop(context, r),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
