import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../../quran/presentation/providers/quran_providers.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../../../quran_search/domain/arabic_search_normalizer.dart';
import '../../domain/models/ayah_message.dart';
import '../providers/ayah_messages_providers.dart';
import '../widgets/ayah_message_card.dart';
import '../widgets/ayah_reflection_sheet.dart';

/// شاشة «آية ورسالة» الكاملة ذات 4 تبويبات متناسقة مع هوية أذكار المسلمة:
/// 1. رسالة اليوم
/// 2. المواضيع (73 موضوعًا + بحث وفلاتر)
/// 3. المفضلة
/// 4. تدبّراتي (دفتر شخصي محلي وخاص)
class AyahMessagesScreen extends ConsumerStatefulWidget {
  const AyahMessagesScreen({super.key});

  @override
  ConsumerState<AyahMessagesScreen> createState() => _AyahMessagesScreenState();
}

class _AyahMessagesScreenState extends ConsumerState<AyahMessagesScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final TabController _tabController;
  final ScrollController _dailyScrollController = ScrollController();

  /// عند تصفّح رسالة سابقة أو عشوائية من تبويب «رسالة اليوم»،
  /// لا يتغيّر تاريخ البداية أو رسالة اليوم المحفوظة أبدًا.
  String? _previewMessageId;
  bool _recordedTodayView = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    _dailyScrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(ayahTodayDateKeyProvider.notifier).refreshForDateChange();
    }
  }

  void _recordView(AyahMessage message, String source) {
    ref.read(ayahMessagesDriftDataSourceProvider).recordView(
          messageId: message.id,
          surahNumber: message.surahNumber,
          ayahNumber: message.ayahNumber,
          source: source,
        );
    ref.read(ayahMessagesPrefsProvider.notifier).setLastViewed(message.id);
    ref.invalidate(readAyahMessageIdsProvider);
    ref.invalidate(ayahViewHistoryProvider);
  }

  void _openMessageInReaderSheet(
    BuildContext context,
    AyahMessage message,
    QuranThemePalette palette,
    String source,
  ) {
    _recordView(message, source);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MessageReaderSheet(
        message: message,
        palette: palette,
      ),
    );
  }

  void _openSettingsSheet(
    BuildContext context,
    QuranThemePalette palette,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AyahMessagesSettingsSheet(
        palette: palette,
        onSelectHistoryMessage: (msg) {
          Navigator.pop(context);
          _openMessageInReaderSheet(context, msg, palette, 'history');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    title: 'آيَةٌ وَرِسَالَةٌ',
                    fontSize: 28,
                    dividerBottomPadding: 6,
                    trailing: QuranCircleIconButton(
                      palette: palette,
                      icon: Icons.tune_rounded,
                      tooltip: 'الإعدادات والسجل',
                      onTap: () => _openSettingsSheet(context, palette),
                    ),
                  ),

                  // شريط التبويبات الأربعة المسطّرة بخط ذهبي رقيق (بدون صناديق ثقيلة)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: palette.goldBorder.withValues(alpha: 0.22),
                            width: 0.8,
                          ),
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.label,
                        labelPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(
                            color: palette.deepGold,
                            width: 1.8,
                          ),
                          borderRadius: BorderRadius.circular(2),
                          insets: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        labelColor: palette.deepGold,
                        unselectedLabelColor:
                            palette.textSecondary.withValues(alpha: 0.82),
                        labelStyle: AppTypography.uiBody(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                        unselectedLabelStyle: AppTypography.uiBody(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        tabs: const [
                          Tab(text: 'رسالة اليوم'),
                          Tab(text: 'المواضيع'),
                          Tab(text: 'المفضلة'),
                          Tab(text: 'تدبّراتي'),
                        ],
                      ),
                    ),
                  ),

                  // محتوى التبويبات
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _DailyTab(
                          palette: palette,
                          scrollController: _dailyScrollController,
                          previewMessageId: _previewMessageId,
                          onSelectMessage: (msg, source) {
                            setState(() => _previewMessageId = msg.id);
                            _recordView(msg, source);
                            if (_dailyScrollController.hasClients) {
                              _dailyScrollController.animateTo(
                                0,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                              );
                            }
                          },
                          onReturnToToday: () {
                            setState(() => _previewMessageId = null);
                            if (_dailyScrollController.hasClients) {
                              _dailyScrollController.animateTo(
                                0,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                              );
                            }
                          },
                          onFirstDailyLoad: (msg) {
                            if (!_recordedTodayView) {
                              _recordedTodayView = true;
                              Future.microtask(() => _recordView(msg, 'daily'));
                            }
                          },
                        ),
                        _ThemesTab(
                          palette: palette,
                          onOpenMessage: (msg) => _openMessageInReaderSheet(
                            context,
                            msg,
                            palette,
                            'theme',
                          ),
                        ),
                        _FavoritesTab(
                          palette: palette,
                          onOpenMessage: (msg) => _openMessageInReaderSheet(
                            context,
                            msg,
                            palette,
                            'favorite',
                          ),
                        ),
                        _ReflectionsTab(
                          palette: palette,
                          onOpenMessage: (msg) => _openMessageInReaderSheet(
                            context,
                            msg,
                            palette,
                            'history',
                          ),
                        ),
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
}

