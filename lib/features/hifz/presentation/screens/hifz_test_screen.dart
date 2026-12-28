import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/presentation/providers/quran_providers.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../../data/quran_hafs_metadata.dart';
import '../../domain/hifz_models.dart';
import '../providers/hifz_providers.dart';

/// شاشة `اختبار الحفظ التفاعلي`:
/// تعرض آيات المقطع الحقيقية (دون أي تعديل في النص العثماني) مع وضعين:
/// - `آية بآية` : كشف كل آية بالضغط.
/// - `كلمة بكلمة` : إخفاء الكلمات وكشفها تدريجيًا كلمةً تلو الأخرى.
/// مع إمكانية تعليم أي آية صعبة بعلامة `أخطأتُ هنا` لإعادتها للمراجعة.
class HifzTestScreen extends ConsumerStatefulWidget {
  final int chapterId;
  final int startVerse;
  final int endVerse;
  final List<HifzPortion>? portions;
  final String? planId;
  final String? sessionId;

  const HifzTestScreen({
    super.key,
    required this.chapterId,
    required this.startVerse,
    required this.endVerse,
    this.portions,
    this.planId,
    this.sessionId,
  });

  @override
  ConsumerState<HifzTestScreen> createState() => _HifzTestScreenState();
}

class _HifzTestScreenState extends ConsumerState<HifzTestScreen> {
  bool _wordByWordMode = false;
  bool _loading = true;
  List<QuranVerse> _verses = const [];
  final Set<String> _revealedVerses = {};
  final Map<String, int> _revealedWordCounts = {};

  @override
  void initState() {
    super.initState();
    _loadVerses();
  }

