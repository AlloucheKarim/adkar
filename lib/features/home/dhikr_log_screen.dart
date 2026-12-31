import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/models.dart';
import '../../core/progress_service.dart';
import '../../core/theme_service.dart';
import '../../core/utils.dart';
import '../../shared/scaffold_with_background.dart';

class DhikrLogScreen extends StatefulWidget {
  const DhikrLogScreen({super.key});

  @override
  State<DhikrLogScreen> createState() => _DhikrLogScreenState();
}

class _DhikrLogScreenState extends State<DhikrLogScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  Widget _staggered(int index, Widget child) {
    final start = (index * 0.07).clamp(0.0, 0.45);
    final end = (start + 0.48).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  static ({String title, bool isShort}) _categoryLabel(DhikrCategory category) {
    return switch (category) {
      DhikrCategory.morning => (title: 'أذكار الصباح', isShort: false),
      DhikrCategory.morningShort => (title: 'أذكار الصباح', isShort: true),
      DhikrCategory.evening => (title: 'أذكار المساء', isShort: false),
      DhikrCategory.eveningShort => (title: 'أذكار المساء', isShort: true),
      DhikrCategory.sleep => (title: 'أذكار قبل النوم', isShort: false),
      DhikrCategory.wakingUp => (title: 'أذكار الاستيقاظ', isShort: false),
      DhikrCategory.afterPrayer => (title: 'أذكار بعد الصلاة', isShort: false),
      DhikrCategory.leavingHome => (
        title: 'أذكار الخروج من المنزل',
        isShort: false,
      ),
      DhikrCategory.enteringHome => (
        title: 'أذكار الدخول إلى المنزل',
        isShort: false,
      ),
      DhikrCategory.feelings => (title: 'دعاء المشاعر', isShort: false),
    };
  }

  static ({IconData icon, Color tint}) _categoryStyle(
    DhikrCategory category,
    bool isNightMode,
  ) {
    return switch (category) {
      DhikrCategory.morning || DhikrCategory.morningShort => (
        icon: Icons.wb_sunny_outlined,
        tint: isNightMode ? const Color(0xFFF0C978) : const Color(0xFFC48A2E),
      ),
      DhikrCategory.evening || DhikrCategory.eveningShort => (
        icon: Icons.nights_stay_outlined,
        tint: isNightMode ? const Color(0xFFE7B6C8) : const Color(0xFF9C5B70),
      ),
      DhikrCategory.sleep => (
        icon: Icons.bedtime_outlined,
        tint: isNightMode ? const Color(0xFFCBBEE6) : const Color(0xFF6B5B8C),
      ),
      DhikrCategory.wakingUp => (
        icon: Icons.wb_twilight_outlined,
        tint: isNightMode ? const Color(0xFFF2BE91) : const Color(0xFFBD7642),
      ),
      DhikrCategory.afterPrayer => (
        icon: Icons.mosque_outlined,
        tint: isNightMode ? const Color(0xFFB5D2BC) : const Color(0xFF4F7A5B),
      ),
      DhikrCategory.leavingHome => (
        icon: Icons.logout_rounded,
        tint: isNightMode ? const Color(0xFFE6C98A) : const Color(0xFF9E7B42),
      ),
      DhikrCategory.enteringHome => (
        icon: Icons.home_outlined,
        tint: isNightMode ? const Color(0xFFE6C98A) : const Color(0xFF8C6643),
      ),
      DhikrCategory.feelings => (
        icon: Icons.favorite_outline_rounded,
        tint: isNightMode ? const Color(0xFFEFB5C2) : const Color(0xFFA85469),
      ),
    };
  }

