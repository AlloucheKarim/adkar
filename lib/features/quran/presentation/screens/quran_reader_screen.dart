import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/design_system.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../../../core/theme_service.dart';
import '../../../../core/transitions.dart';
import '../../../../shared/share_card_sheet.dart';
import '../../../hifz/data/quran_hafs_metadata.dart';
import '../../../hifz/presentation/providers/hifz_providers.dart';
import '../../../quran_audio/presentation/recitation_panel_sheet.dart';
import '../../../quran_audio/presentation/widgets/global_sticky_audio_player.dart';
import '../../../quran_audio/services/quran_audio_service.dart';
import '../../../quran_bookmarks/domain/mushaf_ribbon_bookmark.dart';
import '../../../quran_bookmarks/presentation/bookmarks_screen.dart';
import '../../../quran_bookmarks/presentation/providers/mushaf_ribbon_bookmarks_provider.dart';
import '../../../quran_bookmarks/presentation/widgets/mushaf_ribbons_sheet.dart';
import '../../../quran_tafsir/presentation/tafsir_sheet.dart';
import '../../data/medina_pages.dart';
import '../../data/services/warsh_page_service.dart';
import '../../domain/entities/quran_entities.dart';
import '../providers/quran_providers.dart';
import '../widgets/mushaf_page_card.dart';
import '../widgets/quran_menu_drawer.dart';
import '../widgets/quran_reader_bars.dart';
import '../widgets/quran_translations_sheet.dart';
import '../widgets/quran_verse_card.dart';
import '../widgets/quran_theme_palette.dart';
import '../widgets/quran_wird_sheet.dart';
import '../widgets/warsh_mushaf_page_view.dart';
import 'quran_settings_sheet.dart';

/// Lecteur Mushaf plein écran inspiré des captures de référence (*مصحف التجويد*) :
/// - En-tête fin : `سورة X` | `صفحة Y` | `جزء A حزب B ربع C` | signet rapide
/// - Rendu Tajwid coloré officiel (`text_uthmani_tajweed`) ou Uthmani classique
/// - Mode 2 pages côte à côte en paysage
/// - Barre inférieure fixe à 6 icônes (`القائمة`, `الورد اليومي`, `التركيز`, `التلاوة`, `العرض`, `المزيد`)
/// - Menu latéral `القائمة` + Panneau `التلاوة الصوتية` + Clic verset (options complètes)
///
/// RÈGLE SACRÉE :
/// - Le texte `verse.textUthmani` / `textTajweed` et `word.textUthmani` est affiché intact,
///   sans aucune normalisation ni suppression de diacritiques.
class QuranReaderScreen extends ConsumerStatefulWidget {
  final QuranChapter chapter;
  final String? initialVerseKey;

  const QuranReaderScreen({
    super.key,
    required this.chapter,
    this.initialVerseKey,
  });

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  static const int _pageSize = 60;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  late final PageController _mushafPageController;
  late final PageController _globalMushafController;

  final List<QuranVerse> _verses = [];
  final Map<int, MushafPageData> _globalPageCache = {};
  final Set<int> _loadingGlobalPages = {};
  final Set<int> _missingGlobalPages = {};
  final Map<int, QuranChapter> _chapterCache = {};
  int _currentGlobalPageNum = 1;
  Set<String> _bookmarkedKeys = {};
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentMushafPageIndex = 0;
  String? _selectedVerseKey;
  String? _errorMessage;
  int _lastLoadedTranslationId = -1;
  bool _lastLoadedShowWbw = false;

  final Map<String, String> _frTranslations = {};
  final Map<String, String> _enTranslations = {};
  final Map<String, String> _ruTranslations = {};
  final Set<String> _revealedHifzVerses = {};
  final Set<String> _revealedHifzWordKeys = {};
  bool _hifzWordByWord = false;
  static const String _kHifzFlagHintDismissed = 'hifz_flag_hint_dismissed';
  bool _hifzHintDismissed = true;
  final Map<String, List<({String arabic, String trans})>> _frWbw = {};
  final Map<String, List<({String arabic, String trans})>> _enWbw = {};
  bool _loadingFrTr = false;
  bool _loadingEnTr = false;
  bool _loadingRuTr = false;
  bool _loadingFrWbw = false;
  bool _loadingEnWbw = false;
  bool _frTrLoadedForChapter = false;
  bool _enTrLoadedForChapter = false;
  bool _ruTrLoadedForChapter = false;
  bool _frWbwLoadedForChapter = false;
  bool _enWbwLoadedForChapter = false;
  String? _frTrError;
  String? _enTrError;
  String? _ruTrError;

  @override
  void initState() {
    super.initState();
    GlobalStickyAudioPlayer.enterReader();
    _mushafPageController = PageController();
    final isWarshInit = ref.read(quranReadingSettingsProvider).isWarsh;
    final initialStart = (isWarshInit && WarshPageService.instance.isInitialized)
        ? WarshPageService.instance.startPageForSurah(widget.chapter.id)
        : QuranHafsMetadata.surahById(widget.chapter.id).startPage;
    _currentGlobalPageNum = initialStart.clamp(1, 604);
    _chapterCache[widget.chapter.id] = widget.chapter;
    _globalMushafController =
        PageController(initialPage: _currentGlobalPageNum - 1);
    _scrollController.addListener(_onScroll);
    Future.microtask(() {
      _loadBookmarks();
      _loadHifzHintPreference();
      _loadInitialVerses();
      _preloadGlobalNeighbors(_currentGlobalPageNum);
    });
  }

