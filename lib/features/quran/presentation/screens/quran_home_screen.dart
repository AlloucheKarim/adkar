import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../../../core/theme_service.dart';
import '../../../../core/transitions.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../../ayah_messages/presentation/screens/ayah_messages_screen.dart';
import '../../../hifz/presentation/providers/hifz_providers.dart';
import '../../../hifz/presentation/screens/hifz_home_screen.dart';
import '../../../quran_audio/presentation/downloads_screen.dart';
import '../../../quran_bookmarks/presentation/bookmarks_screen.dart';
import '../../../quran_radio/presentation/quran_radio_screen.dart';
import '../../../quran_search/presentation/quran_search_screen.dart';
import '../../../quran_sync/presentation/sync_status_screen.dart';
import '../../../quran_sync/services/content_sync_service.dart';
import '../../../quran_tafsir/presentation/tafsir_library_screen.dart';
import '../../data/medina_pages.dart';
import '../../data/services/warsh_page_service.dart';
import '../../domain/entities/quran_entities.dart';
import '../providers/quran_providers.dart';
import '../widgets/quran_theme_palette.dart';
import '../widgets/quran_wird_sheet.dart';
import 'quran_index_screen.dart';
import 'quran_reader_screen.dart';

/// الواجهة الرئيسية لقسم القرآن الكريم — هوية ناعمة وأنثوية خاصة بتطبيق أذكار المسلمة.
class QuranHomeScreen extends ConsumerStatefulWidget {
  const QuranHomeScreen({super.key});