// ===========================================================================
// التبويب 1 : رسالة اليوم
// ===========================================================================
class _DailyTab extends ConsumerWidget {
  final QuranThemePalette palette;
  final ScrollController scrollController;
  final String? previewMessageId;
  final void Function(AyahMessage message, String source) onSelectMessage;
  final VoidCallback onReturnToToday;
  final void Function(AyahMessage message) onFirstDailyLoad;

  const _DailyTab({
    required this.palette,
    required this.scrollController,
    required this.previewMessageId,
    required this.onSelectMessage,
    required this.onReturnToToday,
    required this.onFirstDailyLoad,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyAsync = ref.watch(todayAyahMessageProvider);
    final listAsync = ref.watch(ayahMessagesListProvider);
    final prefs = ref.watch(ayahMessagesPrefsProvider).value;

    return dailyAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator(color: palette.deepGold),
      ),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: QuranEmptyStateCard(
            palette: palette,
            icon: Icons.error_outline_rounded,
            title: 'تعذّر تحميل الرسائل الآن',
            subtitle: 'حاولي إعادة فتح الصفحة لاحقًا.',
          ),
        ),
      ),
      data: (cycle) {
        final all = listAsync.value ?? const <AyahMessage>[];
        if (cycle == null || all.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: QuranEmptyStateCard(
                palette: palette,
                icon: Icons.local_florist_outlined,
                title: 'لا توجد رسائل معتمدة بعد',
                subtitle: 'تظهر رسائل «آية ورسالة» هنا فور اعتمادها للمراجعة.',
              ),
            ),
          );
        }

        onFirstDailyLoad(cycle.message);

        AyahMessage shown = cycle.message;
        final isPreview =
            previewMessageId != null && previewMessageId != cycle.message.id;
        if (isPreview) {
          for (final m in all) {
            if (m.id == previewMessageId) {
              shown = m;
              break;
            }
          }
        }

        final repo = ref.read(ayahMessagesRepositoryProvider);
        final prev = repo.getPreviousMessage(scope: all, currentId: shown.id);
        final next = repo.getNextMessage(scope: all, currentId: shown.id);
        final idx = all.indexWhere((m) => m.id == shown.id);

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: EdgeInsets.zero,
                child: AyahMessageDetailBody(
                  message: shown,
                  palette: palette,
                  cycleDayNumber: isPreview ? (idx + 1) : cycle.cycleDayNumber,
                  totalCycleMessages: all.length,
                  showSimpleMeaning: prefs?.showSimpleMeaning ?? true,
                  showReflectionQuestion: prefs?.showReflectionQuestion ?? true,
                  onReturnToToday: isPreview ? onReturnToToday : null,
                  onRandom: () {
                    final rnd = repo.getRandomMessage(
                      scope: all,
                      excludeId: shown.id,
                    );
                    if (rnd != null) onSelectMessage(rnd, 'random');
                  },
                ),
              ),
            ),
            // شريط تصفّح هادئ متناغم مع الورق السفلي الدافئ
            Container(
              padding: const EdgeInsets.fromLTRB(18, 9, 18, 11),
              decoration: BoxDecoration(
                color: palette.isNightMode
                    ? const Color(0xFF3A242D).withValues(alpha: 0.92)
                    : const Color(0xFFF2E0E5).withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(
                    color: palette.goldBorder.withValues(alpha: 0.24),
                    width: 0.7,
                  ),
                ),
              ),
              child: Row(
                children: [
                  _NavChip(
                    label: 'السابقة',
                    icon: Icons.chevron_right_rounded,
                    iconFirst: true,
                    enabled: prev != null,
                    palette: palette,
                    onTap: prev == null
                        ? null
                        : () => onSelectMessage(prev, 'history'),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        isPreview
                            ? 'تصفّح حرّ'
                            : 'اليوم ${cycle.cycleDayNumber} من ${cycle.totalMessages}',
                        style: AppTypography.uiBody(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.textSecondary.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                  ),
                  _NavChip(
                    label: 'التالية',
                    icon: Icons.chevron_left_rounded,
                    iconFirst: false,
                    enabled: next != null,
                    palette: palette,
                    onTap: next == null
                        ? null
                        : () => onSelectMessage(next, 'history'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NavChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool iconFirst;
  final bool enabled;
  final QuranThemePalette palette;
  final VoidCallback? onTap;

  const _NavChip({
    required this.label,
    required this.icon,
    required this.iconFirst,
    required this.enabled,
    required this.palette,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = enabled
        ? palette.deepGold
        : palette.textSecondary.withValues(alpha: 0.4);
    final iconWidget = Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(icon, size: 18, color: fg),
    );
    final children = iconFirst
        ? [iconWidget, Text(label, style: AppTypography.uiBody(fontSize: 12.5, fontWeight: FontWeight.w700, color: fg))]
        : [Text(label, style: AppTypography.uiBody(fontSize: 12.5, fontWeight: FontWeight.w700, color: fg)), iconWidget];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

// ===========================================================================
// التبويب 2 : المواضيع (73 موضوعًا + بحث بالكلمة / السورة / حالة القراءة)
// ===========================================================================
class _ThemesTab extends ConsumerStatefulWidget {
  final QuranThemePalette palette;
  final void Function(AyahMessage message) onOpenMessage;

  const _ThemesTab({
    required this.palette,
    required this.onOpenMessage,
  });

  @override
  ConsumerState<_ThemesTab> createState() => _ThemesTabState();
}

class _ThemesTabState extends ConsumerState<_ThemesTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<int> _expandedGroups = {0};

  static const List<({
    String title,
    IconData icon,
    List<String> slugs,
  })> _themeFamilies = [
    (
      title: 'العبادات والسكينة',
      icon: Icons.nights_stay_outlined,
      slugs: [
        'prayer',
        'fasting',
        'night',
        'worship',
        'dua',
        'remembrance',
        'quran',
        'protection',
        'repentance',
        'sincerity',
        'faith',
        'names',
      ],
    ),
    (
      title: 'مشاعر القلب والتزكية',
      icon: Icons.spa_outlined,
      slugs: [
        'inner',
        'patience',
        'sadness',
        'hope',
        'fear',
        'trust',
        'gratitude',
        'contentment',
        'humility',
        'selfcontrol',
        'acceptance',
        'peace',
        'journey',
      ],
    ),
    (
      title: 'الأخلاق والآداب',
      icon: Icons.auto_awesome,
      slugs: [
        'tongue',
        'forgiveness',
        'justice',
        'honesty',
        'modesty',
        'kindness',
        'respect',
        'rumors',
        'privacy',
        'conversation',
        'promises',
        'wisdom',
        'steadfastness',
      ],
    ),
    (
      title: 'الأسرة والصحبة والمجتمع',
      icon: Icons.favorite_border_rounded,
      slugs: [
        'parents',
        'family',
        'kinship',
        'relationships',
        'friends',
        'community',
        'orphans',
        'compassion',
        'service',
        'charity',
        'home',
        'rest',
      ],
    ),
    (
      title: 'الرزق والدنيا والآخرة',
      icon: Icons.wb_twilight_rounded,
      slugs: [
        'provision',
        'money',
        'debt',
        'time',
        'balance',
        'creation',
        'water',
        'food',
        'world',
        'accountability',
        'deeds',
        'afterlife',
        'paradise',
      ],
    ),
    (
      title: 'الهداية والقصص والعلم',
      icon: Icons.menu_book_rounded,
      slugs: [
        'guidance',
        'mercy',
        'knowledge',
        'learning',
        'prophets',
        'ibrahim',
        'yusuf',
        'moses',
        'maryam',
        'luqman',
      ],
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final themesAsync = ref.watch(ayahMessagesThemesProvider);
    final filter = ref.watch(ayahMessagesFilterProvider);
    final filteredAsync = ref.watch(filteredAyahMessagesProvider);
    final readIds = ref.watch(readAyahMessageIdsProvider).value ?? const {};
    final chapters = ref.watch(quranChaptersProvider).value ?? const [];
    final chapterMap = {for (final c in chapters) c.id: c.nameArabic};

    final hasActiveFilter = filter.query.trim().isNotEmpty ||
        filter.themeSlug != null ||
        filter.surahNumber != null ||
        filter.isRead != null;

    return Column(
      children: [
        // شريط البحث والفلاتر
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchCtrl,
                onChanged: (v) =>
                    ref.read(ayahMessagesFilterProvider.notifier).setQuery(v),
                style: AppTypography.uiBody(
                  fontSize: 13.5,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'ابحثي بكلمة، موضوع، أو مرجع (مثل 14:7)…',
                  hintStyle: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary.withValues(alpha: 0.78),
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: palette.deepGold,
                  ),
                  suffixIcon: hasActiveFilter
                      ? IconButton(
                          tooltip: 'مسح الفلاتر',
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: palette.textSecondary,
                          ),
                          onPressed: () {
                            _searchCtrl.clear();
                            ref
                                .read(ayahMessagesFilterProvider.notifier)
                                .reset();
                          },
                        )
                      : null,
                  isDense: true,
                  filled: true,
                  fillColor: palette.cardBackground.withValues(alpha: 0.88),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: palette.goldBorder.withValues(alpha: 0.5),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: palette.goldBorder.withValues(alpha: 0.45),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: palette.deepGold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipBtn(
                      label: 'الكل',
                      selected: filter.isRead == null,
                      palette: palette,
                      onTap: () => ref
                          .read(ayahMessagesFilterProvider.notifier)
                          .setReadFilter(null),
                    ),
                    const SizedBox(width: 6),
                    _FilterChipBtn(
                      label: 'مقروءة',
                      selected: filter.isRead == true,
                      palette: palette,
                      onTap: () => ref
                          .read(ayahMessagesFilterProvider.notifier)
                          .setReadFilter(true),
                    ),
                    const SizedBox(width: 6),
                    _FilterChipBtn(
                      label: 'لم تُقرأ بعد',
                      selected: filter.isRead == false,
                      palette: palette,
                      onTap: () => ref
                          .read(ayahMessagesFilterProvider.notifier)
                          .setReadFilter(false),
                    ),
                    if (filter.themeSlug != null) ...[
                      const SizedBox(width: 6),
                      _FilterChipBtn(
                        label: 'إلغاء الموضوع ×',
                        selected: true,
                        palette: palette,
                        onTap: () => ref
                            .read(ayahMessagesFilterProvider.notifier)
                            .setTheme(null),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        // إذا لم يوجد فلتر نشط -> شبكة المواضيع الـ 73، وإلا -> قائمة الرسائل المطابقة
        Expanded(
          child: !hasActiveFilter
              ? themesAsync.when(
                  loading: () => Center(
                    child: CircularProgressIndicator(color: palette.deepGold),
                  ),
                  error: (_, _) => Center(
                    child: QuranEmptyStateCard(
                      palette: palette,
                      icon: Icons.error_outline_rounded,
                      title: 'تعذّر تحميل المواضيع',
                      subtitle: 'حاولي مرة أخرى.',
                    ),
                  ),
                  data: (themes) {
                    if (themes.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: QuranEmptyStateCard(
                            palette: palette,
                            icon: Icons.local_florist_outlined,
                            title: 'لا توجد مواضيع معتمدة بعد',
                            subtitle: 'ستظهر جميع المواضيع فور اعتمادها.',
                          ),
                        ),
                      );
                    }
                    // Nuage de pétales pastel (Option 2) : léger, poétique et 2× plus lisible
                    const lightPetals = <({
                      Color bg,
                      Color border,
                      Color ink,
                      IconData icon,
                    })>[
                      (
                        bg: Color(0xFFFDF0F2),
                        border: Color(0xFFE4BDC6),
                        ink: Color(0xFF7B4653),
                        icon: Icons.spa_outlined,
                      ),
                      (
                        bg: Color(0xFFFFF6E0),
                        border: Color(0xFFE3C88E),
                        ink: Color(0xFF7E5C22),
                        icon: Icons.auto_awesome,
                      ),
                      (
                        bg: Color(0xFFEEF6F1),
                        border: Color(0xFFB7D3C2),
                        ink: Color(0xFF3E654F),
                        icon: Icons.local_florist_outlined,
                      ),
                      (
                        bg: Color(0xFFF5EFFB),
                        border: Color(0xFFD0BFE4),
                        ink: Color(0xFF5B4374),
                        icon: Icons.nights_stay_outlined,
                      ),
                      (
                        bg: Color(0xFFEEF5FC),
                        border: Color(0xFFB7CEE4),
                        ink: Color(0xFF405D78),
                        icon: Icons.wb_twilight_rounded,
                      ),
                      (
                        bg: Color(0xFFFEF1EA),
                        border: Color(0xFFE5C3B0),
                        ink: Color(0xFF7A513C),
                        icon: Icons.favorite_border_rounded,
                      ),
                    ];
                    const darkPetals = <({
                      Color bg,
                      Color border,
                      Color ink,
                      IconData icon,
                    })>[
                      (
                        bg: Color(0x3DCD929E),
                        border: Color(0x66E8BEC6),
                        ink: Color(0xFFFBF0F2),
                        icon: Icons.spa_outlined,
                      ),
                      (
                        bg: Color(0x3DDAB874),
                        border: Color(0x66EBD09A),
                        ink: Color(0xFFFFF4DA),
                        icon: Icons.auto_awesome,
                      ),
                      (
                        bg: Color(0x3D94BAA2),
                        border: Color(0x66BAD6C4),
                        ink: Color(0xFFE8F5ED),
                        icon: Icons.local_florist_outlined,
                      ),
                      (
                        bg: Color(0x3DB098CA),
                        border: Color(0x66D0BEE4),
                        ink: Color(0xFFF2EBFA),
                        icon: Icons.nights_stay_outlined,
                      ),
                      (
                        bg: Color(0x3D90AECA),
                        border: Color(0x66BAD2E8),
                        ink: Color(0xFFE8F3FC),
                        icon: Icons.wb_twilight_rounded,
                      ),
                      (
                        bg: Color(0x3DD4A690),
                        border: Color(0x66E8C6B4),
                        ink: Color(0xFFFBEEE6),
                        icon: Icons.favorite_border_rounded,
                      ),
                    ];
                    final petalSet =
                        palette.isNightMode ? darkPetals : lightPetals;

                    // تنظيم الـ 73 موضوعًا ضمن 6 فصول هادئة قابلة للطيّ (Option 4)
                    final bySlug = {for (final t in themes) t.slug: t};
                    final assigned = <String>{};
                    final groups = <({
                      String title,
                      IconData icon,
                      List<dynamic> items,
                      int toneIndex,
                    })>[];
                    for (var gi = 0; gi < _themeFamilies.length; gi++) {
                      final fam = _themeFamilies[gi];
                      final items = <dynamic>[];
                      for (final slug in fam.slugs) {
                        final found = bySlug[slug];
                        if (found != null) {
                          items.add(found);
                          assigned.add(slug);
                        }
                      }
                      if (items.isNotEmpty) {
                        groups.add((
                          title: fam.title,
                          icon: fam.icon,
                          items: items,
                          toneIndex: gi,
                        ));
                      }
                    }
                    final leftovers = themes
                        .where((t) => !assigned.contains(t.slug))
                        .toList(growable: false);
                    if (leftovers.isNotEmpty) {
                      groups.add((
                        title: 'مواضيع أخرى',
                        icon: Icons.local_florist_outlined,
                        items: leftovers,
                        toneIndex: 0,
                      ));
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                      itemCount: groups.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 11),
                      itemBuilder: (context, gi) {
                        final g = groups[gi];
                        final tone = petalSet[g.toneIndex % petalSet.length];
                        final expanded = _expandedGroups.contains(gi);
                        final countLabel = g.items.length == 2
                            ? 'موضوعان'
                            : (g.items.length >= 3 && g.items.length <= 10
                                ? '${g.items.length} مواضيع'
                                : '${g.items.length} موضوعًا');

                        return Container(
                          decoration: BoxDecoration(
                            color: palette.isNightMode
                                ? palette.cardBackground.withValues(alpha: 0.72)
                                : Colors.white.withValues(alpha: 0.80),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: expanded
                                  ? tone.border
                                  : palette.goldBorder.withValues(alpha: 0.36),
                              width: expanded ? 1.15 : 0.9,
                            ),
                            boxShadow: palette.isNightMode
                                ? null
                                : [
                                    BoxShadow(
                                      color: tone.border
                                          .withValues(alpha: expanded ? 0.24 : 0.12),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(21),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                InkWell(
                                  onTap: () => setState(() {
                                    if (expanded) {
                                      _expandedGroups.remove(gi);
                                    } else {
                                      _expandedGroups.add(gi);
                                    }
                                  }),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: tone.bg,
                                            border: Border.all(
                                              color: tone.border,
                                              width: 0.9,
                                            ),
                                          ),
                                          child: Icon(
                                            g.icon,
                                            size: 17,
                                            color: tone.ink,
                                          ),
                                        ),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Text(
                                            g.title,
                                            style: AppTypography.header(
                                              fontSize: 17.5,
                                              color: palette.textPrimary,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: tone.bg,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            countLabel,
                                            style: AppTypography.uiBody(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: tone.ink,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        AnimatedRotation(
                                          turns: expanded ? 0.5 : 0.0,
                                          duration:
                                              const Duration(milliseconds: 220),
                                          child: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 20,
                                            color: palette.deepGold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  alignment: Alignment.topCenter,
                                  child: expanded
                                      ? Container(
                                          padding: const EdgeInsets.fromLTRB(
                                            12,
                                            4,
                                            12,
                                            14,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border(
                                              top: BorderSide(
                                                color: tone.border
                                                    .withValues(alpha: 0.42),
                                                width: 0.8,
                                              ),
                                            ),
                                          ),
                                          child: Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: [
                                              for (final t in g.items)
                                                Material(
                                                  color: tone.bg,
                                                  borderRadius:
                                                      BorderRadius.circular(22),
                                                  child: InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      22,
                                                    ),
                                                    onTap: () => ref
                                                        .read(
                                                          ayahMessagesFilterProvider
                                                              .notifier,
                                                        )
                                                        .setTheme(t.slug),
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets
                                                              .fromLTRB(
                                                        9,
                                                        6.5,
                                                        12,
                                                        6.5,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(22),
                                                        border: Border.all(
                                                          color: tone.border,
                                                          width: 0.85,
                                                        ),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            t.labelAr,
                                                            style: AppTypography
                                                                .uiBody(
                                                              fontSize: 13,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: tone.ink,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 6,
                                                          ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 6,
                                                              vertical: 1,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: palette
                                                                      .isNightMode
                                                                  ? Colors.white
                                                                      .withValues(
                                                                      alpha:
                                                                          0.14,
                                                                    )
                                                                  : Colors.white
                                                                      .withValues(
                                                                      alpha:
                                                                          0.78,
                                                                    ),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                10,
                                                              ),
                                                            ),
                                                            child: Text(
                                                              '${t.count}',
                                                              style:
                                                                  AppTypography
                                                                      .uiBody(
                                                                fontSize: 10.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: tone.ink,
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
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                )
              : filteredAsync.when(
                  loading: () => Center(
                    child: CircularProgressIndicator(color: palette.deepGold),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (list) {
                    if (list.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: QuranEmptyStateCard(
                            palette: palette,
                            icon: Icons.search_off_rounded,
                            title: 'لم نجد رسائل مطابقة',
                            subtitle: 'جرّبي كلمة أخرى أو امسحي الفلاتر.',
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final msg = list[i];
                        return _MessageCompactTile(
                          message: msg,
                          chapterName: chapterMap[msg.surahNumber],
                          isRead: readIds.contains(msg.id),
                          palette: palette,
                          onTap: () => widget.onOpenMessage(msg),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ===========================================================================
// التبويب 3 : المفضلة
// ===========================================================================
class _FavoritesTab extends ConsumerWidget {
  final QuranThemePalette palette;
  final void Function(AyahMessage message) onOpenMessage;

  const _FavoritesTab({
    required this.palette,
    required this.onOpenMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favsAsync = ref.watch(favoriteAyahMessagesProvider);
    final readIds = ref.watch(readAyahMessageIdsProvider).value ?? const {};
    final chapters = ref.watch(quranChaptersProvider).value ?? const [];
    final chapterMap = {for (final c in chapters) c.id: c.nameArabic};

    return favsAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator(color: palette.deepGold),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (favs) {
        if (favs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: QuranEmptyStateCard(
                palette: palette,
                icon: Icons.favorite_border_rounded,
                title: 'مفضلتكِ فارغة حاليًا',
                subtitle:
                    'اضغطي على أيقونة القلب في أي رسالة لحفظها والعودة إليها وقت الحاجة.',
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          itemCount: favs.length,
          itemBuilder: (context, i) {
            final msg = favs[i];
            return _MessageCompactTile(
              message: msg,
              chapterName: chapterMap[msg.surahNumber],
              isRead: readIds.contains(msg.id),
              palette: palette,
              trailing: IconButton(
                tooltip: 'إزالة من المفضلة',
                icon: const Icon(
                  Icons.favorite_rounded,
                  size: 19,
                  color: Color(0xFFD16D89),
                ),
                onPressed: () => ref
                    .read(ayahMessagesPrefsProvider.notifier)
                    .toggleFavorite(msg.id),
              ),
              onTap: () => onOpenMessage(msg),
            );
          },
        );
      },
    );
  }
}

// ===========================================================================
// التبويب 4 : تدبّراتي (دفتر شخصي محلي وخاص)
// ===========================================================================
class _ReflectionsTab extends ConsumerStatefulWidget {
  final QuranThemePalette palette;
  final void Function(AyahMessage message) onOpenMessage;

  const _ReflectionsTab({
    required this.palette,
    required this.onOpenMessage,
  });

  @override
  ConsumerState<_ReflectionsTab> createState() => _ReflectionsTabState();
}

class _ReflectionsTabState extends ConsumerState<_ReflectionsTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final reflectionsAsync = ref.watch(ayahReflectionsProvider);
    final messages = ref.watch(ayahMessagesListProvider).value ?? const [];
    final msgMap = {for (final m in messages) m.id: m};
    final chapters = ref.watch(quranChaptersProvider).value ?? const [];
    final chapterMap = {for (final c in chapters) c.id: c.nameArabic};

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: palette.isNightMode
                      ? const Color(0xFF3A2424).withValues(alpha: 0.56)
                      : const Color(0xFFFDF2F4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: palette.goldBorder.withValues(alpha: 0.36),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 15,
                      color: palette.deepGold,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'دفتر خاص ومحفوظ محليًا على جهازكِ فقط — لا يُرسل لأي خادم.',
                        style: AppTypography.uiBody(
                          fontSize: 11.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                style: AppTypography.uiBody(
                  fontSize: 13.5,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'ابحثي في تدبّراتكِ…',
                  hintStyle: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary.withValues(alpha: 0.78),
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 19,
                    color: palette.deepGold,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: palette.cardBackground.withValues(alpha: 0.88),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: palette.goldBorder.withValues(alpha: 0.45),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: palette.goldBorder.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: reflectionsAsync.when(
            loading: () => Center(
              child: CircularProgressIndicator(color: palette.deepGold),
            ),
            error: (_, _) => const SizedBox.shrink(),
            data: (all) {
              final q = ArabicSearchNormalizer.normalize(_query);
              final list = q.isEmpty
                  ? all
                  : all
                      .where(
                        (r) =>
                            ArabicSearchNormalizer.normalize(r.content)
                                .contains(q) ||
                            r.verseKey.contains(_query.trim()),
                      )
                      .toList(growable: false);

              if (list.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: QuranEmptyStateCard(
                      palette: palette,
                      icon: Icons.edit_note_rounded,
                      title: all.isEmpty
                          ? 'لم تكتبي أي تدبّر بعد'
                          : 'لا توجد تدبّرات مطابقة',
                      subtitle: all.isEmpty
                          ? 'افتحي أي رسالة واضغطي «أضيفي تدبّرًا خاصًّا في دفتري».'
                          : 'جرّبي كلمة بحث أخرى.',
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final r = list[i];
                  final linked = msgMap[r.messageId];
                  final sName = chapterMap[r.surahNumber];
                  final refLabel = sName != null && sName.isNotEmpty
                      ? 'سورة $sName • آية ${r.ayahNumber}'
                      : 'آية ${r.verseKey}';
                  final d = r.updatedAt.toLocal();
                  final dateLabel =
                      '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                    decoration: BoxDecoration(
                      color: palette.cardBackground.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: palette.goldBorder.withValues(alpha: 0.48),
                        width: 0.9,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: linked == null
                                    ? null
                                    : () => widget.onOpenMessage(linked),
                                child: Text(
                                  refLabel,
                                  style: AppTypography.uiBody(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: palette.deepGold,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              dateLabel,
                              style: AppTypography.uiBody(
                                fontSize: 11,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          r.content,
                          style: AppTypography.arabic(fontSize: 16).copyWith(
                            color: palette.textPrimary,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (linked != null)
                              TextButton.icon(
                                onPressed: () => AyahReflectionSheet.show(
                                  context,
                                  message: linked,
                                  chapterNameArabic: sName,
                                  existing: r,
                                  palette: palette,
                                  onSave: (content) async {
                                    await ref
                                        .read(ayahReflectionsProvider.notifier)
                                        .updateReflection(
                                          id: r.id,
                                          messageId: r.messageId,
                                          content: content,
                                        );
                                  },
                                ),
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                  color: palette.deepGold,
                                ),
                                label: Text(
                                  'تعديل',
                                  style: AppTypography.uiBody(
                                    fontSize: 11.5,
                                    color: palette.deepGold,
                                  ),
                                ),
                              ),
                            TextButton.icon(
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: AlertDialog(
                                      title: const Text('حذف التدبّر؟'),
                                      content: const Text(
                                        'هل تريدين حذف هذه الملاحظة الشخصية نهائيًا من جهازكِ؟',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, false),
                                          child: const Text('إلغاء'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, true),
                                          child: const Text(
                                            'حذف',
                                            style: TextStyle(
                                              color: Color(0xFFC25E6D),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                                if (confirm == true) {
                                  await ref
                                      .read(ayahReflectionsProvider.notifier)
                                      .deleteReflection(
                                        id: r.id,
                                        messageId: r.messageId,
                                      );
                                }
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 16,
                                color: Color(0xFFC25E6D),
                              ),
                              label: Text(
                                'حذف',
                                style: AppTypography.uiBody(
                                  fontSize: 11.5,
                                  color: const Color(0xFFC25E6D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// مكوّنات مساعدة
// ===========================================================================
class _FilterChipBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final QuranThemePalette palette;
  final VoidCallback onTap;

  const _FilterChipBtn({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? palette.deepGold.withValues(alpha: 0.22)
          : palette.cardBackground.withValues(alpha: 0.65),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? palette.deepGold
              : palette.goldBorder.withValues(alpha: 0.4),
          width: selected ? 1.1 : 0.8,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? palette.textPrimary : palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageCompactTile extends StatelessWidget {
  final AyahMessage message;
  final String? chapterName;
  final bool isRead;
  final QuranThemePalette palette;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MessageCompactTile({
    required this.message,
    this.chapterName,
    required this.isRead,
    required this.palette,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final refLabel = chapterName != null && chapterName!.isNotEmpty
        ? 'سورة $chapterName • آية ${message.ayahNumber}'
        : 'آية ${message.verseKey}';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: palette.cardBackground.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: palette.goldBorder.withValues(alpha: 0.45),
                width: 0.9,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            message.categoryLabelAr,
                            style: AppTypography.uiBody(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: palette.deepGold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '• $refLabel',
                            style: AppTypography.uiBody(
                              fontSize: 11,
                              color: palette.textSecondary,
                            ),
                          ),
                          if (isRead) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 13,
                              color: const Color(0xFF6B9E78),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        message.heartMessage,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.arabic(fontSize: 16).copyWith(
                          color: palette.textPrimary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                trailing ??
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 20,
                        color: palette.deepGold,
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

class _MessageReaderSheet extends ConsumerWidget {
  final AyahMessage message;
  final QuranThemePalette palette;

  const _MessageReaderSheet({
    required this.message,
    required this.palette,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(ayahMessagesPrefsProvider).value;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.90,
        ),
        decoration: BoxDecoration(
          color: palette.isNightMode
              ? const Color(0xFF281718)
              : const Color(0xFFFFFCF8),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(
            color: palette.goldBorder.withValues(alpha: 0.65),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    QuranCircleIconButton(
                      palette: palette,
                      size: 36,
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'آيَةٌ وَرِسَالَةٌ',
                        textAlign: TextAlign.center,
                        style: AppTypography.thuluth(
                          fontSize: 22,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 36),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: AyahMessageDetailBody(
                    message: message,
                    palette: palette,
                    showSimpleMeaning: prefs?.showSimpleMeaning ?? true,
                    showReflectionQuestion:
                        prefs?.showReflectionQuestion ?? true,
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

class _AyahMessagesSettingsSheet extends ConsumerWidget {
  final QuranThemePalette palette;
  final void Function(AyahMessage message) onSelectHistoryMessage;

  const _AyahMessagesSettingsSheet({
    required this.palette,
    required this.onSelectHistoryMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(ayahMessagesPrefsProvider);
    final historyAsync = ref.watch(ayahViewHistoryProvider);
    final messages = ref.watch(ayahMessagesListProvider).value ?? const [];
    final msgMap = {for (final m in messages) m.id: m};
    final prefs = prefsAsync.value ?? const AyahMessagePrefs();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.78,
        ),
        decoration: BoxDecoration(
          color: palette.isNightMode
              ? const Color(0xFF2B1A19)
              : const Color(0xFFFFFCF8),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(
            color: palette.goldBorder.withValues(alpha: 0.65),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: palette.goldBorder.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'إعدادات آية ورسالة',
                  textAlign: TextAlign.center,
                  style: AppTypography.thuluth(
                    fontSize: 24,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'إظهار الفهم المبسّط',
                    style: AppTypography.uiBody(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  value: prefs.showSimpleMeaning,
                  activeTrackColor: palette.deepGold,
                  onChanged: (v) => ref
                      .read(ayahMessagesPrefsProvider.notifier)
                      .updateDisplaySettings(showSimpleMeaning: v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'إظهار سؤال التأمّل',
                    style: AppTypography.uiBody(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  value: prefs.showReflectionQuestion,
                  activeTrackColor: palette.deepGold,
                  onChanged: (v) => ref
                      .read(ayahMessagesPrefsProvider.notifier)
                      .updateDisplaySettings(showReflectionQuestion: v),
                ),
                const SizedBox(height: 10),
                Divider(color: palette.goldBorder.withValues(alpha: 0.3)),
                const SizedBox(height: 10),
                Text(
                  'آخر الرسائل المقروءة',
                  style: AppTypography.uiBody(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.deepGold,
                  ),
                ),
                const SizedBox(height: 8),
                historyAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (entries) {
                    if (entries.isEmpty) {
                      return Text(
                        'لا يوجد سجل قراءة بعد.',
                        style: AppTypography.uiBody(
                          fontSize: 12.5,
                          color: palette.textSecondary,
                        ),
                      );
                    }
                    final seen = <String>{};
                    final unique = <AyahMessage>[];
                    for (final e in entries) {
                      if (seen.add(e.messageId)) {
                        final msg = msgMap[e.messageId];
                        if (msg != null) unique.add(msg);
                      }
                      if (unique.length >= 6) break;
                    }
                    return Column(
                      children: unique
                          .map(
                            (m) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.history_rounded,
                                size: 18,
                                color: palette.deepGold,
                              ),
                              title: Text(
                                m.heartMessage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.arabic(fontSize: 14.5)
                                    .copyWith(color: palette.textPrimary),
                              ),
                              subtitle: Text(
                                '${m.categoryLabelAr} • ${m.verseKey}',
                                style: AppTypography.uiBody(
                                  fontSize: 11,
                                  color: palette.textSecondary,
                                ),
                              ),
                              onTap: () => onSelectHistoryMessage(m),
                            ),
                          )
                          .toList(growable: false),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
