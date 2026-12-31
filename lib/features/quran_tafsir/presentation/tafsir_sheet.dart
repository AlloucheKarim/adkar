import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../data/quranenc_tafsir_service.dart';
import '../data/tafsir_display_names.dart';

/// لوحة التفسير الأنيقة والمنظّمة:
/// صف واحد للّغات الأساسية + شريط أفقي لاختيار كتاب التفسير باسمه الواضح
/// + بطاقة قراءة مريحة مع التحكم بحجم الخط والنسخ.
class QuranTafsirSheet extends ConsumerStatefulWidget {
  final QuranVerse verse;
  final String chapterNameArabic;

  const QuranTafsirSheet({
    super.key,
    required this.verse,
    required this.chapterNameArabic,
  });

  @override
  ConsumerState<QuranTafsirSheet> createState() => _QuranTafsirSheetState();
}

class _QuranTafsirSheetState extends ConsumerState<QuranTafsirSheet> {
  static const List<({String code, String label})> _primaryLangs = [
    (code: 'arabic', label: 'العربية'),
    (code: 'french', label: 'الفرنسية'),
    (code: 'english', label: 'الإنجليزية'),
    (code: 'russian', label: 'الروسية'),
  ];

  /// تعديل حجم الخط داخل لوحة التفسير فقط (-2..+6).
  double _fontDelta = 0;

  /// تبويب اللغة النشط مؤقتاً (مثل `other` عند تصفح بقية اللغات).
  String? _selectedGroup;

  bool _matchesLang(QuranResourceInfo item, String code) {
    final l = (item.languageName ?? '').toLowerCase();
    return switch (code) {
      'arabic' => l.contains('arabic') || l == 'ar',
      'french' => l.contains('french') || l.contains('français') || l == 'fr',
      'english' => l.contains('english') || l == 'en',
      'russian' => l.contains('russian') || l == 'ru',
      _ => false,
    };
  }

  String _langGroupFor(QuranResourceInfo item) {
    for (final lang in _primaryLangs) {
      if (_matchesLang(item, lang.code)) return lang.code;
    }
    return 'other';
  }

  String _langAr(String? raw) => TafsirDisplayNames.languageAr(raw);

  bool _isRtlLang(String raw) {
    final l = raw.toLowerCase();
    return l.startsWith('ar') ||
        l.contains('arabic') ||
        l.contains('عرب') ||
        l.startsWith('ur') ||
        l.contains('urdu') ||
        l.startsWith('ku') ||
        l.contains('kurdish') ||
        l.startsWith('fa') ||
        l.contains('persian') ||
        l.contains('farsi');
  }

  String _displayBookName(QuranResourceInfo? info, {bool short = false}) =>
      TafsirDisplayNames.bookName(info, short: short);