  @override
  ConsumerState<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends ConsumerState<QuranHomeScreen> {
  final TextEditingController _filterController = TextEditingController();
  String _filterQuery = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(_triggerBackgroundSyncIfNeeded);
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  Future<void> _triggerBackgroundSyncIfNeeded() async {
    final settings = ref.read(quranReadingSettingsProvider);
    final syncService = ref.read(contentSyncServiceProvider);
    final spec = SyncResourceSpec(
      includeQuranCore: true,
      translationIds: settings.selectedTranslationId != null
          ? [settings.selectedTranslationId!]
          : const [],
      wordByWordTranslationIds: settings.selectedWordByWordId != null
          ? [settings.selectedWordByWordId!]
          : const [806],
      tafsirIds: settings.selectedTafsirId != null
          ? [settings.selectedTafsirId!]
          : const [],
    );

    if (await syncService.shouldSync(spec)) {
      try {
        await syncService.sync(spec);
        if (!mounted) return;
        ref.invalidate(quranChaptersProvider);
        ref.invalidate(quranCachedStatsProvider);
        ref.invalidate(quranSyncStatesProvider);
      } catch (_) {
        // الرسالة تُعرض بهدوء داخل البطاقة العلوية
      }
    }
  }

  void _openChapter(QuranChapter chapter, {String? initialVerseKey}) {
    Navigator.push(
      context,
      BookPageRoute(
        page: QuranReaderScreen(
          chapter: chapter,
          initialVerseKey: initialVerseKey,
        ),
      ),
    ).then((_) {
      if (mounted) {
        ref.invalidate(quranReadingProgressProvider);
        ref.invalidate(quranBookmarksProvider);
        ref.invalidate(quranTodayWirdProvider);
      }
    });
  }

  Future<void> _navigateToTarget(
    ({int chapterId, String? verseKey}) target,
  ) async {
    final isWarsh = ref.read(quranReadingSettingsProvider).isWarsh;
    final chapter =
        await ref.read(quranRepositoryProvider).getChapterById(target.chapterId);
    if (!mounted) return;
    if (chapter != null) {
      _openChapter(chapter, initialVerseKey: target.verseKey);
    } else if (isWarsh) {
      await WarshPageService.instance.ensureInitialized();
      if (!mounted) return;
      _openChapter(
        WarshPageService.instance.chapterEntity(target.chapterId),
        initialVerseKey: target.verseKey,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'هذه السورة غير متوفرة محلياً بعد. يمكنكِ مزامنتها من صفحة المزامنة.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chaptersAsync = ref.watch(quranChaptersProvider);
    final progressAsync = ref.watch(quranReadingProgressProvider);
    final syncEventAsync = ref.watch(syncProgressStreamProvider);
    final wirdAsync = ref.watch(quranTodayWirdProvider);
    final khatmaPlan = ref.watch(
      quranReadingSettingsProvider.select((s) => s.khatmaPlan),
    );
    final hifzState = ref.watch(hifzPlansProvider);
    final isWarsh = ref.watch(
      quranReadingSettingsProvider.select((s) => s.isWarsh),
    );
    final apiConfigured = ref.watch(quranApiClientProvider).isConfigured;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return ScaffoldWithBackground(
          body: SafeArea(
            child: Column(
              children: [
                // شريط علوي لطيف ومتوازن
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  child: Row(
                    children: [
                      _TopIconBubble(
                        palette: palette,
                        icon: Icons.arrow_forward_rounded,
                        forceLtrIcon: true,
                        tooltip: 'رجوع',
                        onTap: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          color: palette.cardBackground.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: palette.goldBorder.withValues(alpha: 0.52),
                            width: 0.9,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _HomeRiwayaChip(
                              label: 'حفص',
                              selected: !isWarsh,
                              palette: palette,
                              onTap: () => ref
                                  .read(quranReadingSettingsProvider.notifier)
                                  .setRiwaya(MushafRiwaya.hafs),
                            ),
                            _HomeRiwayaChip(
                              label: 'ورش',
                              selected: isWarsh,
                              palette: palette,
                              onTap: () async {
                                await ref
                                    .read(quranReadingSettingsProvider.notifier)
                                    .setRiwaya(MushafRiwaya.warsh);
                                await WarshPageService.instance
                                    .ensureInitialized();
                                if (mounted) setState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _TopIconBubble(
                        palette: palette,
                        icon: Icons.manage_search_rounded,
                        tooltip: 'البحث في القرآن',
                        onTap: () => Navigator.push(
                          context,
                          BookPageRoute(page: const QuranSearchScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                // محتوى قابل للتمرير (بطاقة الترحيب + اختصارات متوازنة + متابعة + السور)
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                          child: Column(
                            children: [
                              _FeminineQuranHeroCard(
                                palette: palette,
                                syncEvent: syncEventAsync.value,
                                wird: wirdAsync.value,
                                khatmaPlan:
                                    khatmaPlan.active ? khatmaPlan : null,
                                progress: progressAsync.value,
                                isWarsh: isWarsh,
                                onTapWird: () {
                                  showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => QuranWirdSheet(
                                      onOpenPage: (page) {
                                        final target =
                                            MedinaPages.startOf(page);
                                        _navigateToTarget(
                                          (
                                            chapterId: target.chapterId,
                                            verseKey:
                                                '${target.chapterId}:${target.verse}',
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                                onTapResume: progressAsync.value == null
                                    ? null
                                    : () async {
                                        final p = progressAsync.value!;
                                        await _navigateToTarget(
                                          (
                                            chapterId: p.lastChapterId,
                                            verseKey: p.lastVerseKey,
                                          ),
                                        );
                                      },
                              ),
                              const SizedBox(height: 16),
                              // شريط اختصارات هادئ بأيقونات دائرية بدون صناديق مزدحمة
                              Row(
                                children: [
                                  Expanded(
                                    child: _QuickShortcutTile(
                                      palette: palette,
                                      icon: Icons.auto_stories_rounded,
                                      label: 'الفهرس',
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: QuranIndexScreen(
                                            initialTabIndex: 1,
                                            onSelectTarget: _navigateToTarget,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _QuickShortcutTile(
                                      palette: palette,
                                      icon: Icons.bookmark_rounded,
                                      label: 'العلامات',
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const QuranBookmarksScreen(),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _QuickShortcutTile(
                                      palette: palette,
                                      icon: Icons.library_books_rounded,
                                      label: 'التفاسير',
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const TafsirLibraryScreen(),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _QuickShortcutTile(
                                      palette: palette,
                                      icon: Icons.radio_rounded,
                                      label: 'الإذاعات',
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const QuranRadioScreen(),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _QuickShortcutTile(
                                      palette: palette,
                                      icon: Icons.download_done_rounded,
                                      label: 'التنزيلات',
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const QuranDownloadsScreen(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              // بطاقة موحّدة على هيئة «دفتر مفتوح» تجمع رحلتي مع القرآن وآية ورسالة
                              Builder(
                                builder: (context) {
                                  final activePlan = hifzState.selectedPlan;
                                  final ratio = hifzState
                                      .globalStats.completionRatio
                                      .clamp(0.0, 1.0);

                                  return _OpenBookJourneyCard(
                                    palette: palette,
                                    hifzProgress:
                                        activePlan != null ? ratio : null,
                                    onTapHifz: () => Navigator.push(
                                      context,
                                      BookPageRoute(
                                        page: const HifzHomeScreen(),
                                      ),
                                    ),
                                    onTapMessage: () => Navigator.push(
                                      context,
                                      BookPageRoute(
                                        page: const AyahMessagesScreen(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              // عنوان قسم السور الكريمة + شريط بحث أنيق وخفيف
                              Row(
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: palette.deepGold,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'السور الكريمة',
                                    style: AppTypography.uiBody(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.deepGold,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Container(
                                      height: 0.8,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            palette.goldBorder
                                                .withValues(alpha: 0.6),
                                            palette.goldBorder
                                                .withValues(alpha: 0.0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (chaptersAsync.value != null &&
                                      chaptersAsync.value!.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Text(
                                        '${chaptersAsync.value!.length} / 114',
                                        textDirection: TextDirection.ltr,
                                        style: AppTypography.phonetic(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 10),
                              // اختصارات السور المأثورة هادئة ومنسّقة
                              Row(
                                children: [
                                  for (final item in const [
                                    (id: 18, label: 'الْكَهْف'),
                                    (id: 67, label: 'الْمُلْك'),
                                    (id: 56, label: 'الْوَاقِعَة'),
                                    (id: 36, label: 'يٰس'),
                                  ])
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 3,
                                        ),
                                        child: Material(
                                          color: palette.softSurface,
                                          shape: StadiumBorder(
                                            side: BorderSide(
                                              color: palette.goldBorder
                                                  .withValues(alpha: 0.35),
                                            ),
                                          ),
                                          child: InkWell(
                                            customBorder: const StadiumBorder(),
                                            onTap: () => _navigateToTarget(
                                              (
                                                chapterId: item.id,
                                                verseKey: '${item.id}:1',
                                              ),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 6,
                                                horizontal: 4,
                                              ),
                                              child: Text(
                                                item.label,
                                                textAlign: TextAlign.center,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    AppTypography.scheherazade(
                                                  fontSize: 15,
                                                  color: palette.textPrimary,
                                                ).copyWith(height: 1.2),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              // شريط تصفية نحيف وأنيق
                              TextField(
                                controller: _filterController,
                                onChanged: (v) =>
                                    setState(() => _filterQuery = v.trim()),
                                style: AppTypography.uiBody(
                                  fontSize: 13.5,
                                  color: palette.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: 'ابحثي عن سورة أو رقمها…',
                                  hintStyle: AppTypography.uiBody(
                                    fontSize: 13,
                                    color: palette.textSecondary,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    color: palette.deepGold,
                                    size: 19,
                                  ),
                                  suffixIcon: _filterQuery.isNotEmpty
                                      ? IconButton(
                                          icon: Icon(
                                            Icons.close_rounded,
                                            color: palette.textSecondary,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            _filterController.clear();
                                            setState(() => _filterQuery = '');
                                          },
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: palette.cardBackground
                                      .withValues(alpha: 0.72),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    borderSide: BorderSide(
                                      color: palette.goldBorder
                                          .withValues(alpha: 0.42),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    borderSide: BorderSide(
                                      color: palette.goldBorder
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    borderSide: BorderSide(
                                      color: palette.deepGold,
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      chaptersAsync.when(
                        loading: () => SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: palette.deepGold,
                            ),
                          ),
                        ),
                        error: (err, _) => SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyStateCard(
                            palette: palette,
                            icon: Icons.error_outline_rounded,
                            title: 'تعذّر تحميل السور',
                            subtitle:
                                'تعذّر جلب السور حالياً. أعيدي المحاولة أو افتحي شاشة المزامنة.',
                            actionLabel: 'المزامنة',
                            onAction: () => Navigator.push(
                              context,
                              BookPageRoute(
                                page: const QuranSyncStatusScreen(),
                              ),
                            ),
                          ),
                        ),
                        data: (chapters) {
                          if (chapters.isEmpty) {
                            return SliverFillRemaining(
                              hasScrollBody: false,
                              child: _EmptyStateCard(
                                palette: palette,
                                icon: apiConfigured
                                    ? Icons.cloud_download_outlined
                                    : Icons.settings_outlined,
                                title: apiConfigured
                                    ? 'لا توجد سور محفوظة بعد'
                                    : 'إعداد خادم القرآن مطلوب',
                                subtitle: apiConfigured
                                    ? 'شغّلي المزامنة الأولية لتحميل السور والموارد الرسمية من Quran Foundation.'
                                    : 'لم يتم إعداد رابط خادم القرآن (QURAN_PROXY_BASE_URL) بعد.',
                                actionLabel: 'حالة المزامنة',
                                onAction: () => Navigator.push(
                                  context,
                                  BookPageRoute(
                                    page: const QuranSyncStatusScreen(),
                                  ),
                                ),
                              ),
                            );
                          }

                          final q = _filterQuery.toLowerCase();
                          final filtered = q.isEmpty
                              ? chapters
                              : chapters.where((c) {
                                  final vocalized =
                                      WarshPageService.surahNameWithTashkil(
                                    c.id,
                                  );
                                  return c.nameArabic.contains(_filterQuery) ||
                                      vocalized.contains(_filterQuery) ||
                                      c.nameSimple.toLowerCase().contains(q) ||
                                      (c.nameFrench?.toLowerCase().contains(q) ??
                                          false) ||
                                      '${c.id}' == q;
                                }).toList(growable: false);

                          return SliverMainAxisGroup(
                            slivers: [
                              SliverPadding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                sliver: SliverList.separated(
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    final chapter = filtered[index];
                                    return _ChapterBoutiqueTile(
                                      chapter: chapter,
                                      isWarsh: isWarsh,
                                      palette: palette,
                                      onTap: () => _openChapter(chapter),
                                    );
                                  },
                                ),
                              ),
                              if (q.isEmpty && chapters.length < 114)
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      28,
                                    ),
                                    child: _PartialCatalogHintCard(
                                      palette: palette,
                                      loadedCount: chapters.length,
                                      onSync: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const QuranSyncStatusScreen(),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 24),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HomeRiwayaChip extends StatelessWidget {
  final String label;
  final bool selected;
  final QuranThemePalette palette;
  final VoidCallback onTap;

  const _HomeRiwayaChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isNight = palette.isNightMode;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4.5),
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    colors: isNight
                        ? const [Color(0xFFC2955B), Color(0xFF9A6E3C)]
                        : const [Color(0xFFC99C62), Color(0xFFAE804A)],
                  )
                : null,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected
                  ? const Color(0xFFFFFAF3)
                  : palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TopIconBubble extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool forceLtrIcon;

  const _TopIconBubble({
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.forceLtrIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 19, color: palette.deepGold);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.cardBackground.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: palette.goldBorder.withValues(alpha: 0.58),
              ),
              boxShadow: palette.softShadow,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                forceLtrIcon
                    ? Directionality(
                        textDirection: TextDirection.ltr,
                        child: iconWidget,
                      )
                    : iconWidget,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// بطاقة ترحيبية أنثوية فاخرة بهيئة «مذكّرة الحرير» مع خط الثلث للفظ القرآن الكريم.
class _FeminineQuranHeroCard extends StatelessWidget {
  final QuranThemePalette palette;
  final SyncProgressEvent? syncEvent;
  final QuranWirdSummary? wird;
  final QuranKhatmaPlan? khatmaPlan;
  final QuranReadingProgress? progress;
  final bool isWarsh;
  final VoidCallback? onTapWird;
  final VoidCallback? onTapResume;

  const _FeminineQuranHeroCard({
    required this.palette,
    required this.syncEvent,
    required this.wird,
    this.khatmaPlan,
    this.progress,
    this.isWarsh = false,
    this.onTapWird,
    this.onTapResume,
  });

  int _resolvePageNumber(QuranReadingProgress p) {
    if (isWarsh && WarshPageService.instance.isInitialized) {
      final wp = WarshPageService.instance.pageForVerse(p.lastVerseKey);
      if (wp != null) return wp;
    }
    final parts = p.lastVerseKey.split(':');
    final chId = int.tryParse(parts.first) ?? p.lastChapterId;
    final verse = parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) : 1;
    int resolved = 1;
    for (int i = 0; i < MedinaPages.starts.length; i++) {
      final s = MedinaPages.starts[i];
      if (s.chapterId < chId || (s.chapterId == chId && s.verse <= verse)) {
        resolved = i + 1;
      } else {
        break;
      }
    }
    return resolved;
  }

  String _cleanSurahName(QuranReadingProgress p) {
    final raw = (p.chapterNameAr ?? 'سورة ${p.lastChapterId}').trim();
    if (raw.startsWith('سورة ')) return raw.substring(5).trim();
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final isSyncing = syncEvent?.isRunning ?? false;
    final isNight = palette.isNightMode;
    final read = wird?.pagesRead ?? 0;
    final goal = wird?.goalPages ?? 2;
    final done = read >= goal && goal > 0;
    final goldInk =
        isNight ? const Color(0xFFDAB47B) : const Color(0xFFB98B52);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: palette.goldBorder.withValues(alpha: isNight ? 0.55 : 0.85),
          width: 1.15,
        ),
        boxShadow: palette.softShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          children: [
            // إطار داخلي ذهبي مزدوج رقيق
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(3.5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(21.5),
                    border: Border.all(
                      color: palette.goldBorder
                          .withValues(alpha: isNight ? 0.28 : 0.48),
                      width: 0.9,
                    ),
                  ),
                ),
              ),
            ),
            // شريط حريري وردي صغير يتدلّى من أعلى اليسار
            Positioned(
              top: 0,
              left: 20,
              child: IgnorePointer(
                child: CustomPaint(
                  size: const Size(17, 30),
                  painter: _SilkRibbonPainter(isNight: isNight),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 13, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // زخرفة علوية ناعمة
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomPaint(
                        size: const Size(12, 12),
                        painter: _GoldRosettePainter(color: goldInk),
                      ),
                      const SizedBox(width: 7),
                      Container(
                        width: 18,
                        height: 0.9,
                        color: goldInk.withValues(alpha: 0.62),
                      ),
                      const SizedBox(width: 6),
                      Transform.rotate(
                        angle: math.pi / 4,
                        child: Container(
                          width: 5.5,
                          height: 5.5,
                          color: goldInk,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 18,
                        height: 0.9,
                        color: goldInk.withValues(alpha: 0.62),
                      ),
                      const SizedBox(width: 7),
                      CustomPaint(
                        size: const Size(12, 12),
                        painter: _GoldRosettePainter(color: goldInk),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // عنوان القرآن الكريم بنفس خط الثلث من البطاقة السابقة
                  Text(
                    'الْقُرْآنُ الْكَرِيمُ',
                    textAlign: TextAlign.center,
                    style: AppTypography.thuluth(
                      fontSize: 34,
                      color: palette.textPrimary,
                    ).copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isSyncing
                        ? 'جارٍ مزامنة المصحف…'
                        : 'نُورٌ لِقَلْبِكِ وَطُمَأْنِينَةٌ لِيَوْمِكِ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTypography.uiBody(
                      fontSize: 11.8,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // خط فاصل ذهبي رقيق يتوسطه معين صغير
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 0.85,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                goldInk.withValues(alpha: 0.0),
                                goldInk.withValues(alpha: 0.62),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Transform.rotate(
                          angle: math.pi / 4,
                          child: Container(
                            width: 5.5,
                            height: 5.5,
                            color: goldInk,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 0.85,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                goldInk.withValues(alpha: 0.62),
                                goldInk.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // زرا متابعة القراءة وحالة الورد اليومي
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (progress != null && onTapResume != null)
                        Material(
                          color: Colors.transparent,
                          shape: const StadiumBorder(),
                          child: Ink(
                            decoration: ShapeDecoration(
                              shape: const StadiumBorder(),
                              gradient: LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: isNight
                                    ? const [
                                        Color(0xFFC2955B),
                                        Color(0xFF9A6E3C),
                                      ]
                                    : const [
                                        Color(0xFFC99C62),
                                        Color(0xFFAE804A),
                                      ],
                              ),
                            ),
                            child: InkWell(
                              customBorder: const StadiumBorder(),
                              onTap: onTapResume,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 7,
                                ),
                                child: Text(
                                  'متابعة ${_cleanSurahName(progress!)} • ص ${_resolvePageNumber(progress!)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBody(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFFFAF3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      Material(
                        color: done ? palette.sagePastel : palette.roseWash,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: done
                                ? palette.sageText.withValues(alpha: 0.18)
                                : palette.goldBorder.withValues(alpha: 0.42),
                            width: 0.85,
                          ),
                        ),
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: onTapWird,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            child: done
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'وِردكِ مكتمل',
                                        style: AppTypography.uiBody(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: palette.sageText,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Icon(
                                        Icons.check_rounded,
                                        size: 14.5,
                                        color: palette.sageText,
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'الوِرْدُ',
                                        style: AppTypography.uiBody(
                                          fontSize: 11.8,
                                          fontWeight: FontWeight.w700,
                                          color: palette.deepGold,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          '$read/$goal',
                                          style: AppTypography.phonetic(
                                            fontSize: 11.8,
                                            fontWeight: FontWeight.w700,
                                            color: palette.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SilkRibbonPainter extends CustomPainter {
  final bool isNight;

  const _SilkRibbonPainter({required this.isNight});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height * 0.78)
      ..lineTo(0, size.height)
      ..close();

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: isNight ? 0.30 : 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawPath(path.shift(const Offset(0, 1.5)), shadowPaint);

    final rect = Offset.zero & size;
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isNight
            ? const [Color(0xFFC28296), Color(0xFF915468)]
            : const [Color(0xFFD99BAE), Color(0xFFB57288)],
      ).createShader(rect);
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _SilkRibbonPainter oldDelegate) =>
      oldDelegate.isNight != isNight;
}

class _GoldRosettePainter extends CustomPainter {
  final Color color;

  const _GoldRosettePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final petalR = size.width * 0.19;
    final orbit = size.width * 0.25;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (int i = 0; i < 6; i++) {
      final angle = (i * math.pi) / 3;
      final p = Offset(
        center.dx + orbit * math.cos(angle),
        center.dy + orbit * math.sin(angle),
      );
      canvas.drawCircle(p, petalR, stroke);
    }
    canvas.drawCircle(
      center,
      size.width * 0.11,
      Paint()..color = color.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _GoldRosettePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _QuickShortcutTile extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickShortcutTile({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.cardBackground.withValues(alpha: 0.88),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: palette.goldBorder.withValues(alpha: 0.45),
                    width: 0.9,
                  ),
                ),
                child: Icon(icon, size: 19, color: palette.deepGold),
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTypography.uiBody(
                    fontSize: 11.2,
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

/// بطاقة سورة نظيفة بإطار واحد ناعم وميدالية دائرية.
class _ChapterBoutiqueTile extends StatelessWidget {
  final QuranChapter chapter;
  final bool isWarsh;
  final QuranThemePalette palette;
  final VoidCallback onTap;

  const _ChapterBoutiqueTile({
    required this.chapter,
    this.isWarsh = false,
    required this.palette,
    required this.onTap,
  });

  String _versesCountLabel(int count) {
    if (count >= 3 && count <= 10) return '$count آيات';
    return '$count آية';
  }

  @override
  Widget build(BuildContext context) {
    final isMeccan = chapter.revelationPlace.toLowerCase().contains('makk');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: palette.cardBackground.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: palette.goldBorder.withValues(alpha: 0.42),
              width: 0.9,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.roseWash,
                  border: Border.all(
                    color: palette.goldBorder.withValues(alpha: 0.55),
                    width: 0.9,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${chapter.id}',
                    style: AppTypography.phonetic(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: palette.deepGold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      WarshPageService.surahNameWithTashkil(chapter.id),
                      style: AppTypography.arabic(
                        fontSize: 20,
                        color: palette.textPrimary,
                      ).copyWith(height: 1.45),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: isMeccan
                                ? palette.roseWash
                                : palette.sagePastel,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            chapter.revelationLabelAr,
                            style: AppTypography.uiBody(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isMeccan
                                  ? palette.deepGold
                                  : palette.sageText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _versesCountLabel(
                            isWarsh && WarshPageService.instance.isInitialized
                                ? WarshPageService.instance
                                    .ayahCountForSurah(chapter.id)
                                : chapter.versesCount,
                          ),
                          style: AppTypography.uiBody(
                            fontSize: 11.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: palette.deepGold.withValues(alpha: 0.8),
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _PartialCatalogHintCard extends StatelessWidget {
  final QuranThemePalette palette;
  final int loadedCount;
  final VoidCallback onSync;

  const _PartialCatalogHintCard({
    required this.palette,
    required this.loadedCount,
    required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onSync,
        icon: Icon(
          Icons.cloud_sync_outlined,
          size: 16,
          color: palette.deepGold,
        ),
        label: Text(
          'عرض $loadedCount من 114 سورة • تحديث المزامنة',
          style: AppTypography.uiBody(
            fontSize: 11.5,
            color: palette.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  const _EmptyStateCard({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: palette.cardBackground,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: palette.cardBorder),
            boxShadow: palette.softShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: palette.roseWash,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: palette.deepGold),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.header(
                  fontSize: 20,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTypography.uiBody(
                  fontSize: 13,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: Icon(Icons.sync_rounded, color: palette.deepGold),
                label: Text(
                  actionLabel,
                  style: AppTypography.uiBody(
                    fontSize: 15,
                    color: palette.deepGold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: palette.accentGold),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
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
  }
}

/// بطاقة أنيقة موحّدة على هيئة «دفتر مفتوح» (خيار 4) متناغمة مع ألوان الصفحة.
class _OpenBookJourneyCard extends StatelessWidget {
  final QuranThemePalette palette;
  final double? hifzProgress;
  final VoidCallback onTapHifz;
  final VoidCallback onTapMessage;

  const _OpenBookJourneyCard({
    required this.palette,
    required this.hifzProgress,
    required this.onTapHifz,
    required this.onTapMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isNight = palette.isNightMode;
    final roseIconColor =
        isNight ? const Color(0xFFE7B6C6) : const Color(0xFFB46B80);
    final roseWashColor = isNight
        ? const Color(0xFF7B4454).withValues(alpha: 0.24)
        : const Color(0xFFF3D2DC).withValues(alpha: 0.50);
    final sageWashColor = isNight
        ? palette.sageText.withValues(alpha: 0.18)
        : palette.sagePastel.withValues(alpha: 0.62);
    final centerFoldColor = isNight
        ? Colors.black.withValues(alpha: 0.22)
        : const Color(0xFFC9A66B).withValues(alpha: 0.11);

    return Container(
      decoration: BoxDecoration(
        color: palette.cardBackground.withValues(alpha: isNight ? 0.88 : 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: palette.goldBorder.withValues(alpha: isNight ? 0.62 : 0.78),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: (isNight ? Colors.black : const Color(0xFFC49E66))
                .withValues(alpha: isNight ? 0.24 : 0.14),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            // إطار داخلي ذهبي رفيع يبرز هوية الدفتر الفاخر
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: palette.goldBorder.withValues(alpha: 0.30),
                      width: 0.7,
                    ),
                  ),
                ),
              ),
            ),
            // ظِلّ طيّة المنتصف الرقيقة (دون دوائر داكنة)
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 24,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          centerFoldColor.withValues(alpha: 0.0),
                          centerFoldColor,
                          centerFoldColor.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // الصفحتان: يمينًا «رحلتي مع القرآن» ويسارًا «آية ورسالة»
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTapHifz,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(19),
                          bottomRight: Radius.circular(19),
                        ),
                        splashColor: palette.sageText.withValues(alpha: 0.14),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(11, 14, 14, 14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: sageWashColor,
                                  border: Border.all(
                                    color: palette.sageText
                                        .withValues(alpha: 0.42),
                                    width: 0.9,
                                  ),
                                ),
                                child: Center(
                                  child: CustomPaint(
                                    size: const Size(32, 32),
                                    painter: _CrescentBookIconPainter(
                                      inkColor: palette.sageText,
                                      goldColor: palette.deepGold,
                                      fillColor: isNight
                                          ? const Color(0xFF332124)
                                          : const Color(0xFFFFFAF5),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'رِحْلَتِي مَعَ الْقُرْآنِ',
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.thuluth(
                                    fontSize: 21,
                                    color: palette.textPrimary,
                                  ).copyWith(height: 1.5),
                                ),
                              ),
                              if (hifzProgress != null) ...[
                                const SizedBox(height: 8),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: LinearProgressIndicator(
                                      value: hifzProgress!.clamp(0.0, 1.0),
                                      minHeight: 5,
                                      backgroundColor: palette.cardBorder
                                          .withValues(alpha: 0.85),
                                      valueColor: AlwaysStoppedAnimation(
                                        palette.sageText,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // الفاصل العمودي المزخرف بالمعين الذهبي الصغير
                  SizedBox(
                    width: 14,
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Expanded(
                          child: Container(
                            width: 0.9,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  palette.goldBorder.withValues(alpha: 0.0),
                                  palette.goldBorder.withValues(alpha: 0.72),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Transform.rotate(
                          angle: 0.785398,
                          child: Container(
                            width: 6.5,
                            height: 6.5,
                            decoration: BoxDecoration(
                              color: palette.cardBackground,
                              border: Border.all(
                                color: palette.deepGold.withValues(alpha: 0.82),
                                width: 0.9,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: 0.9,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  palette.goldBorder.withValues(alpha: 0.72),
                                  palette.goldBorder.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTapMessage,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(19),
                          bottomLeft: Radius.circular(19),
                        ),
                        splashColor: roseIconColor.withValues(alpha: 0.14),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 11, 14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: roseWashColor,
                                  border: Border.all(
                                    color:
                                        roseIconColor.withValues(alpha: 0.48),
                                    width: 0.9,
                                  ),
                                ),
                                child: Center(
                                  child: CustomPaint(
                                    size: const Size(32, 32),
                                    painter: _WaxEnvelopeIconPainter(
                                      inkColor: isNight
                                          ? const Color(0xFFF2C2D2)
                                          : const Color(0xFF9C5A70),
                                      roseColor: isNight
                                          ? const Color(0xFFC98096)
                                          : const Color(0xFFCF879D),
                                      goldColor: palette.deepGold,
                                      fillColor: isNight
                                          ? const Color(0xFF332124)
                                          : const Color(0xFFFFFAF5),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'آيَةٌ وَرِسَالَةٌ',
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.thuluth(
                                    fontSize: 21,
                                    color: palette.textPrimary,
                                  ).copyWith(height: 1.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// أيقونة مصحف مفتوح مع هلال ذهبي ونجمة مريمية رقيقة (رِحْلَتِي مَعَ الْقُرْآنِ).
class _CrescentBookIconPainter extends CustomPainter {
  final Color inkColor;
  final Color goldColor;
  final Color fillColor;

  const _CrescentBookIconPainter({
    required this.inkColor,
    required this.goldColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 40.0;
    canvas.save();
    canvas.scale(s, s);

    final bookPath = Path()
      ..moveTo(6, 29)
      ..quadraticBezierTo(13, 25, 20, 29)
      ..quadraticBezierTo(27, 25, 34, 29)
      ..lineTo(34, 18)
      ..quadraticBezierTo(27, 14, 20, 18)
      ..quadraticBezierTo(13, 14, 6, 18)
      ..close();

    canvas.drawPath(bookPath, Paint()..color = fillColor);
    final stroke = Paint()
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(bookPath, stroke);
    canvas.drawLine(const Offset(20, 18), const Offset(20, 29), stroke);

    // هلال ذهبي ناعم فوق المصحف (باستخدام difference بين دائرتين)
    final outerCircle = Path()
      ..addOval(Rect.fromCircle(center: const Offset(20, 9.5), radius: 5.4));
    final innerCut = Path()
      ..addOval(Rect.fromCircle(center: const Offset(22.2, 7.9), radius: 4.5));
    final crescent = Path.combine(
      PathOperation.difference,
      outerCircle,
      innerCut,
    );
    canvas.drawPath(
      crescent,
      Paint()..color = goldColor.withValues(alpha: 0.94),
    );

    // نجمة مريمية صغيرة
    canvas.drawCircle(
      const Offset(26.8, 7.5),
      1.45,
      Paint()..color = inkColor.withValues(alpha: 0.90),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CrescentBookIconPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.fillColor != fillColor;
}

/// أيقونة ظرف مختوم بالشمع الوردي وقلب أبيض وشرارات ذهبية (آيَةٌ وَرِسَالَةٌ).
class _WaxEnvelopeIconPainter extends CustomPainter {
  final Color inkColor;
  final Color roseColor;
  final Color goldColor;
  final Color fillColor;

  const _WaxEnvelopeIconPainter({
    required this.inkColor,
    required this.roseColor,
    required this.goldColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 40.0;
    canvas.save();
    canvas.scale(s, s);

    // شرارتان ذهبيتان فوق الظرف
    final sparkPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(14.5, 9.2)
        ..lineTo(15.6, 6.8)
        ..lineTo(16.7, 9.2),
      sparkPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(24.8, 8.6)
        ..lineTo(25.9, 6.2)
        ..lineTo(27.0, 8.6),
      sparkPaint,
    );

    // جسم الظرف
    final envRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5.5, 12.5, 29, 19.5),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(envRect, Paint()..color = fillColor);
    final stroke = Paint()
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.55
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(envRect, stroke);

    // غطاء الظرف
    canvas.drawPath(
      Path()
        ..moveTo(6.2, 14.5)
        ..lineTo(20, 23.2)
        ..lineTo(33.8, 14.5),
      stroke..strokeWidth = 1.4,
    );

    // ختم الشمع الوردي
    const sealCenter = Offset(20, 22.8);
    canvas.drawCircle(sealCenter, 5.2, Paint()..color = roseColor);
    canvas.drawCircle(
      sealCenter,
      5.2,
      Paint()
        ..color = inkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // قلب أبيض صغير في وسط الختم
    final heart = Path()
      ..moveTo(20, 25.0)
      ..cubicTo(17.2, 23.3, 17.2, 20.6, 18.8, 20.6)
      ..cubicTo(19.5, 20.6, 20, 21.3, 20, 21.3)
      ..cubicTo(20, 21.3, 20.5, 20.6, 21.2, 20.6)
      ..cubicTo(22.8, 20.6, 22.8, 23.3, 20, 25.0)
      ..close();
    canvas.drawPath(heart, Paint()..color = const Color(0xFFFFFAF5));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WaxEnvelopeIconPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor ||
      oldDelegate.roseColor != roseColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.fillColor != fillColor;
}
