import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../data/quranenc_tafsir_service.dart';

/// لوحة التفسير النظيفة والمرتّبة:
/// 4 أزرار لغات قصيرة واضحة في سطر واحد: العربية | الفرنسية | الإنجليزية | الروسية.
class QuranTafsirSheet extends ConsumerWidget {
  final QuranVerse verse;
  final String chapterNameArabic;

  const QuranTafsirSheet({
    super.key,
    required this.verse,
    required this.chapterNameArabic,
  });

  static const List<({String code, String label})> _primaryLangs = [
    (code: 'arabic', label: 'العربية'),
    (code: 'french', label: 'الفرنسية'),
    (code: 'english', label: 'الإنجليزية'),
    (code: 'russian', label: 'الروسية'),
  ];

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

  String _langAr(String? raw) {
    final l = (raw ?? '').toLowerCase();
    if (l.contains('english') || l == 'en') return 'الإنجليزية';
    if (l.contains('french') || l.contains('français') || l == 'fr') {
      return 'الفرنسية';
    }
    if (l.contains('russian') || l == 'ru') return 'الروسية';
    if (l.contains('arabic') || l == 'ar') return 'العربية';
    if (l.contains('urdu') || l == 'ur') return 'الأردية';
    if (l.contains('kurdish') || l == 'ku') return 'الكردية';
    if (l.contains('bengali') || l == 'bn') return 'البنغالية';
    if (l.contains('persian') || l.contains('farsi') || l == 'fa') {
      return 'الفارسية';
    }
    return raw ?? '';
  }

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