  String _cleanChapterName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('سورة ')) return trimmed.substring(5).trim();
    return trimmed;
  }

  String _ayahNumberLabel(String verseKey) {
    final parts = verseKey.split(':');
    return parts.length > 1 ? parts[1] : verseKey;
  }

  /// مواءمة ترقيم الفاتحة في ورش مع مصادر التفسير المعتمدة على عدّ حفص:
  /// في ورش: 1:1 (الحمد لله) = 1:2 في حفص، ...، 1:6 و1:7 = 1:7 في حفص.
  String _tafsirLookupKey(String verseKey, {required bool isWarsh}) {
    if (!isWarsh) return verseKey;
    final parts = verseKey.split(':');
    if (parts.length == 2 && parts[0] == '1') {
      final v = int.tryParse(parts[1]);
      if (v != null && v >= 1 && v <= 7) {
        return '1:${v < 7 ? v + 1 : 7}';
      }
    }
    return verseKey;
  }

  @override
  Widget build(BuildContext context) {
    return _buildSheet(context);
  }

  Widget _buildSheet(BuildContext context) {
    final settings = ref.watch(quranReadingSettingsProvider);
    final tafsirsAsync = ref.watch(quranTafsirResourcesProvider);

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNight = ThemeService().isNightMode;
        final palette = QuranThemePalette(isNight);

        final remote = tafsirsAsync.maybeWhen(
          data: (list) => list,
          orElse: () => const <QuranResourceInfo>[],
        );
        final allOptions = <QuranResourceInfo>[
          QuranEncTafsirService.frenchMokhtasarResource,
          ...remote,
        ];

        // تجميع التفاسير حسب اللغة (إخفاء الفوضى والتكرار)
        final grouped = <String, List<QuranResourceInfo>>{
          for (final lang in _primaryLangs) lang.code: <QuranResourceInfo>[],
          'other': <QuranResourceInfo>[],
        };
        for (final item in allOptions) {
          grouped[_langGroupFor(item)]!.add(item);
        }

        // تحديد التفسير النشط
        final savedInfo = allOptions.cast<QuranResourceInfo?>().firstWhere(
              (e) => e?.resourceId == settings.selectedTafsirId,
              orElse: () => null,
            );
        final fallbackInfo = (grouped['arabic']!.isNotEmpty
                ? grouped['arabic']!.first
                : null) ??
            (grouped['french']!.isNotEmpty ? grouped['french']!.first : null) ??
            (allOptions.isNotEmpty ? allOptions.first : null);

        final effectiveGroup = _selectedGroup ??
            (savedInfo != null ? _langGroupFor(savedInfo) : null) ??
            (fallbackInfo != null ? _langGroupFor(fallbackInfo) : 'arabic');

        final booksInGroup = grouped[effectiveGroup] ?? const [];
        final activeInfo = (savedInfo != null &&
                booksInGroup.any((b) => b.resourceId == savedInfo.resourceId))
            ? savedInfo
            : (booksInGroup.isNotEmpty ? booksInGroup.first : fallbackInfo);
        final activeId = activeInfo?.resourceId;

        final hasOtherLangs = grouped['other']!.isNotEmpty;
        final goldBorder =
            palette.goldBorder.withValues(alpha: isNight ? 0.45 : 0.72);
        final ayahNum = _ayahNumberLabel(widget.verse.verseKey);
        final chapterClean = _cleanChapterName(widget.chapterNameArabic);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            initialChildSize: 0.74,
            minChildSize: 0.44,
            maxChildSize: 0.94,
            builder: (context, scrollController) {
              return Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                decoration: BoxDecoration(
                  color: palette.sheetBackground,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border.all(color: goldBorder, width: 1.05),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.goldBorder.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // ترويسة هادئة ومتناسقة مع الهوية
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.roseWash,
                            border: Border.all(color: goldBorder, width: 0.85),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            size: 18,
                            color: palette.deepGold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'تفسير سورة $chapterClean',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.thuluth(
                                  fontSize: 22,
                                  color: palette.textPrimary,
                                ).copyWith(height: 1.35),
                              ),
                              Text(
                                'الآية $ayahNum',
                                style: AppTypography.uiBody(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.deepGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Material(
                          color: palette.cardBackground,
                          shape: CircleBorder(
                            side: BorderSide(color: goldBorder, width: 0.85),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(context),
                            child: SizedBox(
                              width: 34,
                              height: 34,
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // الصف الأول: اللغات الأساسية في سطر واحد نظيف + زر «أخرى» عند وجود لغات إضافية
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final lang in _primaryLangs)
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: _TafsirLangPill(
                                label: lang.label,
                                isActive: effectiveGroup == lang.code,
                                available: grouped[lang.code]!.isNotEmpty,
                                palette: palette,
                                onTap: grouped[lang.code]!.isNotEmpty
                                    ? () {
                                        final firstBook =
                                            grouped[lang.code]!.first;
                                        setState(
                                          () => _selectedGroup = lang.code,
                                        );
                                        if (savedInfo == null ||
                                            _langGroupFor(savedInfo) !=
                                                lang.code) {
                                          ref
                                              .read(
                                                quranReadingSettingsProvider
                                                    .notifier,
                                              )
                                              .selectTafsir(
                                                firstBook.resourceId,
                                              );
                                        }
                                      }
                                    : null,
                              ),
                            ),
                          if (hasOtherLangs)
                            _TafsirLangPill(
                              label: 'لغات أخرى',
                              isActive: effectiveGroup == 'other',
                              available: true,
                              palette: palette,
                              onTap: () {
                                final firstBook = grouped['other']!.first;
                                setState(() => _selectedGroup = 'other');
                                if (savedInfo == null ||
                                    _langGroupFor(savedInfo) != 'other') {
                                  ref
                                      .read(
                                        quranReadingSettingsProvider.notifier,
                                      )
                                      .selectTafsir(firstBook.resourceId);
                                }
                              },
                            ),
                        ],
                      ),
                    ),

                    // الصف الثاني (فقط إذا كان هناك أكثر من كتاب للغة المختارة): شريط أفقي بأسماء الكتب الحقيقية
                    if (booksInGroup.length > 1 ||
                        effectiveGroup == 'other') ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 32,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: booksInGroup.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (_, index) {
                            final book = booksInGroup[index];
                            final selected = book.resourceId == activeId;
                            final shortName =
                                _displayBookName(book, short: true);
                            final label = effectiveGroup == 'other'
                                ? '$shortName • ${_langAr(book.languageName)}'
                                : shortName;
                            return _TafsirBookChip(
                              label: label,
                              selected: selected,
                              palette: palette,
                              onTap: () => ref
                                  .read(quranReadingSettingsProvider.notifier)
                                  .selectTafsir(book.resourceId),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    // بطاقة نص التفسير بإطار ذهبي مزدوج رقيق وأزرار حجم الخط والنسخ
                    Expanded(
                      child: activeId == null
                          ? Center(
                              child: Text(
                                'لا توجد تفاسير متاحة حالياً.',
                                textAlign: TextAlign.center,
                                style: AppTypography.uiBody(
                                  fontSize: 14,
                                  color: palette.textSecondary,
                                ),
                              ),
                            )
                          : Builder(
                              builder: (_) {
                                final lookupKey = _tafsirLookupKey(
                                  widget.verse.verseKey,
                                  isWarsh: settings.isWarsh,
                                );
                                return FutureBuilder<QuranTafsir?>(
                                  key: ValueKey(
                                    'tafsir_${lookupKey}_$activeId',
                                  ),
                                  future: activeId ==
                                          QuranEncTafsirService
                                              .frenchMokhtasarId
                                      ? QuranEncTafsirService.instance
                                          .fetchFrenchMokhtasar(lookupKey)
                                      : ref
                                          .read(quranRepositoryProvider)
                                          .getTafsirForVerse(
                                            lookupKey,
                                            resourceId: activeId,
                                          ),
                                  builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Center(
                                    child: CircularProgressIndicator(
                                      color: palette.deepGold,
                                    ),
                                  );
                                }
                                final tafsir = snapshot.data;
                                if (tafsir == null || tafsir.text.isEmpty) {
                                  return Center(
                                    child: Text(
                                      'التفسير غير متوفر للآية ${widget.verse.verseKey} حالياً. تحققي من اتصال الإنترنت.',
                                      textAlign: TextAlign.center,
                                      style: AppTypography.uiBody(
                                        fontSize: 14,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  );
                                }

                                final effectiveLang = (activeInfo?.languageName
                                            ?.trim()
                                            .isNotEmpty ==
                                        true)
                                    ? activeInfo!.languageName!
                                    : tafsir.language;
                                final langLower = effectiveLang.toLowerCase();
                                final isRtl = _isRtlLang(effectiveLang) ||
                                    (langLower.isEmpty &&
                                        RegExp(r'[\u0600-\u06FF]')
                                            .hasMatch(tafsir.text));
                                final bookName = _displayBookName(activeInfo);

                                return ListView(
                                  controller: scrollController,
                                  padding: const EdgeInsets.only(bottom: 8),
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: palette.cardBackground,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: goldBorder,
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Container(
                                        margin: const EdgeInsets.all(3),
                                        padding: const EdgeInsets.fromLTRB(
                                          14,
                                          12,
                                          14,
                                          16,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(17),
                                          border: Border.all(
                                            color: palette.goldBorder
                                                .withValues(alpha: 0.28),
                                            width: 0.75,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 3.5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: palette.roseWash,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        12,
                                                      ),
                                                      border: Border.all(
                                                        color: palette
                                                            .goldBorder
                                                            .withValues(
                                                          alpha: 0.35,
                                                        ),
                                                        width: 0.75,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      bookName.isNotEmpty
                                                          ? bookName
                                                          : _langAr(
                                                              effectiveLang,
                                                            ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          AppTypography.uiBody(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: palette.deepGold,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                _SmallToolButton(
                                                  icon: Icons.text_decrease_rounded,
                                                  tooltip: 'تصغير الخط',
                                                  palette: palette,
                                                  onTap: _fontDelta > -2
                                                      ? () => setState(
                                                            () =>
                                                                _fontDelta -= 1,
                                                          )
                                                      : null,
                                                ),
                                                const SizedBox(width: 4),
                                                _SmallToolButton(
                                                  icon: Icons.text_increase_rounded,
                                                  tooltip: 'تكبير الخط',
                                                  palette: palette,
                                                  onTap: _fontDelta < 6
                                                      ? () => setState(
                                                            () =>
                                                                _fontDelta += 1,
                                                          )
                                                      : null,
                                                ),
                                                const SizedBox(width: 4),
                                                _SmallToolButton(
                                                  icon: Icons.copy_rounded,
                                                  tooltip: 'نسخ التفسير',
                                                  palette: palette,
                                                  onTap: () async {
                                                    await Clipboard.setData(
                                                      ClipboardData(
                                                        text: tafsir.text,
                                                      ),
                                                    );
                                                    if (!context.mounted) {
                                                      return;
                                                    }
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          'تم نسخ التفسير',
                                                        ),
                                                        duration: Duration(
                                                          seconds: 2,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Divider(
                                              height: 1,
                                              color: palette.goldBorder
                                                  .withValues(alpha: 0.30),
                                            ),
                                            const SizedBox(height: 12),
                                            Directionality(
                                              textDirection: isRtl
                                                  ? TextDirection.rtl
                                                  : TextDirection.ltr,
                                              child: SelectableText(
                                                tafsir.text,
                                                textAlign: isRtl
                                                    ? TextAlign.right
                                                    : TextAlign.left,
                                                style: isRtl
                                                    ? AppTypography.arabic(
                                                        fontSize:
                                                            18.5 + _fontDelta,
                                                        color:
                                                            palette.textPrimary,
                                                      ).copyWith(height: 1.92)
                                                    : AppTypography.phonetic(
                                                        fontSize: 14.5 +
                                                            (_fontDelta * 0.7),
                                                        color:
                                                            palette.textPrimary,
                                                      ).copyWith(height: 1.68),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TafsirLangPill extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool available;
  final QuranThemePalette palette;
  final VoidCallback? onTap;

  const _TafsirLangPill({
    required this.label,
    required this.isActive,
    required this.available,
    required this.palette,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isNight = palette.isNightMode;
    return Material(
      color: Colors.transparent,
      shape: const StadiumBorder(),
      child: Ink(
        decoration: ShapeDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: isNight
                      ? const [Color(0xFFC2955B), Color(0xFF9A6E3C)]
                      : const [Color(0xFFC99C62), Color(0xFFAE804A)],
                )
              : null,
          color: isActive ? null : palette.softSurface,
          shape: StadiumBorder(
            side: BorderSide(
              color: isActive
                  ? Colors.transparent
                  : palette.goldBorder.withValues(alpha: 0.42),
              width: 0.85,
            ),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: available ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Text(
              label,
              maxLines: 1,
              style: AppTypography.uiBody(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                color: !available
                    ? palette.textSecondary.withValues(alpha: 0.45)
                    : isActive
                        ? const Color(0xFFFFFAF3)
                        : palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TafsirBookChip extends StatelessWidget {
  final String label;
  final bool selected;
  final QuranThemePalette palette;
  final VoidCallback onTap;

  const _TafsirBookChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? palette.accentGold.withValues(alpha: 0.28)
          : palette.cardBackground,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? palette.deepGold
              : palette.goldBorder.withValues(alpha: 0.36),
          width: selected ? 1.0 : 0.75,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: AppTypography.uiBody(
                fontSize: 11.2,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? palette.deepGold : palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallToolButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final QuranThemePalette palette;
  final VoidCallback? onTap;

  const _SmallToolButton({
    required this.icon,
    required this.tooltip,
    required this.palette,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.softSurface,
        shape: CircleBorder(
          side: BorderSide(
            color: palette.goldBorder.withValues(alpha: 0.38),
            width: 0.75,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(
              icon,
              size: 14.5,
              color: onTap == null
                  ? palette.textSecondary.withValues(alpha: 0.35)
                  : palette.deepGold,
            ),
          ),
        ),
      ),
    );
  }
}