  static String _formatDateTitle(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final today = DateUtils.dateOnly(DateTime.now());
      final d = DateUtils.dateOnly(date);

      if (d == today) return 'اليوم';
      if (d == today.subtract(const Duration(days: 1))) return 'أمس';

      const arabicMonths = [
        'يناير',
        'فبراير',
        'مارس',
        'أبريل',
        'مايو',
        'يونيو',
        'يوليو',
        'أغسطس',
        'سبتمبر',
        'أكتوبر',
        'نوفمبر',
        'ديسمبر',
      ];
      return '${date.day} ${arabicMonths[date.month - 1]} ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  static String _formatFullArabicDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      const arabicDays = [
        'الإثنين',
        'الثلاثاء',
        'الأربعاء',
        'الخميس',
        'الجمعة',
        'السبت',
        'الأحد',
      ];
      const arabicMonths = [
        'يناير',
        'فبراير',
        'مارس',
        'أبريل',
        'مايو',
        'يونيو',
        'يوليو',
        'أغسطس',
        'سبتمبر',
        'أكتوبر',
        'نوفمبر',
        'ديسمبر',
      ];
      return '${arabicDays[date.weekday - 1]} ${date.day} ${arabicMonths[date.month - 1]}';
    } catch (_) {
      return '';
    }
  }

  static String _entriesCountBadge(int count) {
    if (count == 1) return 'ذكر واحد';
    if (count == 2) return 'ذكران';
    if (count >= 3 && count <= 10) return '$count أذكار';
    return '$count ذكرا';
  }

  void _confirmDelete(BuildContext context, DhikrLogEntry entry) {
    final isNightMode = ThemeService().isNightMode;
    final primaryColor =
        isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF5D4037);
    final secondaryColor = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.90)
        : const Color(0xFF8D6E63);
    final label = _categoryLabel(entry.category).title;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: isNightMode
                ? const Color(0xFF33201E)
                : const Color(0xFFFFFCF8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(
                color: const Color(0xFFE6C98A).withValues(alpha: 0.55),
                width: 1.0,
              ),
            ),
            title: Text(
              'حذف السجل',
              textAlign: TextAlign.center,
              style: AppTypography.header(
                fontSize: 20,
                color: primaryColor,
              ),
            ),
            content: Text(
              'هل تريدين حذف "$label" من سجل ${_formatDateTitle(entry.date)}؟',
              textAlign: TextAlign.center,
              style: AppTypography.arabic(
                fontSize: 16,
                color: secondaryColor,
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'إلغاء',
                  style: AppTypography.uiBody(
                    color: primaryColor.withValues(alpha: 0.72),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  ProgressService().deleteLogEntry(entry.date, entry.category);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                        backgroundColor: isNightMode
                            ? const Color(0xFF4A332D)
                            : const Color(0xFF6B4C3B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: const Color(0xFFE6C98A)
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        content: Text(
                          'تم حذف السجل بنجاح',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: AppTypography.uiBody(
                            fontSize: 14,
                            color: const Color(0xFFFFFBF3),
                          ),
                        ),
                      ),
                    );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isNightMode
                      ? const Color(0xFF8A4A52)
                      : const Color(0xFF9E5A62),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'حذف',
                  style: AppTypography.uiBody(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([ThemeService(), ProgressService()]),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor =
            isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF5D4037);
        final secondaryColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.86)
            : const Color(0xFF8D6E63);
        final goldOuter = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.52)
            : const Color(0xFFC9A66B).withValues(alpha: 0.62);
        final goldInner = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.16)
            : const Color(0xFFE6C98A).withValues(alpha: 0.34);

        final logs = ProgressService().dhikrLogs.reversed.toList();
        final Map<String, List<DhikrLogEntry>> grouped = {};
        for (final entry in logs) {
          grouped.putIfAbsent(entry.date, () => []).add(entry);
        }
        final sortedDates = grouped.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              'سجل الأذكار',
              style: AppTypography.thuluth(fontSize: 27).copyWith(
                color: primaryColor,
              ),
            ),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/divider.png',
                      width: 210,
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: logs.isEmpty
                          ? _EmptyDhikrLogState(
                              isNightMode: isNightMode,
                              primaryColor: primaryColor,
                              secondaryColor: secondaryColor,
                              goldOuter: goldOuter,
                              goldInner: goldInner,
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                              itemCount: sortedDates.length,
                              itemBuilder: (context, index) {
                                final dateStr = sortedDates[index];
                                final entries = grouped[dateStr]!;
                                return _staggered(
                                  index,
                                  _DayLogCard(
                                    dateTitle: _formatDateTitle(dateStr),
                                    dateSubtitle:
                                        _formatFullArabicDate(dateStr),
                                    countBadge:
                                        _entriesCountBadge(entries.length),
                                    entries: entries,
                                    isNightMode: isNightMode,
                                    primaryColor: primaryColor,
                                    secondaryColor: secondaryColor,
                                    goldOuter: goldOuter,
                                    goldInner: goldInner,
                                    onDelete: (entry) =>
                                        _confirmDelete(context, entry),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DayLogCard extends StatelessWidget {
  final String dateTitle;
  final String dateSubtitle;
  final String countBadge;
  final List<DhikrLogEntry> entries;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final Color goldOuter;
  final Color goldInner;
  final ValueChanged<DhikrLogEntry> onDelete;

  const _DayLogCard({
    required this.dateTitle,
    required this.dateSubtitle,
    required this.countBadge,
    required this.entries,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.goldOuter,
    required this.goldInner,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
            : const Color(0xFFFFFCF7).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: goldOuter, width: 1.1),
        boxShadow: isNightMode
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFFC9A66B).withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: goldInner, width: 0.7),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Date header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6C98A).withValues(
                    alpha: isNightMode ? 0.10 : 0.14,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: isNightMode
                          ? const Color(0xFFE6C98A)
                          : const Color(0xFFB58E4E),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      dateTitle,
                      style: AppTypography.header(
                        fontSize: 15,
                        color: isNightMode
                            ? const Color(0xFFE6C98A)
                            : const Color(0xFF8C6239),
                      ).copyWith(height: 1.15),
                    ),
                    if (dateSubtitle.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '• $dateSubtitle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.uiBody(
                            fontSize: 11,
                            color: secondaryColor.withValues(alpha: 0.75),
                          ).copyWith(height: 1.1),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isNightMode
                            ? const Color(0xFFE6C98A).withValues(alpha: 0.14)
                            : Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: goldOuter.withValues(alpha: 0.45),
                          width: 0.7,
                        ),
                      ),
                      child: Text(
                        countBadge,
                        style: AppTypography.uiBody(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isNightMode
                              ? const Color(0xFFE6C98A)
                              : const Color(0xFF8D6E63),
                        ).copyWith(height: 1.1),
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < entries.length; i++) ...[
                _LogEntryRow(
                  entry: entries[i],
                  isNightMode: isNightMode,
                  primaryColor: primaryColor,
                  secondaryColor: secondaryColor,
                  goldOuter: goldOuter,
                  onDelete: () => onDelete(entries[i]),
                ),
                if (i < entries.length - 1)
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: const Color(0xFFE6C98A).withValues(alpha: 0.22),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LogEntryRow extends StatelessWidget {
  final DhikrLogEntry entry;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final Color goldOuter;
  final VoidCallback onDelete;

  const _LogEntryRow({
    required this.entry,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.goldOuter,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final info = _DhikrLogScreenState._categoryLabel(entry.category);
    final style = _DhikrLogScreenState._categoryStyle(
      entry.category,
      isNightMode,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: style.tint.withValues(alpha: isNightMode ? 0.16 : 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: style.tint.withValues(alpha: isNightMode ? 0.42 : 0.32),
                width: 0.85,
              ),
            ),
            child: Icon(
              style.icon,
              size: 18,
              color: style.tint,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 2,
              children: [
                Text(
                  info.title.preventOrphan(),
                  style: AppTypography.arabic(fontSize: 15.5).copyWith(
                    color: primaryColor,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
                if (info.isShort)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6C98A).withValues(
                        alpha: isNightMode ? 0.16 : 0.22,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: goldOuter.withValues(alpha: 0.45),
                        width: 0.7,
                      ),
                    ),
                    child: Text(
                      'مختصرة',
                      style: AppTypography.uiBody(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isNightMode
                            ? const Color(0xFFE6C98A)
                            : const Color(0xFF8C6239),
                      ).copyWith(height: 1.15),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 19,
              color: secondaryColor.withValues(alpha: 0.55),
            ),
            onPressed: onDelete,
            tooltip: 'حذف',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
          ),
        ],
      ),
    );
  }
}

class _EmptyDhikrLogState extends StatelessWidget {
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final Color goldOuter;
  final Color goldInner;

  const _EmptyDhikrLogState({
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.goldOuter,
    required this.goldInner,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          decoration: BoxDecoration(
            color: isNightMode
                ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
                : const Color(0xFFFFFCF7).withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: goldOuter, width: 1.1),
          ),
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: goldInner, width: 0.7),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6C98A).withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: goldOuter.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Icon(
                    Icons.menu_book_outlined,
                    size: 28,
                    color: isNightMode
                        ? const Color(0xFFE6C98A)
                        : const Color(0xFFB58E4E),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'سجلك فارغ الآن',
                  style: AppTypography.header(
                    fontSize: 20,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'سيظهر هنا كل ما أتممتيه من الأذكار يوما بيوم',
                  textAlign: TextAlign.center,
                  style: AppTypography.arabic(
                    fontSize: 15,
                    color: secondaryColor.withValues(alpha: 0.85),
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