  String _displayBookName(QuranResourceInfo? info) {
    if (info == null) return '';
    if (info.resourceId == QuranEncTafsirService.frenchMokhtasarId) {
      return 'المختصر في التفسير';
    }
    if (info.name.toLowerCase().contains('jalalayn')) {
      return 'تفسير الجلالين';
    }
    return info.name;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(quranReadingSettingsProvider);
    final tafsirsAsync = ref.watch(quranTafsirResourcesProvider);

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        final remote = tafsirsAsync.maybeWhen(
          data: (list) => list,
          orElse: () => const <QuranResourceInfo>[],
        );
        final allOptions = <QuranResourceInfo>[
          QuranEncTafsirService.frenchMokhtasarResource,
          ...remote,
        ];

        // إيجاد أول تفسير لكل لغة من اللغات الأربع الأساسية + بقية اللغات المتاحة في المكتبة
        final byLang = <String, QuranResourceInfo>{};
        final primaryIds = <int>{};
        for (final lang in _primaryLangs) {
          for (final item in allOptions) {
            if (_matchesLang(item, lang.code)) {
              byLang[lang.code] = item;
              primaryIds.add(item.resourceId);
              break;
            }
          }
        }
        final extraOptions = allOptions
            .where((item) => !primaryIds.contains(item.resourceId))
            .toList(growable: false);

        final activeInfo = allOptions.cast<QuranResourceInfo?>().firstWhere(
              (e) => e?.resourceId == settings.selectedTafsirId,
              orElse: () =>
                  byLang['arabic'] ??
                  byLang['french'] ??
                  (allOptions.isNotEmpty ? allOptions.first : null),
            );
        final activeId = activeInfo?.resourceId;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            initialChildSize: 0.70,
            minChildSize: 0.42,
            maxChildSize: 0.94,
            builder: (context, scrollController) {
              return Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                decoration: BoxDecoration(
                  color: palette.sheetBackground,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(26)),
                  border: Border.all(color: palette.goldBorder),
                ),
                child: Column(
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
                    const SizedBox(height: 10),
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
                            'تفسير $chapterNameArabic (${verse.verseKey})',
                            style: AppTypography.header(
                              fontSize: 18,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: palette.textSecondary,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // أزرار اللغات الأساسية (صف أول متوازن) + بقية لغات المكتبة (صف ثانٍ عند توفرها)
                    Row(
                      children: [
                        for (final lang in _primaryLangs)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Builder(
                                builder: (_) {
                                  final target = byLang[lang.code];
                                  final available = target != null;
                                  final isActive = available &&
                                      target.resourceId == activeId;
                                  return _TafsirLangPill(
                                    label: lang.label,
                                    isActive: isActive,
                                    available: available,
                                    palette: palette,
                                    onTap: available
                                        ? () => ref
                                            .read(
                                              quranReadingSettingsProvider
                                                  .notifier,
                                            )
                                            .selectTafsir(target.resourceId)
                                        : null,
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (extraOptions.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      if (extraOptions.length <= 4)
                        Row(
                          children: [
                            for (final item in extraOptions)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: _TafsirLangPill(
                                    label: _langAr(item.languageName),
                                    isActive: item.resourceId == activeId,
                                    available: true,
                                    palette: palette,
                                    onTap: () => ref
                                        .read(
                                          quranReadingSettingsProvider.notifier,
                                        )
                                        .selectTafsir(item.resourceId),
                                  ),
                                ),
                              ),
                          ],
                        )
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final item in extraOptions)
                              _TafsirLangPill(
                                label: _langAr(item.languageName),
                                isActive: item.resourceId == activeId,
                                available: true,
                                palette: palette,
                                onTap: () => ref
                                    .read(
                                      quranReadingSettingsProvider.notifier,
                                    )
                                    .selectTafsir(item.resourceId),
                              ),
                          ],
                        ),
                    ],
                    const SizedBox(height: 14),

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
                          : FutureBuilder<QuranTafsir?>(
                              key: ValueKey(
                                'tafsir_${verse.verseKey}_$activeId',
                              ),
                              future: activeId ==
                                      QuranEncTafsirService.frenchMokhtasarId
                                  ? QuranEncTafsirService.instance
                                      .fetchFrenchMokhtasar(verse.verseKey)
                                  : ref
                                      .read(quranRepositoryProvider)
                                      .getTafsirForVerse(
                                        verse.verseKey,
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
                                      'التفسير غير متوفر للآية ${verse.verseKey} حالياً. تحققي من اتصال الإنترنت.',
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
                                final isArabicScript = isRtl;

                                final bookName = _displayBookName(activeInfo);

                                return ListView(
                                  controller: scrollController,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: palette.cardBackground,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: palette.goldBorder
                                              .withValues(alpha: 0.7),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: palette.accentGold
                                                      .withValues(alpha: 0.20),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Text(
                                                  bookName.isNotEmpty
                                                      ? bookName
                                                      : _langAr(effectiveLang),
                                                  style: AppTypography.uiBody(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: palette.deepGold,
                                                  ),
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                _langAr(
                                                  effectiveLang.isNotEmpty
                                                      ? effectiveLang
                                                      : activeInfo
                                                          ?.languageName,
                                                ),
                                                style: AppTypography.uiBody(
                                                  fontSize: 11.5,
                                                  color: palette.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Directionality(
                                            textDirection: isRtl
                                                ? TextDirection.rtl
                                                : TextDirection.ltr,
                                            child: Text(
                                              tafsir.text,
                                              textAlign: isRtl
                                                  ? TextAlign.right
                                                  : TextAlign.left,
                                              style: isArabicScript
                                                  ? AppTypography.arabic(
                                                      fontSize: 18.5,
                                                      color: palette.textPrimary,
                                                    ).copyWith(height: 1.9)
                                                  : AppTypography.phonetic(
                                                      fontSize: 14.5,
                                                      color: palette.textPrimary,
                                                    ).copyWith(height: 1.65),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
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
    return Material(
      color: isActive ? palette.deepGold : palette.softSurface,
      shape: StadiumBorder(
        side: BorderSide(
          color: isActive ? palette.deepGold : palette.cardBorder,
          width: isActive ? 1.1 : 0.9,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: AppTypography.uiBody(
                fontSize: 12.2,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? const Color(0xFFFFFCF5)
                    : (available
                        ? palette.textPrimary
                        : palette.textSecondary.withValues(alpha: 0.45)),
              ).copyWith(height: 1.2),
            ),
          ),
        ),
      ),
    );
  }
}