  Future<void> _loadHifzHintPreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _hifzHintDismissed = prefs.getBool(_kHifzFlagHintDismissed) ?? false;
    });
  }

  Future<void> _dismissHifzHint() async {
    setState(() => _hifzHintDismissed = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHifzFlagHintDismissed, true);
  }

  Future<void> _openJumpToPageSheet(QuranThemePalette palette, int currentPage) async {
    var pickedPage = currentPage.clamp(1, 604);
    final controller = TextEditingController(text: '$pickedPage');
    final targetPage = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final startRef = ref.read(quranReadingSettingsProvider).isWarsh &&
                  WarshPageService.instance.isInitialized
              ? WarshPageService.instance.startOfPage(pickedPage)
              : MedinaPages.startOf(pickedPage);
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                decoration: BoxDecoration(
                  color: palette.sheetBackground,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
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
                            Icons.menu_book_rounded,
                            size: 19,
                            color: palette.deepGold,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'الانتقال إلى صفحة',
                              style: AppTypography.header(
                                fontSize: 19,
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
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          SizedBox(
                            width: 88,
                            child: TextField(
                              controller: controller,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: AppTypography.phonetic(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                filled: true,
                                fillColor: palette.softSurface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: palette.goldBorder,
                                  ),
                                ),
                              ),
                              onChanged: (v) {
                                final parsed = int.tryParse(v.trim());
                                if (parsed != null &&
                                    parsed >= 1 &&
                                    parsed <= 604) {
                                  setModalState(() => pickedPage = parsed);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'ص $pickedPage من 604 • بداية سورة ${startRef.chapterId} (الآية ${startRef.verse})',
                              style: AppTypography.uiBody(
                                fontSize: 12,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: pickedPage.toDouble(),
                        min: 1,
                        max: 604,
                        activeColor: palette.deepGold,
                        inactiveColor: palette.cardBorder,
                        onChanged: (v) {
                          final p = v.round();
                          setModalState(() {
                            pickedPage = p;
                            controller.text = '$p';
                          });
                        },
                      ),
                      const SizedBox(height: 6),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, pickedPage),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.deepGold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text('فتح الصفحة $pickedPage'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    controller.dispose();
    if (targetPage != null && mounted) {
      final isWarsh = ref.read(quranReadingSettingsProvider).isWarsh;
      if (isWarsh && WarshPageService.instance.isInitialized) {
        final wRef = WarshPageService.instance.startOfPage(targetPage);
        if (ref.read(quranReadingSettingsProvider).mushafMode &&
            _globalMushafController.positions.length == 1) {
          setState(() => _currentGlobalPageNum = targetPage.clamp(1, 604));
          _globalMushafController.jumpToPage(targetPage.clamp(1, 604) - 1);
          return;
        }
        _navigateToTarget(
          (chapterId: wRef.chapterId, verseKey: '${wRef.chapterId}:${wRef.verse}'),
        );
        return;
      }
      final startRef = MedinaPages.startOf(targetPage);
      _navigateToTarget(
        (
          chapterId: startRef.chapterId,
          verseKey: '${startRef.chapterId}:${startRef.verse}',
        ),
      );
    }
  }

  void _openFlaggedVersesSheet(QuranThemePalette palette) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (ctx, modalRef, _) {
          final items = modalRef.watch(hifzFlaggedVersesProvider).toList()
            ..sort();
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.65,
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
              decoration: BoxDecoration(
                color: palette.sheetBackground,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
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
                        const Icon(
                          Icons.flag_rounded,
                          size: 19,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'آيات علّمتِها للمراجعة (${items.length})',
                            style: AppTypography.header(
                              fontSize: 18,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        if (items.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              modalRef
                                  .read(hifzFlaggedVersesProvider.notifier)
                                  .clear();
                              Navigator.pop(ctx);
                            },
                            child: const Text(
                              'مسح الكل',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'لا توجد آيات مُعلّمة الآن.',
                          textAlign: TextAlign.center,
                          style: AppTypography.uiBody(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (_, idx) {
                            final vk = items[idx];
                            final parts = vk.split(':');
                            final chId = int.tryParse(parts.first) ?? 1;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: palette.softSurface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: palette.cardBorder),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        Navigator.pop(ctx);
                                        _navigateToTarget(
                                          (chapterId: chId, verseKey: vk),
                                        );
                                      },
                                      child: Text(
                                        'الآية $vk',
                                        style: AppTypography.phonetic(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: palette.textSecondary,
                                    ),
                                    onPressed: () {
                                      modalRef
                                          .read(
                                            hifzFlaggedVersesProvider.notifier,
                                          )
                                          .remove(vk);
                                    },
                                  ),
                                ],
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
        },
      ),
    );
  }

  @override
  void dispose() {
    GlobalStickyAudioPlayer.exitReader();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _mushafPageController.dispose();
    _globalMushafController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320 &&
        !_isLoadingMore &&
        _hasMore) {
      _loadMoreVerses();
    }
  }

  Future<void> _loadBookmarks() async {
    final items = await ref.read(quranRepositoryProvider).getBookmarks();
    if (!mounted) return;
    setState(() {
      _bookmarkedKeys = items.map((e) => e.verseKey).toSet();
    });
  }

  Future<void> _loadInitialVerses() async {
    final settings = ref.read(quranReadingSettingsProvider);
    _lastLoadedTranslationId = settings.selectedTranslationId ?? -1;
    _lastLoadedShowWbw = settings.showWordByWord;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _verses.clear();
      _hasMore = true;
      _currentMushafPageIndex = 0;
    });

    try {
      final repo = ref.read(quranRepositoryProvider);
      if (settings.isWarsh) {
        await WarshPageService.instance.ensureInitialized();
        final warshBatch = await WarshPageService.instance
            .loadChapterVerses(widget.chapter.id);
        if (!mounted) return;
        final pages = <int, List<QuranVerse>>{};
        for (final v in warshBatch) {
          pages.putIfAbsent(v.pageNumber, () => []).add(v);
        }
        final sorted = pages.keys.toList()..sort();
        for (final p in sorted) {
          _globalPageCache[p] = MushafPageData(pageNumber: p, verses: pages[p]!);
        }
        final initialPage = widget.initialVerseKey != null
            ? WarshPageService.instance.pageForVerse(widget.initialVerseKey!) ??
                WarshPageService.instance.startPageForSurah(widget.chapter.id)
            : (sorted.isNotEmpty
                ? sorted.first
                : WarshPageService.instance.startPageForSurah(widget.chapter.id));
        final pageIdx = sorted.indexOf(initialPage);
        setState(() {
          _verses.addAll(warshBatch);
          _hasMore = false;
          _isLoading = false;
          _currentGlobalPageNum = initialPage.clamp(1, 604);
          _currentMushafPageIndex = pageIdx >= 0 ? pageIdx : 0;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_globalMushafController.positions.length == 1) {
            _globalMushafController.jumpToPage(_currentGlobalPageNum - 1);
          }
          if (_mushafPageController.hasClients && pageIdx > 0) {
            final isLandscape =
                MediaQuery.of(context).orientation == Orientation.landscape;
            _mushafPageController.jumpToPage(isLandscape ? pageIdx ~/ 2 : pageIdx);
          }
        });
        WarshPageService.instance.preloadNeighbors(_currentGlobalPageNum);
        final initialVerseKey = widget.initialVerseKey ??
            (warshBatch.isNotEmpty
                ? warshBatch.first.verseKey
                : '${widget.chapter.id}:1');
        await repo.saveReadingProgress(
          chapterId: widget.chapter.id,
          verseKey: initialVerseKey,
        );
        await repo.recordWirdPageRead(
          pageNumber: _currentGlobalPageNum,
          verseKey: initialVerseKey,
          defaultGoalPages: settings.dailyWirdGoalPages,
          increment: true,
        );
        if (!mounted) return;
        ref.invalidate(quranReadingProgressProvider);
        ref.invalidate(quranTodayWirdProvider);
        _ensureInlineLangData(settings);
        return;
      }

      final batch = await repo.getVersesByChapter(
        widget.chapter.id,
        translationResourceId: settings.selectedTranslationId,
        wordByWordResourceId: settings.selectedWordByWordId,
        includeWords: settings.showWordByWord,
        limit: _pageSize,
        offset: 0,
      );

      if (!mounted) return;
      setState(() {
        _verses.addAll(batch);
        _hasMore = batch.length >= _pageSize &&
            _verses.length < widget.chapter.versesCount;
        _isLoading = false;
      });

      final resumeKey = widget.initialVerseKey ??
          (batch.isNotEmpty ? batch.first.verseKey : '${widget.chapter.id}:1');
      await repo.saveReadingProgress(
        chapterId: widget.chapter.id,
        verseKey: resumeKey,
      );

      // Si l'utilisatrice reprend plus loin dans la sourate, charger jusqu'à inclure ce verset.
      if (widget.initialVerseKey != null) {
        while (_hasMore &&
            !_verses.any((v) => v.verseKey == widget.initialVerseKey)) {
          final more = await repo.getVersesByChapter(
            widget.chapter.id,
            translationResourceId: settings.selectedTranslationId,
            wordByWordResourceId: settings.selectedWordByWordId,
            includeWords: settings.showWordByWord,
            limit: _pageSize,
            offset: _verses.length,
          );
          if (!mounted) return;
          if (more.isEmpty) {
            setState(() => _hasMore = false);
            break;
          }
          setState(() {
            _verses.addAll(more);
            _hasMore = more.length >= _pageSize &&
                _verses.length < widget.chapter.versesCount;
          });
        }
      }
      // Compléter la dernière page Mushaf chargée si elle est coupée en milieu de page.
      if (_hasMore && _verses.isNotEmpty) {
        final lastPageNum = _verses.last.pageNumber;
        final more = await repo.getVersesByChapter(
          widget.chapter.id,
          translationResourceId: settings.selectedTranslationId,
          wordByWordResourceId: settings.selectedWordByWordId,
          includeWords: settings.showWordByWord,
          limit: _pageSize,
          offset: _verses.length,
        );
        if (mounted && more.isNotEmpty && more.first.pageNumber == lastPageNum) {
          setState(() {
            _verses.addAll(more);
            _hasMore = more.length >= _pageSize &&
                _verses.length < widget.chapter.versesCount;
          });
        }
      }

      final pages = _groupVersesByMushafPage();
      for (final p in pages) {
        _globalPageCache[p.pageNumber] = p;
      }
      int initialGlobalPage = _currentGlobalPageNum;
      if (widget.initialVerseKey != null) {
        final targetPageIdx = pages.indexWhere(
          (p) => p.verses.any((v) => v.verseKey == widget.initialVerseKey),
        );
        if (targetPageIdx >= 0) {
          initialGlobalPage = pages[targetPageIdx].pageNumber;
          setState(() {
            _currentMushafPageIndex = targetPageIdx;
            _currentGlobalPageNum = initialGlobalPage;
          });
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (_mushafPageController.hasClients && targetPageIdx > 0) {
              final isLandscape =
                  MediaQuery.of(context).orientation == Orientation.landscape;
              final controllerIdx =
                  isLandscape ? (targetPageIdx ~/ 2) : targetPageIdx;
              _mushafPageController.jumpToPage(controllerIdx);
            }
            if (_globalMushafController.positions.length == 1) {
              _globalMushafController.jumpToPage(initialGlobalPage - 1);
            }
          });
        }
      } else if (pages.isNotEmpty) {
        initialGlobalPage = pages.first.pageNumber;
        if (initialGlobalPage != _currentGlobalPageNum) {
          setState(() => _currentGlobalPageNum = initialGlobalPage);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _globalMushafController.positions.length == 1) {
              _globalMushafController.jumpToPage(initialGlobalPage - 1);
            }
          });
        }
      }
      _preloadGlobalNeighbors(initialGlobalPage);
      final initialVerseKey = widget.initialVerseKey ??
          (pages.isNotEmpty && pages.first.verses.isNotEmpty
              ? pages.first.verses.first.verseKey
              : '${widget.chapter.id}:1');
      await repo.recordWirdPageRead(
        pageNumber: initialGlobalPage,
        verseKey: initialVerseKey,
        defaultGoalPages: settings.dailyWirdGoalPages,
        increment: true,
      );
      if (!mounted) return;
      ref.invalidate(quranTodayWirdProvider);

      _ensureInlineLangData(settings);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            'تعذّر تحميل الآيات. تحققي من المزامنة أو اتصال الإنترنت.';
      });
    }
  }

  Future<void> _loadMoreVerses() async {
    if (_isLoadingMore || !_hasMore) return;
    final settings = ref.read(quranReadingSettingsProvider);
    setState(() => _isLoadingMore = true);
    try {
      final batch = await ref.read(quranRepositoryProvider).getVersesByChapter(
            widget.chapter.id,
            translationResourceId: settings.selectedTranslationId,
            wordByWordResourceId: settings.selectedWordByWordId,
            includeWords: settings.showWordByWord,
            limit: _pageSize,
            offset: _verses.length,
          );
      if (!mounted) return;
      setState(() {
        _verses.addAll(batch);
        _hasMore = batch.isNotEmpty &&
            batch.length >= _pageSize &&
            _verses.length < widget.chapter.versesCount;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  List<MushafPageData> _groupVersesByMushafPage() {
    if (_verses.isEmpty) return const [];
    final Map<int, List<QuranVerse>> byPage = {};
    for (final v in _verses) {
      final pageNum = v.pageNumber > 0 ? v.pageNumber : 1;
      byPage.putIfAbsent(pageNum, () => []).add(v);
    }
    final sortedPages = byPage.keys.toList()..sort();
    return sortedPages
        .map(
          (pageNum) =>
              MushafPageData(pageNumber: pageNum, verses: byPage[pageNum]!),
        )
        .toList(growable: false);
  }

  Future<void> _toggleBookmark(QuranVerse verse, {String? note}) async {
    final repo = ref.read(quranRepositoryProvider);
    final isSaved = _bookmarkedKeys.contains(verse.verseKey);
    if (isSaved && note == null) {
      await repo.deleteBookmark(verse.verseKey);
      if (!mounted) return;
      setState(() => _bookmarkedKeys.remove(verse.verseKey));
    } else {
      await repo.saveBookmark(verse.verseKey, note: note);
      if (!mounted) return;
      setState(() => _bookmarkedKeys.add(verse.verseKey));
    }
    ref.invalidate(quranBookmarksProvider);
  }

  Future<void> _promptAddNote(QuranVerse verse) async {
    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'ملاحظة على الآية ${verse.verseKey}',
          style: AppTypography.uiBody(fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'اكتبي تأملكِ أو ملاحظتكِ…',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (saved == true && controller.text.trim().isNotEmpty) {
      await _toggleBookmark(verse, note: controller.text.trim());
    }
    controller.dispose();
  }

  Future<void> _saveProgress(QuranVerse verse) async {
    await ref.read(quranRepositoryProvider).saveReadingProgress(
          chapterId: widget.chapter.id,
          verseKey: verse.verseKey,
          scrollPosition:
              _scrollController.hasClients ? _scrollController.offset : 0.0,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حفظ موضع القراءة (${verse.verseKey})'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareVerse(QuranVerse verse) async {
    await ShareCardSheet.show(
      context,
      text: verse.textUthmani,
      translation: verse.translation?.text,
      sourceLabel: '${widget.chapter.nameArabic} • ${verse.verseKey}',
      badgeLabel: 'آيَةٌ كَرِيمَةٌ',
      isQuranVerse: true,
    );
  }

  Future<void> _openTafsir(QuranVerse verse) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuranTafsirSheet(
        verse: verse,
        chapterNameArabic: widget.chapter.nameArabic,
      ),
    );
  }

  static String _toArabicIndic(int number) {
    const w = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const a = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var s = number.toString();
    for (var i = 0; i < 10; i++) {
      s = s.replaceAll(w[i], a[i]);
    }
    return s;
  }

  static String _stripTranslationHtml(String raw) {
    return raw
        .replaceAll(RegExp(r'<sup[^>]*>.*?</sup>', dotAll: true), '')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }

  void _ensureInlineLangData(QuranReadingSettings settings) {
    if (settings.translationLang == QuranTranslationLang.fr &&
        !_frTrLoadedForChapter &&
        !_loadingFrTr) {
      final hasMissingLocalFr = _verses.any(
        (v) => v.translation == null || v.translation!.text.trim().isEmpty,
      );
      if (hasMissingLocalFr || _verses.isEmpty) {
        _loadChapterRemoteTranslations(
          translationId: 136,
          cachePrefix: 'qf_fr_tr_',
          targetLang: QuranTranslationLang.fr,
        );
      }
    } else if (settings.translationLang == QuranTranslationLang.en &&
        !_enTrLoadedForChapter &&
        !_loadingEnTr) {
      _loadChapterRemoteTranslations(
        translationId: 85,
        cachePrefix: 'qf_en_tr_',
        targetLang: QuranTranslationLang.en,
      );
    } else if (settings.translationLang == QuranTranslationLang.ru &&
        !_ruTrLoadedForChapter &&
        !_loadingRuTr) {
      _loadChapterRussianKuliev();
    }
    if (settings.showWordByWord) {
      if (settings.wbwLang == QuranWbwLang.en &&
          !_enWbwLoadedForChapter &&
          !_loadingEnWbw) {
        _loadChapterWbw(isEnglish: true);
      } else if (settings.wbwLang == QuranWbwLang.fr &&
          !_frWbwLoadedForChapter &&
          !_loadingFrWbw) {
        final hasMissingLocalFrWbw = _verses.any(
          (v) =>
              v.words.isEmpty ||
              v.words.every(
                (w) =>
                    w.isEndMarker ||
                    w.translationText == null ||
                    w.translationText!.trim().isEmpty,
              ),
        );
        if (hasMissingLocalFrWbw || _verses.isEmpty) {
          _loadChapterWbw(isEnglish: false);
        }
      }
    }
  }

  Future<void> _loadChapterRemoteTranslations({
    required int translationId,
    required String cachePrefix,
    required QuranTranslationLang targetLang,
  }) async {
    final targetMap =
        targetLang == QuranTranslationLang.fr ? _frTranslations : _enTranslations;
    if (mounted) {
      setState(() {
        if (targetLang == QuranTranslationLang.fr) {
          _loadingFrTr = true;
          _frTrError = null;
        } else {
          _loadingEnTr = true;
          _enTrError = null;
        }
      });
    }

    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final cachedHits = <String, String>{};
      for (final v in _verses) {
        final c = prefs.getString('$cachePrefix${v.verseKey}');
        if (c != null && c.isNotEmpty) {
          cachedHits[v.verseKey] = c;
        }
      }
      if (cachedHits.isNotEmpty && mounted) {
        setState(() => targetMap.addAll(cachedHits));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('QuranReader cache read error: $e');
    }

    final allLoadedCached = _verses.isNotEmpty &&
        !_hasMore &&
        _verses.every((v) => targetMap.containsKey(v.verseKey));
    if (allLoadedCached) {
      if (mounted) {
        setState(() {
          if (targetLang == QuranTranslationLang.fr) {
            _loadingFrTr = false;
            _frTrLoadedForChapter = true;
          } else {
            _loadingEnTr = false;
            _enTrLoadedForChapter = true;
          }
        });
      }
      return;
    }

    if (!mounted) return;
    final apiClient = ref.read(quranApiClientProvider);
    if (!apiClient.isConfigured) {
      if (mounted) {
        setState(() {
          if (targetLang == QuranTranslationLang.fr) {
            _loadingFrTr = false;
            _frTrError = 'الترجمة الفرنسية غير متاحة بدون اتصال.';
          } else {
            _loadingEnTr = false;
            _enTrError = 'الترجمة الإنجليزية غير متاحة بدون اتصال.';
          }
        });
      }
      return;
    }

    try {
      var page = 1;
      var totalPages = 1;
      final fetched = <String, String>{};
      do {
        final json = await apiClient.getJson(
          '/verses/by_chapter/${widget.chapter.id}',
          queryParameters: {
            'translations': '$translationId',
            'translation_fields': 'resource_name,language_name',
            'per_page': '50',
            'page': '$page',
          },
        );
        final rawVerses = json['verses'];
        if (rawVerses is List) {
          for (final raw in rawVerses) {
            if (raw is! Map) continue;
            final key = raw['verse_key']?.toString();
            final trList = raw['translations'];
            if (key == null || trList is! List || trList.isEmpty) continue;
            final first = trList.first;
            if (first is! Map) continue;
            final cleaned =
                _stripTranslationHtml(first['text']?.toString() ?? '');
            if (cleaned.isNotEmpty) {
              fetched[key] = cleaned;
              prefs?.setString('$cachePrefix$key', cleaned).ignore();
            }
          }
        }
        final pagination = json['pagination'];
        if (pagination is Map && pagination['total_pages'] is int) {
          totalPages = pagination['total_pages'] as int;
        } else {
          break;
        }
        page++;
      } while (page <= totalPages && mounted);

      if (!mounted) return;
      setState(() {
        targetMap.addAll(fetched);
        if (targetLang == QuranTranslationLang.fr) {
          _loadingFrTr = false;
          _frTrLoadedForChapter = true;
        } else {
          _loadingEnTr = false;
          _enTrLoadedForChapter = true;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (targetLang == QuranTranslationLang.fr) {
          _loadingFrTr = false;
          if (targetMap.isEmpty) {
            _frTrError = 'تعذّر تحميل الترجمة الفرنسية حالياً.';
          }
        } else {
          _loadingEnTr = false;
          if (targetMap.isEmpty) {
            _enTrError = 'تعذّر تحميل الترجمة الإنجليزية حالياً.';
          }
        }
      });
    }
  }

  static final Dio _externalDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  Future<void> _loadChapterRussianKuliev() async {
    const cachePrefix = 'aq_ru_kuliev_';
    if (mounted) {
      setState(() {
        _loadingRuTr = true;
        _ruTrError = null;
      });
    }

    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final cachedHits = <String, String>{};
      for (final v in _verses) {
        final c = prefs.getString('$cachePrefix${v.verseKey}');
        if (c != null && c.isNotEmpty) cachedHits[v.verseKey] = c;
      }
      if (cachedHits.isNotEmpty && mounted) {
        setState(() => _ruTranslations.addAll(cachedHits));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('QuranReader RU cache read error: $e');
    }

    final allLoadedCached = _verses.isNotEmpty &&
        !_hasMore &&
        _verses.every((v) => _ruTranslations.containsKey(v.verseKey));
    if (allLoadedCached) {
      if (mounted) {
        setState(() {
          _loadingRuTr = false;
          _ruTrLoadedForChapter = true;
        });
      }
      return;
    }

    try {
      final resp = await _externalDio.get<dynamic>(
        'https://api.alquran.cloud/v1/surah/${widget.chapter.id}/ru.kuliev',
      );
      if (resp.statusCode != 200 || resp.data == null) {
        throw Exception('HTTP ${resp.statusCode}');
      }
      final body = resp.data is String
          ? jsonDecode(resp.data as String) as Map<String, dynamic>
          : Map<String, dynamic>.from(resp.data as Map);
      final data = body['data'];
      final ayahs = data is Map ? data['ayahs'] : null;
      final fetched = <String, String>{};
      if (ayahs is List) {
        for (final raw in ayahs) {
          if (raw is! Map) continue;
          final numInSurah = raw['numberInSurah'];
          final text = raw['text']?.toString().trim() ?? '';
          if (numInSurah != null && text.isNotEmpty) {
            final key = '${widget.chapter.id}:$numInSurah';
            fetched[key] = text;
            prefs?.setString('$cachePrefix$key', text).ignore();
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _ruTranslations.addAll(fetched);
        _loadingRuTr = false;
        _ruTrLoadedForChapter = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingRuTr = false;
        if (_ruTranslations.isEmpty) {
          _ruTrError = 'تعذّر تحميل الترجمة الروسية حالياً.';
        }
      });
    }
  }

  Future<void> _loadChapterWbw({required bool isEnglish}) async {
    final targetMap = isEnglish ? _enWbw : _frWbw;
    final cachePrefix = isEnglish ? 'qf_en_wbw_' : 'qf_fr_wbw_';
    final langCode = isEnglish ? 'en' : 'fr';

    if (mounted) {
      setState(() {
        if (isEnglish) {
          _loadingEnWbw = true;
        } else {
          _loadingFrWbw = true;
        }
      });
    }

    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final cachedHits = <String, List<({String arabic, String trans})>>{};
      for (final v in _verses) {
        final raw = prefs.getString('$cachePrefix${v.verseKey}');
        if (raw == null || raw.isEmpty) continue;
        final decoded = jsonDecode(raw);
        if (decoded is! List) continue;
        final parsed = decoded
            .whereType<Map>()
            .map(
              (m) => (
                arabic: m['a']?.toString() ?? '',
                trans: m['t']?.toString() ?? '',
              ),
            )
            .where((e) => e.arabic.isNotEmpty)
            .toList(growable: false);
        if (parsed.isNotEmpty) cachedHits[v.verseKey] = parsed;
      }
      if (cachedHits.isNotEmpty && mounted) {
        setState(() => targetMap.addAll(cachedHits));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('QuranReader cache read error: $e');
    }

    final allCached = _verses.isNotEmpty &&
        !_hasMore &&
        _verses.every((v) => targetMap.containsKey(v.verseKey));
    if (allCached) {
      if (mounted) {
        setState(() {
          if (isEnglish) {
            _loadingEnWbw = false;
            _enWbwLoadedForChapter = true;
          } else {
            _loadingFrWbw = false;
            _frWbwLoadedForChapter = true;
          }
        });
      }
      return;
    }

    if (!mounted) return;
    final apiClient = ref.read(quranApiClientProvider);
    if (!apiClient.isConfigured) {
      if (mounted) {
        setState(() {
          if (isEnglish) {
            _loadingEnWbw = false;
          } else {
            _loadingFrWbw = false;
          }
        });
      }
      return;
    }

    try {
      var page = 1;
      var totalPages = 1;
      final fetched = <String, List<({String arabic, String trans})>>{};
      do {
        final json = await apiClient.getJson(
          '/verses/by_chapter/${widget.chapter.id}',
          queryParameters: {
            'language': langCode,
            'words': 'true',
            'word_fields': 'text_uthmani,position,char_type_name',
            'per_page': '50',
            'page': '$page',
          },
        );
        final rawVerses = json['verses'];
        if (rawVerses is List) {
          for (final rawVerse in rawVerses) {
            if (rawVerse is! Map) continue;
            final key = rawVerse['verse_key']?.toString();
            final rawWords = rawVerse['words'];
            if (key == null || rawWords is! List) continue;
            final parsed = <({String arabic, String trans})>[];
            for (final raw in rawWords) {
              if (raw is! Map) continue;
              if (raw['char_type_name']?.toString() == 'end') continue;
              final arabic = raw['text_uthmani']?.toString() ?? '';
              final trMap = raw['translation'];
              final trans = trMap is Map
                  ? (trMap['text']?.toString().trim() ?? '')
                  : '';
              if (arabic.isNotEmpty) {
                parsed.add((arabic: arabic, trans: trans));
              }
            }
            if (parsed.isNotEmpty) {
              fetched[key] = parsed;
              prefs
                  ?.setString(
                    '$cachePrefix$key',
                    jsonEncode(
                      parsed.map((e) => {'a': e.arabic, 't': e.trans}).toList(),
                    ),
                  )
                  .ignore();
            }
          }
        }
        final pagination = json['pagination'];
        if (pagination is Map && pagination['total_pages'] is int) {
          totalPages = pagination['total_pages'] as int;
        } else {
          break;
        }
        page++;
      } while (page <= totalPages && mounted);

      if (!mounted) return;
      setState(() {
        targetMap.addAll(fetched);
        if (isEnglish) {
          _loadingEnWbw = false;
          _enWbwLoadedForChapter = true;
        } else {
          _loadingFrWbw = false;
          _frWbwLoadedForChapter = true;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (isEnglish) {
          _loadingEnWbw = false;
        } else {
          _loadingFrWbw = false;
        }
      });
    }
  }

  Future<void> _openTranslationLangPicker() async {
    final palette = QuranThemePalette(ThemeService().isNightMode);
    final settings = ref.read(quranReadingSettingsProvider);
    final notifier = ref.read(quranReadingSettingsProvider.notifier);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: palette.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.translate_rounded,
                        size: 19,
                        color: palette.deepGold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'اختاري لغة الترجمة',
                          style: AppTypography.header(
                            fontSize: 18,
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
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final opt in const [
                    (
                      lang: QuranTranslationLang.fr,
                      title: 'الفرنسية',
                      subtitle: 'Montada Islamic Foundation',
                    ),
                    (
                      lang: QuranTranslationLang.en,
                      title: 'الإنجليزية',
                      subtitle: 'M.A.S. Abdel Haleem',
                    ),
                    (
                      lang: QuranTranslationLang.ru,
                      title: 'الروسية',
                      subtitle: 'Elmir Kuliev',
                    ),
                  ]) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: settings.translationLang == opt.lang
                            ? palette.accentGold.withValues(alpha: 0.22)
                            : palette.softSurface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            notifier.setTranslationLang(opt.lang);
                            _ensureInlineLangData(
                              settings.copyWith(translationLang: opt.lang),
                            );
                            Navigator.pop(sheetContext);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: settings.translationLang == opt.lang
                                    ? palette.deepGold
                                    : palette.cardBorder,
                                width: settings.translationLang == opt.lang
                                    ? 1.3
                                    : 0.9,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opt.title,
                                        style: AppTypography.uiBody(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        opt.subtitle,
                                        style: AppTypography.phonetic(
                                          fontSize: 11.5,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  settings.translationLang == opt.lang
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  color: settings.translationLang == opt.lang
                                      ? palette.deepGold
                                      : palette.cardBorder,
                                  size: 21,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (settings.showWordByWord) ...[
                    const SizedBox(height: 6),
                    Divider(color: palette.cardBorder, height: 1),
                    const SizedBox(height: 12),
                    Text(
                      'لغة كلمة بكلمة',
                      style: AppTypography.uiBody(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final opt in const [
                          (lang: QuranWbwLang.fr, label: 'الفرنسية'),
                          (lang: QuranWbwLang.en, label: 'الإنجليزية'),
                        ])
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Material(
                                color: settings.wbwLang == opt.lang
                                    ? palette.deepGold
                                    : palette.softSurface,
                                shape: StadiumBorder(
                                  side: BorderSide(
                                    color: settings.wbwLang == opt.lang
                                        ? palette.deepGold
                                        : palette.cardBorder,
                                  ),
                                ),
                                child: InkWell(
                                  customBorder: const StadiumBorder(),
                                  onTap: () {
                                    notifier.setWbwLang(opt.lang);
                                    _ensureInlineLangData(
                                      settings.copyWith(wbwLang: opt.lang),
                                    );
                                    Navigator.pop(sheetContext);
                                  },
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 9),
                                    child: Text(
                                      opt.label,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.uiBody(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: settings.wbwLang == opt.lang
                                            ? const Color(0xFFFFFCF5)
                                            : palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openTranslationSheet(QuranVerse verse) async {
    final isNight = ThemeService().isNightMode;
    final palette = QuranThemePalette(isNight);
    if (!mounted) return;
    final apiClient = ref.read(quranApiClientProvider);
    final arabicFontSize = ref.read(quranReadingSettingsProvider).arabicFontSize;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VerseTranslationsSheet(
        verse: verse,
        chapterNameArabic: widget.chapter.nameArabic,
        palette: palette,
        apiClient: apiClient,
        arabicFontSize: arabicFontSize,
        isWarsh: ref.read(quranReadingSettingsProvider).isWarsh,
      ),
    );
  }

  Future<void> _openRecitationPanel({
    int startVerse = 1,
    QuranChapter? chapterOverride,
  }) async {
    final settings = ref.read(quranReadingSettingsProvider);
    final isLandscapeNow =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final useGlobalPages = settings.mushafMode && !isLandscapeNow;

    final MushafPageData? currentPage;
    final QuranChapter activeChapter;
    int? lastInJuz;

    if (settings.isWarsh && WarshPageService.instance.isInitialized) {
      currentPage = useGlobalPages
          ? _globalPageCache[_currentGlobalPageNum]
          : (_groupVersesByMushafPage().isEmpty
              ? null
              : _groupVersesByMushafPage()[
                  _currentMushafPageIndex.clamp(
                    0,
                    _groupVersesByMushafPage().length - 1,
                  )]);
      final chId = chapterOverride?.id ??
          (currentPage != null && currentPage.verses.isNotEmpty
              ? currentPage.verses.first.chapterId
              : WarshPageService.instance
                  .startOfPage(_currentGlobalPageNum)
                  .chapterId);
      activeChapter = WarshPageService.instance.chapterEntity(chId);
    } else if (chapterOverride != null) {
      activeChapter = chapterOverride;
      currentPage = useGlobalPages
          ? _globalPageCache[_currentGlobalPageNum]
          : null;
    } else if (useGlobalPages) {
      currentPage = _globalPageCache[_currentGlobalPageNum];
      if (currentPage != null && currentPage.verses.isNotEmpty) {
        activeChapter =
            _chapterForGlobalPage(_currentGlobalPageNum, currentPage);
      } else {
        final target = MedinaPages.startOf(_currentGlobalPageNum);
        final meta = QuranHafsMetadata.surahById(target.chapterId);
        activeChapter = _chapterCache[target.chapterId] ??
            QuranChapter(
              id: meta.id,
              nameArabic: meta.nameAr,
              nameSimple: meta.nameAr,
              nameComplex: meta.nameAr,
              revelationPlace: meta.isMeccan ? 'makkah' : 'madinah',
              revelationOrder: meta.id,
              versesCount: meta.versesCount,
              chapterOrder: meta.id,
              bismillahPre: meta.id != 1 && meta.id != 9,
            );
      }
      final currentJuz = currentPage?.verses.firstOrNull?.juzNumber;
      if (currentJuz != null) {
        final matchingVerses = _globalPageCache.values
            .expand((p) => p.verses)
            .where((v) =>
                v.chapterId == activeChapter.id && v.juzNumber == currentJuz)
            .map((v) => v.verseNumber);
        if (matchingVerses.isNotEmpty) {
          lastInJuz = matchingVerses.reduce((a, b) => a > b ? a : b);
        }
      }
    } else {
      final pages = _groupVersesByMushafPage();
      final safeIdx =
          pages.isEmpty ? 0 : _currentMushafPageIndex.clamp(0, pages.length - 1);
      currentPage = pages.isEmpty ? null : pages[safeIdx];
      activeChapter = widget.chapter;
      final currentJuz = currentPage?.verses.firstOrNull?.juzNumber;
      lastInJuz = currentJuz == null
          ? null
          : _verses
              .where((v) => v.juzNumber == currentJuz)
              .map((v) => v.verseNumber)
              .fold<int?>(null, (acc, n) => acc == null || n > acc ? n : acc);
    }

    final lastOnPage = currentPage?.verses
        .where((v) => v.chapterId == activeChapter.id)
        .lastOrNull
        ?.verseNumber;
    final clampedStart = startVerse.clamp(1, activeChapter.versesCount);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecitationPanelSheet(
        chapter: activeChapter,
        initialStartVerse: clampedStart,
        lastVerseOnCurrentPage: lastOnPage,
        lastVerseInCurrentJuz: lastInJuz,
      ),
    );
  }

  /// Synchronise automatiquement la page du Mushaf avec le verset en cours de récitation.
  void _syncPageWithAudioVerse(
    String? audioVerseKey,
    List<MushafPageData> pages,
    bool highlightEnabled,
  ) {
    if (!highlightEnabled || audioVerseKey == null || pages.isEmpty) return;
    if (!_mushafPageController.hasClients) return;
    final targetIdx = pages.indexWhere(
      (p) => p.verses.any((v) => v.verseKey == audioVerseKey),
    );
    if (targetIdx != -1 && targetIdx != _currentMushafPageIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_mushafPageController.hasClients) return;
        _mushafPageController.animateToPage(
          targetIdx,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> _openSettingsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const QuranSettingsSheet(),
    );
    if (!mounted) return;
    final settings = ref.read(quranReadingSettingsProvider);
    final nextTrId = settings.selectedTranslationId ?? -1;
    if (nextTrId != _lastLoadedTranslationId ||
        settings.showWordByWord != _lastLoadedShowWbw) {
      await _loadInitialVerses();
    } else {
      _ensureInlineLangData(settings);
    }
  }

  Future<void> _navigateToTarget(
    ({int chapterId, String? verseKey}) target,
  ) async {
    final isWarsh = ref.read(quranReadingSettingsProvider).isWarsh;
    var chapter =
        await ref.read(quranRepositoryProvider).getChapterById(target.chapterId);
    if (chapter == null && isWarsh) {
      await WarshPageService.instance.ensureInitialized();
      chapter = WarshPageService.instance.chapterEntity(target.chapterId);
    }
    if (chapter == null || !mounted) return;
    Navigator.pushReplacement(
      context,
      BookPageRoute(
        page: QuranReaderScreen(
          chapter: chapter,
          initialVerseKey: target.verseKey,
        ),
      ),
    );
  }

  /// Feuille d'options complète au clic sur un verset du Mushaf.
  Future<void> _openVerseOptionsSheet(QuranVerse verse) async {
    setState(() => _selectedVerseKey = verse.verseKey);

    QuranVerse resolvedVerse = verse;
    final settings = ref.read(quranReadingSettingsProvider);
    if (!settings.isWarsh && resolvedVerse.words.isEmpty) {
      final detailed = await ref.read(quranRepositoryProvider).getVerseByKey(
            verse.verseKey,
            translationResourceId: settings.selectedTranslationId,
            wordByWordResourceId: settings.selectedWordByWordId,
            includeWords: true,
          );
      if (detailed != null) {
        resolvedVerse = detailed;
      }
    }

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final isNightMode = ThemeService().isNightMode;
            final palette = QuranThemePalette(isNightMode);
            final isBookmarked =
                _bookmarkedKeys.contains(resolvedVerse.verseKey);

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                decoration: BoxDecoration(
                  color: palette.sheetBackground,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(26)),
                  border: Border.all(color: palette.goldBorder),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: palette.accentGold.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${widget.chapter.nameArabic} • ${resolvedVerse.verseKey}',
                                style: AppTypography.uiBody(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: palette.deepGold,
                                ),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                color: palette.textSecondary,
                              ),
                              onPressed: () => Navigator.pop(sheetContext),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // بطاقة الآية المتمركزة بإطار ذهبي مزدوج
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: palette.softSurface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: palette.goldBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color:
                                    palette.accentGold.withValues(alpha: 0.32),
                                width: 0.7,
                              ),
                            ),
                            child: Text(
                              settings.isWarsh
                                  ? '${resolvedVerse.textUthmani} ﴿${_toArabicIndic(resolvedVerse.verseNumber)}﴾'
                                  : '${resolvedVerse.textUthmani} ﴿${_toArabicIndic(resolvedVerse.verseNumber)}﴾',
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: (settings.isWarsh
                                      ? TextStyle(
                                          fontFamily: WarshPageService.fontFamily,
                                          fontSize: settings.arabicFontSize,
                                          color: palette.textPrimary,
                                        )
                                      : AppTypography.scheherazade(
                                          fontSize: settings.arabicFontSize,
                                          color: palette.textPrimary,
                                        ))
                                  .copyWith(height: 1.85),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // زر الاستماع الرئيسي البارز
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _openRecitationPanel(
                                startVerse: resolvedVerse.verseNumber,
                              );
                            },
                            icon:
                                const Icon(Icons.headphones_rounded, size: 19),
                            label: Text(
                              'استماع إلى الآية',
                              style: AppTypography.header(
                                fontSize: 15.5,
                                color: const Color(0xFFFFFCF5),
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: palette.deepGold,
                              foregroundColor: const Color(0xFFFFFCF5),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // شبكة متوازنة 3 × 2 نظيفة ومختصرة (بدون تكرار الترجمة أو كلمة بكلمة)
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 2.35,
                          children: [
                            ActionChipButton(
                              palette: palette,
                              icon: isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              label: isBookmarked ? 'محفوظة' : 'علامة',
                              onTap: () async {
                                await _toggleBookmark(resolvedVerse);
                                setSheetState(() {});
                              },
                            ),
                            ActionChipButton(
                              palette: palette,
                              icon: Icons.edit_note_rounded,
                              label: 'ملاحظة',
                              onTap: () {
                                Navigator.pop(sheetContext);
                                _promptAddNote(resolvedVerse);
                              },
                            ),
                            ActionChipButton(
                              palette: palette,
                              icon: Icons.menu_book_outlined,
                              label: 'التفسير',
                              onTap: () {
                                Navigator.pop(sheetContext);
                                _openTafsir(resolvedVerse);
                              },
                            ),
                            ActionChipButton(
                              palette: palette,
                              icon: Icons.translate_rounded,
                              label: 'الترجمة',
                              onTap: () {
                                Navigator.pop(sheetContext);
                                _openTranslationSheet(resolvedVerse);
                              },
                            ),
                            ActionChipButton(
                              palette: palette,
                              icon: Icons.flag_outlined,
                              label: 'حفظ القراءة',
                              onTap: () => _saveProgress(resolvedVerse),
                            ),
                            ActionChipButton(
                              palette: palette,
                              icon: Icons.share_outlined,
                              label: 'مشاركة',
                              onTap: () => _shareVerse(resolvedVerse),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (mounted) {
      setState(() => _selectedVerseKey = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<QuranReadingSettings>(quranReadingSettingsProvider,
        (prev, next) {
      if (prev != null && prev.riwaya != next.riwaya) {
        _globalPageCache.clear();
        _missingGlobalPages.clear();
        _loadInitialVerses();
        return;
      }
      if (prev?.translationLang != next.translationLang ||
          prev?.wbwLang != next.wbwLang ||
          prev?.showWordByWord != next.showWordByWord) {
        _ensureInlineLangData(next);
      }
    });
    final settings = ref.watch(quranReadingSettingsProvider);
    final audioState = ref.watch(quranAudioStateProvider).value;
    final wird = ref.watch(quranTodayWirdProvider).value;
    final pages = _groupVersesByMushafPage();
    final isLandscapeNow =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final useGlobalPages = settings.mushafMode && !isLandscapeNow;
    final safeIndex =
        pages.isEmpty ? 0 : _currentMushafPageIndex.clamp(0, pages.length - 1);
    final currentPage = useGlobalPages
        ? (_globalPageCache[_currentGlobalPageNum] ??
            MushafPageData(
              pageNumber: _currentGlobalPageNum,
              verses: const [],
            ))
        : (pages.isEmpty ? null : pages[safeIndex]);
    final firstVerse = currentPage?.verses.firstOrNull;
    final isPageBookmarked =
        firstVerse != null && _bookmarkedKeys.contains(firstVerse.verseKey);
    final ribbonState = ref.watch(mushafRibbonBookmarksProvider);
    final ribbonsOnPage = currentPage == null
        ? const <MushafRibbonBookmark>[]
        : ribbonState.ribbonsForPage(currentPage.pageNumber);
    final activeChapterForRibbon = useGlobalPages && currentPage != null
        ? _chapterForGlobalPage(_currentGlobalPageNum, currentPage).id
        : widget.chapter.id;

    if (settings.mushafMode) {
      _syncPageWithAudioVerse(
        audioState?.verseKey,
        pages,
        settings.highlightPlayingVerse,
      );
    }

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final palette = QuranThemePalette(isNightMode);
        final pageTheme = palette.effectivePageTheme(settings);
        final useFloralBg =
            !settings.mushafMode || pageTheme == MushafPageTheme.floral;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: useFloralBg
              ? Colors.transparent
              : palette.mushafPageBackground(pageTheme),
          drawer: QuranMenuDrawer(
            currentPageNumber: currentPage?.pageNumber,
            currentChapterName: useGlobalPages && currentPage != null
                ? _chapterForGlobalPage(_currentGlobalPageNum, currentPage)
                    .nameArabic
                : widget.chapter.nameArabic,
            currentVerseKey: firstVerse?.verseKey,
            onNavigateTarget: _navigateToTarget,
            onOpenSettings: _openSettingsSheet,
          ),
          // Structure Stack unique et stable : changer `خلفية العرض` ne démonte jamais
          // le `PageView` et conserve donc exactement la même page du Mushaf.
          body: Stack(
            children: [
              Positioned.fill(
                child: useFloralBg
                    ? Image.asset(
                        isNightMode
                            ? 'assets/images/background_night.jpg'
                            : 'assets/images/background_v3.png',
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      )
                    : ColoredBox(
                        color: palette.mushafPageBackground(pageTheme),
                      ),
              ),
              _buildFullScaffoldContent(
                palette: palette,
                settings: settings,
                audioState: audioState,
                wird: wird,
                pages: pages,
                safeIndex: safeIndex,
                currentPage: currentPage,
                firstVerse: firstVerse,
                isPageBookmarked: isPageBookmarked,
                ribbonsOnPage: ribbonsOnPage,
                activeChapterForRibbon: activeChapterForRibbon,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFullScaffoldContent({
    required QuranThemePalette palette,
    required QuranReadingSettings settings,
    required QuranAudioPlaybackState? audioState,
    required QuranWirdSummary? wird,
    required List<MushafPageData> pages,
    required int safeIndex,
    required MushafPageData? currentPage,
    required QuranVerse? firstVerse,
    required bool isPageBookmarked,
    required List<MushafRibbonBookmark> ribbonsOnPage,
    required int activeChapterForRibbon,
  }) {
    final currentPageNum = currentPage?.pageNumber ?? 1;
    void openRibbonsSheet() {
      MushafRibbonsSheet.show(
        context,
        currentPageNumber: currentPageNum,
        currentChapterId: activeChapterForRibbon,
        currentVerseKey: firstVerse?.verseKey,
        onJumpToRibbon: (ribbon) {
          if (!ribbon.isPlaced) return;
          final targetPage = ribbon.pageNumber!;
          final targetCh = ribbon.chapterId ??
              MedinaPages.startOf(targetPage).chapterId;
          if (settings.mushafMode && pages.isNotEmpty) {
            _openKhatmaPage(targetPage, pages);
          } else {
            _navigateToTarget(
              (chapterId: targetCh, verseKey: ribbon.verseKey),
            );
          }
        },
        onOpenVerseBookmarks: () => Navigator.push(
          context,
          BookPageRoute(page: const QuranBookmarksScreen()),
        ),
      );
    }

    return SafeArea(
      child: Column(
        children: [
          // En-tête fin façon Mushaf (masqué en mode التركيز)
          if (!settings.immersiveMode)
            _MushafTopHeader(
              chapter: widget.chapter,
              pageData: currentPage,
              palette: palette,
              isBookmarked: isPageBookmarked,
              isWarsh: settings.isWarsh,
              ribbonsOnPage: ribbonsOnPage,
              onBack: () => Navigator.pop(context),
              onPageTap: currentPage == null
                  ? null
                  : () => _openJumpToPageSheet(palette, currentPage.pageNumber),
              onBookmarkTap: openRibbonsSheet,
            ),
          // Zone de lecture principale (ضغط مزدوج للتبديل السلس إلى وضع التركيز)
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: settings.immersiveMode
                        ? () => ref
                            .read(quranReadingSettingsProvider.notifier)
                            .toggleImmersiveMode()
                        : null,
                    onDoubleTap: () => ref
                        .read(quranReadingSettingsProvider.notifier)
                        .toggleImmersiveMode(),
                    child: _buildBody(
                      palette,
                      settings,
                      audioState,
                      pages,
                      safeIndex,
                    ),
                  ),
                ),
                // شريط/شرائط حريرية ملونة متدلية بلطف من الحافة العلوية عند وجود فاصل على هذه الصفحة
                if (ribbonsOnPage.isNotEmpty && !settings.immersiveMode)
                  Positioned(
                    top: 0,
                    left: 18,
                    child: GestureDetector(
                      onTap: openRibbonsSheet,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: ribbonsOnPage
                            .take(3)
                            .map(
                              (r) => Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Tooltip(
                                  message: r.name,
                                  child: ColoredSilkRibbonBadge(
                                    color: r.color,
                                    width: 14,
                                    height: 28,
                                  ),
                                ),
                              ),
                            )
                            .toList(growable: false),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Mini barre audio (reste visible en pause, entre répétitions et après fin jusqu'à إيقاف)
          if (audioState != null &&
              (audioState.verseKey != null ||
                  audioState.isPlaying ||
                  audioState.isLoading ||
                  audioState.isPausingBetweenRepeats ||
                  audioState.errorMessage != null) &&
              !settings.immersiveMode)
            MiniAudioBar(
              state: audioState,
              palette: palette,
              service: ref.read(quranAudioServiceProvider),
              onOpenSettings: () {
                QuranChapter? playingChapter;
                final playingId = audioState.chapterId;
                if (playingId != null) {
                  final meta = QuranHafsMetadata.surahById(playingId);
                  playingChapter = _chapterCache[playingId] ??
                      QuranChapter(
                        id: meta.id,
                        nameArabic: meta.nameAr,
                        nameSimple: meta.nameAr,
                        nameComplex: meta.nameAr,
                        revelationPlace: meta.isMeccan ? 'makkah' : 'madinah',
                        revelationOrder: meta.id,
                        versesCount: meta.versesCount,
                        chapterOrder: meta.id,
                        bismillahPre: meta.id != 1 && meta.id != 9,
                      );
                }
                final maxVerses =
                    playingChapter?.versesCount ?? widget.chapter.versesCount;
                _openRecitationPanel(
                  chapterOverride: playingChapter,
                  startVerse: audioState.verseKey != null
                      ? QuranAudioService.verseNumberFromKey(audioState.verseKey!)
                          .clamp(1, maxVerses)
                      : (firstVerse?.verseNumber ?? 1),
                );
              },
            ),
          // Barre inférieure fixe à 6 icônes (masquée en mode التركيز)
          if (!settings.immersiveMode)
            MushafBottomBar(
              palette: palette,
              wirdProgress: wird?.progress ?? 0.0,
              onMenu: () => _scaffoldKey.currentState?.openDrawer(),
              onWird: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => QuranWirdSheet(
                  currentPage: currentPage?.pageNumber,
                  currentVerseKey: firstVerse?.verseKey,
                  onOpenPage: (targetPage) =>
                      _openKhatmaPage(targetPage, pages),
                ),
              ),
              onFocus: () => ref
                  .read(quranReadingSettingsProvider.notifier)
                  .toggleImmersiveMode(),
              onRecitation: () {
                final isGlobal = settings.mushafMode &&
                    MediaQuery.of(context).orientation != Orientation.landscape;
                final fallbackVerse = isGlobal
                    ? MedinaPages.startOf(_currentGlobalPageNum).verse
                    : 1;
                _openRecitationPanel(
                  startVerse: firstVerse?.verseNumber ?? fallbackVerse,
                );
              },
              onDisplay: _openSettingsSheet,
            ),
        ],
      ),
    );
  }

  Future<void> _ensureGlobalPageLoaded(int pageNumber) async {
    if (pageNumber < 1 || pageNumber > 604) return;
    if (_globalPageCache.containsKey(pageNumber) ||
        _loadingGlobalPages.contains(pageNumber) ||
        _missingGlobalPages.contains(pageNumber)) {
      return;
    }
    _loadingGlobalPages.add(pageNumber);
    try {
      final isWarsh = ref.read(quranReadingSettingsProvider).isWarsh;
      if (isWarsh) {
        final verses = await WarshPageService.instance.loadPageVerses(pageNumber);
        for (final v in verses) {
          if (!_chapterCache.containsKey(v.chapterId)) {
            _chapterCache[v.chapterId] =
                WarshPageService.instance.chapterEntity(v.chapterId);
          }
        }
        if (!mounted) return;
        setState(() {
          _missingGlobalPages.remove(pageNumber);
          _globalPageCache[pageNumber] =
              MushafPageData(pageNumber: pageNumber, verses: verses);
        });
        return;
      }
      final local = ref.read(quranLocalDataSourceProvider);
      final verses = await local.getVersesByPage(pageNumber);
      final chIds = verses.map((v) => v.chapterId).toSet();
      for (final chId in chIds) {
        if (!_chapterCache.containsKey(chId)) {
          final ch = await local.getChapterById(chId);
          if (ch != null) _chapterCache[chId] = ch;
        }
      }
      if (!mounted) return;
      if (verses.isNotEmpty) {
        setState(() {
          _missingGlobalPages.remove(pageNumber);
          _globalPageCache[pageNumber] =
              MushafPageData(pageNumber: pageNumber, verses: verses);
        });
      } else {
        _missingGlobalPages.add(pageNumber);
      }
    } catch (_) {
      // صامت: ستظهر الصفحة من QCF عند توفرها أو رسالة مزامنة لطيفة
    } finally {
      _loadingGlobalPages.remove(pageNumber);
    }
  }

  void _preloadGlobalNeighbors(int pageNumber) {
    _ensureGlobalPageLoaded(pageNumber);
    _ensureGlobalPageLoaded(pageNumber - 1);
    _ensureGlobalPageLoaded(pageNumber + 1);
  }

  QuranChapter _chapterForGlobalPage(int pageNumber, MushafPageData? data) {
    final firstChId = data?.verses.firstOrNull?.chapterId;
    if (firstChId != null) {
      final cached = _chapterCache[firstChId];
      if (cached != null) return cached;
      final meta = QuranHafsMetadata.surahById(firstChId);
      return QuranChapter(
        id: meta.id,
        nameArabic: meta.nameAr,
        nameSimple: meta.nameAr,
        nameComplex: meta.nameAr,
        revelationPlace: meta.isMeccan ? 'makkah' : 'madinah',
        revelationOrder: meta.id,
        versesCount: meta.versesCount,
        chapterOrder: meta.id,
        bismillahPre: meta.id != 1 && meta.id != 9,
      );
    }
    return widget.chapter;
  }

  Future<void> _onGlobalMushafPageChanged(
    int index,
    QuranReadingSettings settings,
  ) async {
    final pageNum = (index + 1).clamp(1, 604);
    setState(() => _currentGlobalPageNum = pageNum);
    _preloadGlobalNeighbors(pageNum);

    final cached = _globalPageCache[pageNum];
    final firstVerse = cached?.verses.firstOrNull;
    final repo = ref.read(quranRepositoryProvider);
    final refTarget = settings.isWarsh && WarshPageService.instance.isInitialized
        ? WarshPageService.instance.startOfPage(pageNum)
        : MedinaPages.startOf(pageNum);
    final chapterId = firstVerse?.chapterId ?? refTarget.chapterId;
    final verseKey =
        firstVerse?.verseKey ?? '${refTarget.chapterId}:${refTarget.verse}';

    await repo.saveReadingProgress(chapterId: chapterId, verseKey: verseKey);
    await repo.recordWirdPageRead(
      pageNumber: pageNum,
      verseKey: verseKey,
      defaultGoalPages: settings.dailyWirdGoalPages,
      increment: true,
    );
    if (!mounted) return;
    ref.invalidate(quranReadingProgressProvider);
    ref.invalidate(quranTodayWirdProvider);
  }

  Widget _buildGlobalMushafPageView({
    required QuranThemePalette palette,
    required QuranReadingSettings settings,
    required QuranAudioPlaybackState? audioState,
  }) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PageView.builder(
        key: ValueKey('mushaf_global_${widget.chapter.id}_${widget.initialVerseKey ?? ''}'),
        controller: _globalMushafController,
        scrollDirection:
            settings.verticalScroll ? Axis.vertical : Axis.horizontal,
        physics: const PageScrollPhysics(parent: BouncingScrollPhysics()),
        itemCount: 604,
        onPageChanged: (index) => _onGlobalMushafPageChanged(index, settings),
        itemBuilder: (context, index) {
          final pageNum = index + 1;
          final pageData = _globalPageCache[pageNum] ??
              MushafPageData(pageNumber: pageNum, verses: const []);
          if (!_globalPageCache.containsKey(pageNum) &&
              !_missingGlobalPages.contains(pageNum)) {
            Future.microtask(() => _ensureGlobalPageLoaded(pageNum));
          }
          final pageChapter = _chapterForGlobalPage(pageNum, pageData);
          final isOpeningFirstPage =
              pageNum == 1 || pageNum == 2;
          final showBismillah = isOpeningFirstPage && pageNum == 2;
          final isFloralPage =
              palette.effectivePageTheme(settings) == MushafPageTheme.floral;

          return AnimatedBuilder(
            animation: _globalMushafController,
            builder: (context, child) {
              var dragFactor = 0.0;
              if (_globalMushafController.positions.length == 1 &&
                  _globalMushafController.position.haveDimensions) {
                final page = _globalMushafController.page ??
                    (_currentGlobalPageNum - 1).toDouble();
                dragFactor = (page - index).abs().clamp(0.0, 1.0);
              }
              // لا نضع ظلاً أسود تحت خلفية الزهور الشفافة حتى لا تصبح الصفحة رمادية أثناء التقليب.
              return DecoratedBox(
                decoration: BoxDecoration(
                  boxShadow: !isFloralPage &&
                          dragFactor > 0.01 &&
                          !settings.verticalScroll
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: (palette.isNightMode ? 0.34 : 0.14) *
                                  (1.0 - dragFactor * 0.45),
                            ),
                            blurRadius: 16,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: child,
              );
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isTablet = constraints.maxWidth > 540;
                final horizontalPad = isTablet ? 18.0 : 7.0;
                final verticalPad = isTablet ? 10.0 : 5.0;
                final maxPageWidth = (constraints.maxWidth - horizontalPad * 2)
                    .clamp(240.0, isTablet ? 560.0 : double.infinity);
                final maxPageHeight =
                    (constraints.maxHeight - verticalPad * 2)
                        .clamp(260.0, double.infinity);

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPad,
                    vertical: verticalPad,
                  ),
                  child: Center(
                    child: SizedBox(
                      width: maxPageWidth,
                      height: maxPageHeight,
                      child: settings.isWarsh
                          ? WarshMushafPageCard(
                              pageNumber: pageNum,
                              palette: palette,
                              settings: settings,
                              selectedVerseKey: _selectedVerseKey,
                              activeAudioVerseKey:
                                  settings.highlightPlayingVerse
                                      ? audioState?.verseKey
                                      : null,
                              bookmarkedKeys: _bookmarkedKeys,
                              onVerseTap: _openVerseOptionsSheet,
                              hifzTestActive: settings.hifzMode,
                              hifzWordByWord: _hifzWordByWord,
                              revealedVerses: _revealedHifzVerses,
                              revealedWordKeys: _revealedHifzWordKeys,
                              flaggedVerses: ref.watch(hifzFlaggedVersesProvider),
                              onRevealVerse: (verse) {
                                setState(() {
                                  if (!_revealedHifzVerses.add(verse.verseKey)) {
                                    _revealedHifzVerses.remove(verse.verseKey);
                                    _revealedHifzWordKeys.removeWhere(
                                      (k) => k.startsWith('${verse.verseKey}#'),
                                    );
                                  }
                                });
                              },
                              onRevealWord: (verse, word) {
                                setState(() {
                                  _revealedHifzWordKeys
                                      .add('${verse.verseKey}#${word.position}');
                                });
                              },
                              onToggleFlagVerse: (verse) async {
                                final messenger = ScaffoldMessenger.of(context);
                                final wasFlagged = ref
                                    .read(hifzFlaggedVersesProvider)
                                    .contains(verse.verseKey);
                                await ref
                                    .read(hifzFlaggedVersesProvider.notifier)
                                    .toggle(verse.verseKey);
                                if (mounted) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      duration: const Duration(seconds: 2),
                                      content: Text(
                                        !wasFlagged
                                            ? 'تم تعليم الآية ${verse.verseNumber} للمراجعة.'
                                            : 'تمت إزالة علامة المراجعة من الآية ${verse.verseNumber}.',
                                      ),
                                    ),
                                  );
                                }
                              },
                            )
                          : MushafPageCard(
                        chapter: pageChapter,
                        pageData: pageData,
                        apiClient: ref.read(quranApiClientProvider),
                        showHeaderAndBismillah: isOpeningFirstPage,
                        showBismillah: showBismillah,
                        palette: palette,
                        settings: settings,
                        selectedVerseKey: _selectedVerseKey,
                        activeAudioVerseKey: settings.highlightPlayingVerse
                            ? audioState?.verseKey
                            : null,
                        bookmarkedKeys: _bookmarkedKeys,
                        onVerseTap: _openVerseOptionsSheet,
                        availableWidth: maxPageWidth,
                        availableHeight: maxPageHeight,
                        hifzTestActive: settings.hifzMode,
                        hifzWordByWord: _hifzWordByWord,
                        revealedVerses: _revealedHifzVerses,
                        revealedWordKeys: _revealedHifzWordKeys,
                        flaggedVerses: ref.watch(hifzFlaggedVersesProvider),
                        onRevealVerse: (verse) {
                          setState(() {
                            if (!_revealedHifzVerses.add(verse.verseKey)) {
                              _revealedHifzVerses.remove(verse.verseKey);
                              _revealedHifzWordKeys.removeWhere(
                                (k) => k.startsWith('${verse.verseKey}#'),
                              );
                            }
                          });
                        },
                        onRevealWord: (verse, word) {
                          setState(() {
                            _revealedHifzWordKeys
                                .add('${verse.verseKey}#${word.position}');
                          });
                        },
                        onToggleFlagVerse: (verse) async {
                          final messenger = ScaffoldMessenger.of(context);
                          final wasFlagged = ref
                              .read(hifzFlaggedVersesProvider)
                              .contains(verse.verseKey);
                          await ref
                              .read(hifzFlaggedVersesProvider.notifier)
                              .toggle(verse.verseKey);
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                duration: const Duration(seconds: 2),
                                content: Text(
                                  !wasFlagged
                                      ? 'تم تعليم الآية ${verse.verseNumber} للمراجعة.'
                                      : 'تمت إزالة علامة المراجعة من الآية ${verse.verseNumber}.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _openKhatmaPage(
    int targetPage,
    List<MushafPageData> currentPages,
  ) async {
    final safePage = targetPage.clamp(1, 604);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    if (!isLandscape && _globalMushafController.positions.length == 1) {
      _preloadGlobalNeighbors(safePage);
      if ((safePage - _currentGlobalPageNum).abs() <= 4) {
        _globalMushafController.animateToPage(
          safePage - 1,
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeInOutCubic,
        );
      } else {
        setState(() => _currentGlobalPageNum = safePage);
        _globalMushafController.jumpToPage(safePage - 1);
      }
      return;
    }
    final localIdx = currentPages.indexWhere((p) => p.pageNumber == safePage);
    if (localIdx >= 0 && _mushafPageController.hasClients) {
      setState(() => _currentMushafPageIndex = localIdx);
      _mushafPageController.animateToPage(
        localIdx,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    final target = ref.read(quranReadingSettingsProvider).isWarsh &&
            WarshPageService.instance.isInitialized
        ? WarshPageService.instance.startOfPage(safePage)
        : MedinaPages.startOf(safePage);
    final isWarsh = ref.read(quranReadingSettingsProvider).isWarsh;
    var chapter =
        await ref.read(quranRepositoryProvider).getChapterById(target.chapterId);
    if (chapter == null && isWarsh) {
      await WarshPageService.instance.ensureInitialized();
      chapter = WarshPageService.instance.chapterEntity(target.chapterId);
    }
    if (!mounted) return;
    if (chapter != null) {
      Navigator.pushReplacement(
        context,
        BookPageRoute(
          page: QuranReaderScreen(
            chapter: chapter,
            initialVerseKey: '${target.chapterId}:${target.verse}',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'الصفحة $targetPage غير متوفرة محلياً بعد. يمكنكِ مزامنتها من صفحة المزامنة.',
          ),
        ),
      );
    }
  }

  Future<void> _onMushafPageChanged(
    int actualIdx,
    List<MushafPageData> pages,
    QuranReadingSettings settings,
  ) async {
    if (actualIdx < 0 || actualIdx >= pages.length) return;
    setState(() => _currentMushafPageIndex = actualIdx);
    final p = pages[actualIdx];
    final firstKey = p.verses.first.verseKey;
    final repo = ref.read(quranRepositoryProvider);
    await repo.saveReadingProgress(
      chapterId: widget.chapter.id,
      verseKey: firstKey,
    );
    await repo.recordWirdPageRead(
      pageNumber: p.pageNumber,
      verseKey: firstKey,
      defaultGoalPages: settings.dailyWirdGoalPages,
      increment: true,
    );
    if (!mounted) return;
    ref.invalidate(quranReadingProgressProvider);
    ref.invalidate(quranTodayWirdProvider);

    if (actualIdx >= pages.length - 3 && _hasMore && !_isLoadingMore) {
      _loadMoreVerses();
    }
  }

  Widget _buildBody(
    QuranThemePalette palette,
    QuranReadingSettings settings,
    QuranAudioPlaybackState? audioState,
    List<MushafPageData> pages,
    int safeIndex,
  ) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: palette.deepGold),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: AppTypography.uiBody(
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
        ),
      );
    }

    if (_verses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'لا توجد آيات محفوظة محلياً لهذه السورة بعد. شغّلي المزامنة من شاشة القرآن.',
            textAlign: TextAlign.center,
            style: AppTypography.uiBody(
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
        ),
      );
    }

    final isLandscapeNow =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final currentPage =
        pages.isEmpty ? null : pages[_currentMushafPageIndex.clamp(0, pages.length - 1)];
    final activeHifzVerses = (settings.mushafMode && !isLandscapeNow)
        ? (_globalPageCache[_currentGlobalPageNum]?.verses ?? _verses)
        : (currentPage?.verses ?? _verses);
    final toolbar = settings.hifzMode
        ? _buildInlineHifzToolbar(
            palette: palette,
            currentVerses: activeHifzVerses,
          )
        : null;

    final Widget content;
    if (settings.mushafMode) {
      final isLandscape =
          MediaQuery.of(context).orientation == Orientation.landscape;
      if (!isLandscape) {
        content = _buildGlobalMushafPageView(
          palette: palette,
          settings: settings,
          audioState: audioState,
        );
      } else {
        content = Directionality(
          textDirection: TextDirection.rtl,
          child: PageView.builder(
            key: PageStorageKey('mushaf_page_view_${widget.chapter.id}'),
            controller: _mushafPageController,
            scrollDirection:
                settings.verticalScroll ? Axis.vertical : Axis.horizontal,
            itemCount: (pages.length / 2).ceil(),
            onPageChanged: (index) {
              _onMushafPageChanged(index * 2, pages, settings);
            },
            itemBuilder: (context, index) {
              final rightIdx = index * 2;
              final leftIdx = rightIdx + 1;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1040),
                    child: LayoutBuilder(
                      builder: (context, spreadConstraints) {
                        final halfWidth =
                            ((spreadConstraints.maxWidth - 10) / 2)
                                .clamp(220.0, 515.0);
                        final pageHeight = spreadConstraints.maxHeight;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: halfWidth,
                              height: pageHeight,
                              child: _buildMushafPageCard(
                                pages[rightIdx],
                                isFirstPageOfSurah: rightIdx == 0,
                                palette: palette,
                                settings: settings,
                                audioState: audioState,
                                maxWidth: halfWidth,
                                maxHeight: pageHeight,
                              ),
                            ),
                            if (leftIdx < pages.length) ...[
                              Container(
                                width: 10,
                                height: pageHeight,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black.withValues(alpha: 0.08),
                                      Colors.black.withValues(alpha: 0.20),
                                      Colors.black.withValues(alpha: 0.08),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: halfWidth,
                                height: pageHeight,
                                child: _buildMushafPageCard(
                                  pages[leftIdx],
                                  isFirstPageOfSurah: false,
                                  palette: palette,
                                  settings: settings,
                                  audioState: audioState,
                                  maxWidth: halfWidth,
                                  maxHeight: pageHeight,
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }
    } else {
      content = _buildVerseListView(palette, settings, audioState);
    }

    // نبقي المحتوى في نفس الموضع داخل شجرة العناصر دومًا عند تبديل وضع الحفظ
    // حتى لا يرتبط `PageController` بـ `PageView` قديم وجديد في الإطار نفسه.
    return Column(
      children: [
        ?toolbar,
        Expanded(child: content),
      ],
    );
  }

  Widget _buildInlineHifzToolbar({
    required QuranThemePalette palette,
    required List<QuranVerse> currentVerses,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: palette.cardBackground.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: palette.goldBorder.withValues(alpha: 0.72),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // وضع آية بآية / كلمة بكلمة مباشرةً داخل صفحة المصحف
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: palette.softSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HifzModeMiniTab(
                      palette: palette,
                      label: 'آية بآية',
                      selected: !_hifzWordByWord,
                      onTap: () => setState(() => _hifzWordByWord = false),
                    ),
                    _HifzModeMiniTab(
                      palette: palette,
                      label: 'كلمة بكلمة',
                      selected: _hifzWordByWord,
                      onTap: () => setState(() => _hifzWordByWord = true),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (ref.watch(hifzFlaggedVersesProvider).isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openFlaggedVersesSheet(palette),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.redAccent.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.flag_rounded,
                            size: 12,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${ref.watch(hifzFlaggedVersesProvider).length}',
                            style: AppTypography.phonetic(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Tooltip(
                  message: 'اضغطي مطوّلاً على أي آية لتعليم خطأ',
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 30,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.flag_outlined,
                      size: 17,
                      color: Colors.redAccent.withValues(alpha: 0.7),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            duration: Duration(seconds: 3),
                            content: Text(
                              'اضغطي مطوّلاً على أي آية لتعليم موضع الخطأ للمراجعة.',
                            ),
                          ),
                        );
                    },
                  ),
                ),
              Tooltip(
                message: 'كشف الكل',
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.visibility_outlined,
                    size: 18,
                    color: palette.deepGold,
                  ),
                  onPressed: () {
                    setState(() {
                      for (final v in currentVerses) {
                        _revealedHifzVerses.add(v.verseKey);
                      }
                    });
                  },
                ),
              ),
              Tooltip(
                message: 'إخفاء الكل',
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.visibility_off_outlined,
                    size: 18,
                    color: palette.deepGold,
                  ),
                  onPressed: () {
                    setState(() {
                      for (final v in currentVerses) {
                        _revealedHifzVerses.remove(v.verseKey);
                        _revealedHifzWordKeys.removeWhere(
                          (k) => k.startsWith('${v.verseKey}#'),
                        );
                      }
                    });
                  },
                ),
              ),
              Tooltip(
                message: 'إيقاف اختبار الحفظ',
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints(minWidth: 30, minHeight: 30),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: palette.textSecondary,
                  ),
                  onPressed: () => ref
                      .read(quranReadingSettingsProvider.notifier)
                      .setHifzMode(false),
                ),
              ),
            ],
          ),
          if (!_hifzHintDismissed) ...[
            const SizedBox(height: 4),
            Divider(
              height: 1,
              color: palette.goldBorder.withValues(alpha: 0.28),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 2, left: 2),
              child: Row(
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 13.5,
                    color: palette.deepGold,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.flag_rounded,
                    size: 11.5,
                    color: Colors.redAccent.withValues(alpha: 0.78),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'اضغطي مطوّلاً على أي آية لتعليم موضع الخطأ للمراجعة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBody(
                        fontSize: 10.6,
                        color: palette.textSecondary,
                      ).copyWith(height: 1.25),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _dismissHifzHint,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        size: 13.5,
                        color: palette.textSecondary.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMushafPageCard(
    MushafPageData page, {
    required bool isFirstPageOfSurah,
    required QuranThemePalette palette,
    required QuranReadingSettings settings,
    required QuranAudioPlaybackState? audioState,
    required double maxWidth,
    required double maxHeight,
  }) {
    if (settings.isWarsh) {
      return WarshMushafPageCard(
        pageNumber: page.pageNumber,
        palette: palette,
        settings: settings,
        selectedVerseKey: _selectedVerseKey,
        activeAudioVerseKey:
            settings.highlightPlayingVerse ? audioState?.verseKey : null,
        bookmarkedKeys: _bookmarkedKeys,
        onVerseTap: _openVerseOptionsSheet,
        hifzTestActive: settings.hifzMode,
        hifzWordByWord: _hifzWordByWord,
        revealedVerses: _revealedHifzVerses,
        revealedWordKeys: _revealedHifzWordKeys,
        flaggedVerses: ref.watch(hifzFlaggedVersesProvider),
        onRevealVerse: (verse) {
          setState(() {
            if (!_revealedHifzVerses.add(verse.verseKey)) {
              _revealedHifzVerses.remove(verse.verseKey);
              _revealedHifzWordKeys.removeWhere(
                (k) => k.startsWith('${verse.verseKey}#'),
              );
            }
          });
        },
        onRevealWord: (verse, word) {
          setState(() {
            _revealedHifzWordKeys.add('${verse.verseKey}#${word.position}');
          });
        },
        onToggleFlagVerse: (verse) async {
          final messenger = ScaffoldMessenger.of(context);
          final wasFlagged =
              ref.read(hifzFlaggedVersesProvider).contains(verse.verseKey);
          await ref
              .read(hifzFlaggedVersesProvider.notifier)
              .toggle(verse.verseKey);
          if (mounted) {
            messenger.showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 2),
                content: Text(
                  !wasFlagged
                      ? 'تم تعليم الآية ${verse.verseNumber} للمراجعة.'
                      : 'تمت إزالة علامة المراجعة من الآية ${verse.verseNumber}.',
                ),
              ),
            );
          }
        },
      );
    }

    final showBismillah = isFirstPageOfSurah &&
        widget.chapter.bismillahPre &&
        widget.chapter.id != 1 &&
        widget.chapter.id != 9;

    return MushafPageCard(
      chapter: widget.chapter,
      pageData: page,
      apiClient: ref.read(quranApiClientProvider),
      showHeaderAndBismillah: isFirstPageOfSurah,
      showBismillah: showBismillah,
      palette: palette,
      settings: settings,
      selectedVerseKey: _selectedVerseKey,
      activeAudioVerseKey:
          settings.highlightPlayingVerse ? audioState?.verseKey : null,
      bookmarkedKeys: _bookmarkedKeys,
      onVerseTap: _openVerseOptionsSheet,
      availableWidth: maxWidth,
      availableHeight: maxHeight,
      hifzTestActive: settings.hifzMode,
      hifzWordByWord: _hifzWordByWord,
      revealedVerses: _revealedHifzVerses,
      revealedWordKeys: _revealedHifzWordKeys,
      flaggedVerses: ref.watch(hifzFlaggedVersesProvider),
      onRevealVerse: (verse) {
        setState(() {
          if (!_revealedHifzVerses.add(verse.verseKey)) {
            _revealedHifzVerses.remove(verse.verseKey);
            _revealedHifzWordKeys.removeWhere(
              (k) => k.startsWith('${verse.verseKey}#'),
            );
          }
        });
      },
      onRevealWord: (verse, word) {
        setState(() {
          _revealedHifzWordKeys.add('${verse.verseKey}#${word.position}');
        });
      },
      onToggleFlagVerse: (verse) async {
        final wasFlagged =
            ref.read(hifzFlaggedVersesProvider).contains(verse.verseKey);
        await ref
            .read(hifzFlaggedVersesProvider.notifier)
            .toggle(verse.verseKey);
        if (mounted) {
          final isNowFlagged = !wasFlagged;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 2),
              content: Text(
                isNowFlagged
                    ? 'تم تعليم الآية ${verse.verseNumber} للمراجعة.'
                    : 'تمت إزالة علامة المراجعة من الآية ${verse.verseNumber}.',
              ),
            ),
          );
        }
      },
    );
  }

  Widget _buildVerseListView(
    QuranThemePalette palette,
    QuranReadingSettings settings,
    QuranAudioPlaybackState? audioState,
  ) {
    final showBismillah = widget.chapter.bismillahPre &&
        widget.chapter.id != 1 &&
        widget.chapter.id != 9;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      itemCount:
          _verses.length + (showBismillah ? 1 : 0) + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (showBismillah && index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Center(
              child: Text(
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTypography.scheherazade(
                  fontSize: settings.arabicFontSize + 2,
                  color: palette.deepGold,
                ),
              ),
            ),
          );
        }

        final verseIndex = showBismillah ? index - 1 : index;
        if (verseIndex >= _verses.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: CircularProgressIndicator(
                color: palette.deepGold,
                strokeWidth: 2,
              ),
            ),
          );
        }

        final verse = _verses[verseIndex];
        final isActiveAudio = settings.highlightPlayingVerse &&
            audioState?.verseKey == verse.verseKey;
        final isBookmarked = _bookmarkedKeys.contains(verse.verseKey);

        String? inlineText;
        String? inlineSource;
        bool inlineLoading = false;
        String? inlineError;
        switch (settings.translationLang) {
          case QuranTranslationLang.fr:
            final localFr = verse.translation?.text.trim();
            inlineText = (localFr != null && localFr.isNotEmpty)
                ? localFr
                : _frTranslations[verse.verseKey];
            inlineSource = verse.translation?.resourceName ??
                'Montada Islamic Foundation';
            inlineLoading =
                (inlineText == null || inlineText.isEmpty) && _loadingFrTr;
            inlineError =
                (inlineText == null || inlineText.isEmpty) ? _frTrError : null;
          case QuranTranslationLang.en:
            inlineText = _enTranslations[verse.verseKey];
            inlineSource = 'M.A.S. Abdel Haleem';
            inlineLoading = inlineText == null && _loadingEnTr;
            inlineError = inlineText == null ? _enTrError : null;
          case QuranTranslationLang.ru:
            inlineText = _ruTranslations[verse.verseKey];
            inlineSource = 'Elmir Kuliev';
            inlineLoading = inlineText == null && _loadingRuTr;
            inlineError = inlineText == null ? _ruTrError : null;
        }

        return Padding(
          padding: EdgeInsets.only(bottom: settings.verseSpacing),
          child: QuranVerseCard(
            verse: verse,
            palette: palette,
            settings: settings,
            isBookmarked: isBookmarked,
            isActiveAudio: isActiveAudio,
            inlineTranslationText: inlineText,
            inlineTranslationSource: inlineSource,
            inlineTranslationLoading: inlineLoading,
            inlineTranslationError: inlineError,
            englishWbwWords: settings.wbwLang == QuranWbwLang.en
                ? _enWbw[verse.verseKey]
                : _frWbw[verse.verseKey],
            loadingEnglishWbw: settings.wbwLang == QuranWbwLang.en
                ? (_loadingEnWbw && _enWbw[verse.verseKey] == null)
                : (_loadingFrWbw &&
                    verse.words.isEmpty &&
                    _frWbw[verse.verseKey] == null),
            onBookmark: () => _toggleBookmark(verse),
            onSaveProgress: () => _saveProgress(verse),
            onTafsir: () => _openTafsir(verse),
            onTranslation: _openTranslationLangPicker,
            onShare: () => _shareVerse(verse),
            isHifzHidden: settings.hifzMode &&
                !_revealedHifzVerses.contains(verse.verseKey),
            onToggleHifzReveal: () => setState(() {
              if (!_revealedHifzVerses.add(verse.verseKey)) {
                _revealedHifzVerses.remove(verse.verseKey);
              }
            }),
          ),
        );
      },
    );
  }
}

class _MushafTopHeader extends StatelessWidget {
  final QuranChapter chapter;
  final MushafPageData? pageData;
  final QuranThemePalette palette;
  final bool isBookmarked;
  final bool isWarsh;
  final List<MushafRibbonBookmark> ribbonsOnPage;
  final VoidCallback onBack;
  final VoidCallback? onPageTap;
  final VoidCallback onBookmarkTap;

  const _MushafTopHeader({
    required this.chapter,
    required this.pageData,
    required this.palette,
    required this.isBookmarked,
    this.isWarsh = false,
    this.ribbonsOnPage = const [],
    required this.onBack,
    this.onPageTap,
    required this.onBookmarkTap,
  });

  @override
  Widget build(BuildContext context) {
    final first = pageData?.verses.firstOrNull;
    final pageNum = pageData?.pageNumber;
    int juz = first?.juzNumber ?? 0;
    int hizb = first?.hizbNumber ?? 0;
    int rubGlobal = first?.rubElHizbNumber ?? 0;

    // إن لم تكن آيات الصفحة محمّلة بعد أو كانت قيد المزامنة، نحسب الجزء والحزب والربع
    // والسورة بدقّة من بيانات مصحف المدينة الرسمية حتى لا يظهر اسم سورة خاطئ أبداً.
    if (pageNum != null && pageNum >= 1 && pageNum <= 604 && (juz == 0 || hizb == 0)) {
      if (isWarsh) {
        final wDiv = WarshPageService.divisionsForPage(pageNum);
        if (juz == 0) juz = wDiv.juz;
        if (hizb == 0) hizb = wDiv.hizb;
        if (rubGlobal == 0) rubGlobal = wDiv.rubGlobal;
      } else {
        final startRef = MedinaPages.startOf(pageNum);
        final targetGlobal =
            QuranHafsMetadata.surahById(startRef.chapterId).firstGlobalAyah +
                startRef.verse -
                1;
        int latestIndex(List<AyahRef> starts) {
          var idx = 0;
          for (var i = 0; i < starts.length; i++) {
            final r = starts[i];
            final g =
                QuranHafsMetadata.surahById(r.chapterId).firstGlobalAyah +
                    r.verse -
                    1;
            if (g <= targetGlobal) {
              idx = i;
            } else {
              break;
            }
          }
          return idx;
        }

        if (juz == 0) juz = latestIndex(QuranHafsMetadata.juzStarts) + 1;
        if (hizb == 0) hizb = latestIndex(QuranHafsMetadata.hizbStarts) + 1;
        if (rubGlobal == 0) {
          rubGlobal = latestIndex(QuranHafsMetadata.rubStarts) + 1;
        }
      }
    }
    final rubInHizb = rubGlobal > 0 ? ((rubGlobal - 1) % 4) + 1 : 0;

    // عرض نطاق السور التي تبدأ فعلياً على هذه الصفحة من بيانات المصحف الكاملة،
    // أو السورة الفعلية التي تحتوي على هذه الصفحة (مثلاً ص 7 = سورة البقرة وليس الفاتحة).
    String titleLabel = 'سورة ${chapter.nameArabic}';
    if (pageNum != null && pageNum >= 1 && pageNum <= 604) {
      if (isWarsh && WarshPageService.instance.isInitialized) {
        final startingWarsh =
            WarshPageService.instance.surahsStartingOnPage(pageNum);
        if (startingWarsh.length >= 2) {
          titleLabel =
              'سورة ${QuranHafsMetadata.surahById(startingWarsh.first.surah).nameAr} - ${QuranHafsMetadata.surahById(startingWarsh.last.surah).nameAr}';
        } else if (startingWarsh.length == 1) {
          titleLabel =
              'سورة ${QuranHafsMetadata.surahById(startingWarsh.first.surah).nameAr}';
        } else {
          final wRef = WarshPageService.instance.startOfPage(pageNum);
          titleLabel =
              'سورة ${QuranHafsMetadata.surahById(wRef.chapterId).nameAr}';
        }
      } else {
        final startingSurahs =
            QuranHafsMetadata.surahs.where((s) => s.startPage == pageNum).toList();
        if (startingSurahs.length >= 2) {
          titleLabel =
              'سورة ${startingSurahs.first.nameAr} - ${startingSurahs.last.nameAr}';
        } else if (startingSurahs.length == 1) {
          titleLabel = 'سورة ${startingSurahs.first.nameAr}';
        } else {
          final verses = pageData?.verses;
          if (verses != null && verses.isNotEmpty) {
            titleLabel =
                'سورة ${QuranHafsMetadata.surahById(verses.first.chapterId).nameAr}';
          } else {
            final active = QuranHafsMetadata.surahs
                .where((s) => s.startPage <= pageNum)
                .lastOrNull;
            if (active != null) titleLabel = 'سورة ${active.nameAr}';
          }
        }
      }
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 2, 8, 1),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: palette.barBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.cardBorder),
        boxShadow: palette.softShadow,
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Directionality(
              textDirection: TextDirection.ltr,
              child: Icon(
                Icons.arrow_forward_rounded,
                color: palette.textPrimary,
              ),
            ),
            onPressed: onBack,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  titleLabel,
                  maxLines: 1,
                  style: AppTypography.uiBody(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ).copyWith(height: 1.15),
                  overflow: TextOverflow.ellipsis,
                ),
                if (juz > 0) ...[
                  const SizedBox(height: 1),
                  Text(
                    'جزء $juz${hizb > 0 ? ' • حزب $hizb' : ''}${rubInHizb > 0 ? ' • ربع $rubInHizb' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.uiBody(
                      fontSize: 10,
                      color: palette.textSecondary,
                    ).copyWith(height: 1.05),
                  ),
                ],
              ],
            ),
          ),
          if (pageNum != null)
            Builder(
              builder: (_) {
                final isRightPage = pageNum.isOdd;
                return Material(
                  color: palette.roseWash,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onPageTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: palette.goldBorder.withValues(alpha: 0.85),
                          width: 0.9,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _OpenBookSideIcon(
                            isRightPage: isRightPage,
                            activeColor: palette.deepGold,
                            borderColor:
                                palette.deepGold.withValues(alpha: 0.60),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'ص $pageNum',
                            style: AppTypography.uiBody(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: palette.deepGold,
                            ).copyWith(height: 1.05),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 14,
                            color: palette.deepGold,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'فواصل المصحف الحريرية',
            icon: ribbonsOnPage.isNotEmpty
                ? Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ColoredSilkRibbonBadge(
                        color: ribbonsOnPage.first.color,
                        width: 14,
                        height: 22,
                      ),
                      if (ribbonsOnPage.length > 1)
                        Positioned(
                          top: -4,
                          right: -6,
                          child: Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              color: palette.deepGold,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${ribbonsOnPage.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color:
                        isBookmarked ? palette.deepGold : palette.textSecondary,
                    size: 21,
                  ),
            onPressed: onBookmarkTap,
          ),
        ],
      ),
    );
  }
}

class _OpenBookSideIcon extends StatelessWidget {
  final bool isRightPage;
  final Color activeColor;
  final Color borderColor;

  const _OpenBookSideIcon({
    required this.isRightPage,
    required this.activeColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(16, 12),
      painter: _OpenBookSidePainter(
        isRightPage: isRightPage,
        activeColor: activeColor,
        borderColor: borderColor,
      ),
    );
  }
}

class _OpenBookSidePainter extends CustomPainter {
  final bool isRightPage;
  final Color activeColor;
  final Color borderColor;

  const _OpenBookSidePainter({
    required this.isRightPage,
    required this.activeColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final midX = w / 2;

    // Physical left page (even page numbers in an Arabic Mushaf)
    final leftPath = Path()
      ..moveTo(midX, 2.0)
      ..quadraticBezierTo(w * 0.25, 0.2, 0.8, 1.4)
      ..lineTo(0.8, h - 1.4)
      ..quadraticBezierTo(w * 0.25, h - 2.6, midX, h - 0.8)
      ..close();

    // Physical right page (odd page numbers in an Arabic Mushaf)
    final rightPath = Path()
      ..moveTo(midX, 2.0)
      ..quadraticBezierTo(w * 0.75, 0.2, w - 0.8, 1.4)
      ..lineTo(w - 0.8, h - 1.4)
      ..quadraticBezierTo(w * 0.75, h - 2.6, midX, h - 0.8)
      ..close();

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = activeColor;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeJoin = StrokeJoin.round
      ..color = borderColor;

    if (isRightPage) {
      canvas.drawPath(rightPath, fillPaint);
    } else {
      canvas.drawPath(leftPath, fillPaint);
    }

    canvas.drawPath(leftPath, strokePaint);
    canvas.drawPath(rightPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _OpenBookSidePainter oldDelegate) =>
      oldDelegate.isRightPage != isRightPage ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.borderColor != borderColor;
}

class _HifzModeMiniTab extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _HifzModeMiniTab({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? palette.deepGold : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          child: Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