  Future<void> _loadVerses() async {
    try {
      final repo = ref.read(quranRepositoryProvider);
      final targetPortions = (widget.portions != null &&
              widget.portions!.isNotEmpty)
          ? widget.portions!
          : [
              HifzPortion(
                chapterId: widget.chapterId,
                startVerse: widget.startVerse,
                endVerse: widget.endVerse,
                startGlobal: QuranHafsMetadata.toGlobalAyahId(
                  widget.chapterId,
                  widget.startVerse,
                ),
                endGlobal: QuranHafsMetadata.toGlobalAyahId(
                  widget.chapterId,
                  widget.endVerse,
                ),
                startPage: 1,
                endPage: 1,
                wordCount: 1,
              ),
            ];
      final loaded = <QuranVerse>[];
      for (final p in targetPortions) {
        final all = await repo.getVersesByChapter(
          p.chapterId,
          limit: p.endVerse,
          offset: 0,
        );
        loaded.addAll(
          all.where(
            (v) => v.verseNumber >= p.startVerse && v.verseNumber <= p.endVerse,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _verses = loaded;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _revealAll() {
    setState(() {
      for (final v in _verses) {
        _revealedVerses.add(v.verseKey);
        _revealedWordCounts[v.verseKey] = _splitWords(v.textUthmani).length;
      }
    });
  }

  void _hideAll() {
    setState(() {
      _revealedVerses.clear();
      _revealedWordCounts.clear();
    });
  }

  List<String> _splitWords(String text) {
    return text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final surahName = QuranHafsMetadata.surahById(widget.chapterId).nameAr;
    final globalFlagged = ref.watch(hifzFlaggedVersesProvider);
    final flaggedInSession = _verses
        .where((v) => globalFlagged.contains(v.verseKey))
        .length;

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
                    title: 'اخْتِبَارُ الْحِفْظِ',
                    fontSize: 25,
                    dividerBottomPadding: 6,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: QuranDoubleGoldCard(
                      palette: palette,
                      backgroundColor: palette.softSurface,
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'سورة $surahName • الآيات ${widget.startVerse}–${widget.endVerse}',
                            style: AppTypography.uiBody(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ChoiceChip(
                                  label: Center(
                                    child: Text(
                                      'آية بآية',
                                      style: AppTypography.uiBody(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: !_wordByWordMode
                                            ? Colors.white
                                            : palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  selected: !_wordByWordMode,
                                  selectedColor: palette.deepGold,
                                  backgroundColor: palette.cardBackground,
                                  visualDensity: VisualDensity.compact,
                                  onSelected: (_) =>
                                      setState(() => _wordByWordMode = false),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: ChoiceChip(
                                  label: Center(
                                    child: Text(
                                      'كلمة بكلمة',
                                      style: AppTypography.uiBody(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _wordByWordMode
                                            ? Colors.white
                                            : palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  selected: _wordByWordMode,
                                  selectedColor: palette.deepGold,
                                  backgroundColor: palette.cardBackground,
                                  visualDensity: VisualDensity.compact,
                                  onSelected: (_) =>
                                      setState(() => _wordByWordMode = true),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                tooltip: 'كشف الكل',
                                icon: Icon(
                                  Icons.visibility_outlined,
                                  color: palette.deepGold,
                                  size: 20,
                                ),
                                onPressed: _revealAll,
                              ),
                              IconButton(
                                tooltip: 'إخفاء الكل',
                                icon: Icon(
                                  Icons.visibility_off_outlined,
                                  color: palette.deepGold,
                                  size: 20,
                                ),
                                onPressed: _hideAll,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: _loading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: palette.deepGold,
                            ),
                          )
                        : _verses.isEmpty
                            ? QuranEmptyStateCard(
                                palette: palette,
                                icon: Icons.menu_book_outlined,
                                title: 'الآيات غير متوفرة محليًا بعد',
                                subtitle:
                                    'يرجى مزامنة سورة $surahName من صفحة المزامنة لإجراء الاختبار التفاعلي دون إنترنت.',
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  2,
                                  16,
                                  20,
                                ),
                                itemCount: _verses.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, i) {
                                  final v = _verses[i];
                                  final flagged =
                                      globalFlagged.contains(v.verseKey);
                                  final revealed =
                                      _revealedVerses.contains(v.verseKey);
                                  final words = _splitWords(v.textUthmani);
                                  final wShown =
                                      _revealedWordCounts[v.verseKey] ?? 0;

                                  return QuranDoubleGoldCard(
                                    palette: palette,
                                    highlighted: flagged,
                                    borderRadius: 18,
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: palette.roseWash,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                'الآية ${v.verseNumber}',
                                                style: AppTypography.uiBody(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: palette.deepGold,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            TextButton.icon(
                                              onPressed: () {
                                                ref
                                                    .read(
                                                      hifzFlaggedVersesProvider
                                                          .notifier,
                                                    )
                                                    .toggle(v.verseKey);
                                              },
                                              style: TextButton.styleFrom(
                                                visualDensity:
                                                    VisualDensity.compact,
                                              ),
                                              icon: Icon(
                                                flagged
                                                    ? Icons.flag_rounded
                                                    : Icons.flag_outlined,
                                                size: 16,
                                                color: flagged
                                                    ? Colors.redAccent
                                                    : palette.textSecondary,
                                              ),
                                              label: Text(
                                                flagged
                                                    ? 'محددة للمراجعة'
                                                    : 'أخطأتُ هنا',
                                                style: AppTypography.uiBody(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: flagged
                                                      ? Colors.redAccent
                                                      : palette.textSecondary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        if (_wordByWordMode) ...[
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 8,
                                            alignment: WrapAlignment.start,
                                            children: List.generate(
                                              words.length,
                                              (wi) {
                                                final visible =
                                                    revealed || wi < wShown;
                                                return InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  onTap: () {
                                                    setState(() {
                                                      if (!visible) {
                                                        _revealedWordCounts[
                                                                v.verseKey] =
                                                            wi + 1;
                                                      }
                                                    });
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 8,
                                                      vertical: 5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: visible
                                                          ? Colors.transparent
                                                          : palette.roseWash,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        10,
                                                      ),
                                                      border: Border.all(
                                                        color: visible
                                                            ? Colors.transparent
                                                            : palette.goldBorder
                                                                .withValues(
                                                                alpha: 0.6,
                                                              ),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      visible
                                                          ? words[wi]
                                                          : '•••',
                                                      style: AppTypography
                                                          .scheherazade(
                                                        fontSize: 22,
                                                        color: visible
                                                            ? palette
                                                                .textPrimary
                                                            : palette.deepGold,
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              if (wShown < words.length &&
                                                  !revealed)
                                                TextButton(
                                                  onPressed: () => setState(
                                                    () => _revealedWordCounts[
                                                            v.verseKey] =
                                                        wShown + 1,
                                                  ),
                                                  child: const Text(
                                                    'الكلمة التالية',
                                                  ),
                                                ),
                                              TextButton(
                                                onPressed: () => setState(() {
                                                  if (revealed) {
                                                    _revealedVerses
                                                        .remove(v.verseKey);
                                                    _revealedWordCounts[
                                                        v.verseKey] = 0;
                                                  } else {
                                                    _revealedVerses
                                                        .add(v.verseKey);
                                                    _revealedWordCounts[
                                                            v.verseKey] =
                                                        words.length;
                                                  }
                                                }),
                                                child: Text(
                                                  revealed
                                                      ? 'إخفاء الآية'
                                                      : 'كشف الآية كاملةً',
                                                ),
                                              ),
                                            ],
                                          ),
                                        ] else
                                          InkWell(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            onTap: () => setState(() {
                                              if (!_revealedVerses
                                                  .add(v.verseKey)) {
                                                _revealedVerses
                                                    .remove(v.verseKey);
                                              }
                                            }),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 14,
                                              ),
                                              decoration: BoxDecoration(
                                                color: revealed
                                                    ? Colors.transparent
                                                    : palette.roseWash,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: revealed
                                                      ? Colors.transparent
                                                      : palette.goldBorder
                                                          .withValues(
                                                          alpha: 0.72,
                                                        ),
                                                ),
                                              ),
                                              child: revealed
                                                  ? Text(
                                                      v.textUthmani,
                                                      textAlign:
                                                          TextAlign.right,
                                                      textDirection:
                                                          TextDirection.rtl,
                                                      style: AppTypography
                                                          .scheherazade(
                                                        fontSize: 23,
                                                        color:
                                                            palette.textPrimary,
                                                      ).copyWith(height: 1.9),
                                                    )
                                                  : Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .visibility_outlined,
                                                          size: 18,
                                                          color:
                                                              palette.deepGold,
                                                        ),
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                        Text(
                                                          'اضغطي لكشف الآية ${v.verseNumber}',
                                                          style: AppTypography
                                                              .uiBody(
                                                            fontSize: 13.5,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: palette
                                                                .deepGold,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                  if (flaggedInSession > 0 &&
                      widget.planId != null &&
                      widget.sessionId != null)
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      decoration: BoxDecoration(
                        color: palette.barBackground,
                        border: Border(
                          top: BorderSide(color: palette.goldBorder),
                        ),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await ref
                              .read(hifzPlansProvider.notifier)
                              .validateSession(
                                planId: widget.planId!,
                                sessionId: widget.sessionId!,
                                outcome: HifzSessionStatus.needsReview,
                              );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'تم تعليم $flaggedInSession آيات وحفظ المقطع للمراجعة القريبة.',
                                ),
                              ),
                            );
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(Icons.flag_rounded, size: 18),
                        label: Text(
                          'حفظ المقطع للمراجعة ($flaggedInSession ملاحظة)',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.deepGold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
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
