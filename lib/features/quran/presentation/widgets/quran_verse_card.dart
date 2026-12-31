import 'package:flutter/material.dart';

import '../../../../core/design_system.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../domain/entities/quran_entities.dart';
import '../../data/services/warsh_page_service.dart';
import 'quran_theme_palette.dart';
import 'tajweed_text_parser.dart';

class QuranVerseCard extends StatelessWidget {
  final QuranVerse verse;
  final QuranThemePalette palette;
  final QuranReadingSettings settings;
  final bool isBookmarked;
  final bool isActiveAudio;
  final String? inlineTranslationText;
  final String? inlineTranslationSource;
  final bool inlineTranslationLoading;
  final String? inlineTranslationError;
  final List<({String arabic, String trans})>? englishWbwWords;
  final bool loadingEnglishWbw;
  final VoidCallback onBookmark;
  final VoidCallback onSaveProgress;
  final VoidCallback onTafsir;
  final VoidCallback onTranslation;
  final VoidCallback onShare;
  final bool isHifzHidden;
  final VoidCallback? onToggleHifzReveal;

  const QuranVerseCard({
    super.key,
    required this.verse,
    required this.palette,
    required this.settings,
    required this.isBookmarked,
    required this.isActiveAudio,
    this.inlineTranslationText,
    this.inlineTranslationSource,
    this.inlineTranslationLoading = false,
    this.inlineTranslationError,
    this.englishWbwWords,
    this.loadingEnglishWbw = false,
    required this.onBookmark,
    required this.onSaveProgress,
    required this.onTafsir,
    required this.onTranslation,
    required this.onShare,
    this.isHifzHidden = false,
    this.onToggleHifzReveal,
  });

  String _activeLangLabel(QuranTranslationLang lang) {
    return switch (lang) {
      QuranTranslationLang.fr => 'الفرنسية',
      QuranTranslationLang.en => 'الإنجليزية',
      QuranTranslationLang.ru => 'الروسية',
    };
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = (settings.isWarsh
            ? TextStyle(
                fontFamily: WarshPageService.fontFamily,
                fontSize: settings.arabicFontSize,
                color: palette.textPrimary,
              )
            : AppTypography.scheherazade(
                fontSize: settings.arabicFontSize,
                color: palette.textPrimary,
              ))
        .copyWith(height: 1.9);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        color: isActiveAudio
            ? palette.accentGold.withValues(alpha: 0.22)
            : palette.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActiveAudio ? palette.deepGold : palette.cardBorder,
          width: isActiveAudio ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.accentGold.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  verse.verseKey,
                  style: AppTypography.phonetic(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.deepGold,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: palette.deepGold,
                  size: 20,
                ),
                onPressed: onBookmark,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.flag_outlined,
                  color: palette.textSecondary,
                  size: 19,
                ),
                onPressed: onSaveProgress,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.share_outlined,
                  color: palette.textSecondary,
                  size: 19,
                ),
                onPressed: onShare,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (isHifzHidden)
            Material(
              color: palette.roseWash,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onToggleHifzReveal,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: palette.goldBorder.withValues(alpha: 0.72),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 18,
                        color: palette.deepGold,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'آية ${verse.verseNumber} مخفية • اضغطي للكشف',
                        style: AppTypography.uiBody(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: palette.deepGold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (settings.showWordByWord &&
              (settings.wbwLang == QuranWbwLang.en
                  ? (englishWbwWords != null || loadingEnglishWbw)
                  : (verse.words.isNotEmpty ||
                      englishWbwWords != null ||
                      loadingEnglishWbw)))
            if (loadingEnglishWbw)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.deepGold,
                    ),
                  ),
                ),
              )
            else
              Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: (settings.wbwLang == QuranWbwLang.en
                          ? englishWbwWords!
                          : (verse.words.isNotEmpty
                              ? verse.words
                                  .where((w) => !w.isEndMarker)
                                  .map(
                                    (w) => (
                                      arabic: w.textUthmani,
                                      trans: w.translationText ?? '',
                                    ),
                                  )
                              : englishWbwWords!))
                      .map((w) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.cardBorder),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            w.arabic,
                            textDirection: TextDirection.rtl,
                            style: AppTypography.scheherazade(
                              fontSize: settings.arabicFontSize * 0.92,
                              color: palette.textPrimary,
                            ),
                          ),
                          if (w.trans.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                w.trans,
                                textAlign: TextAlign.center,
                                style: AppTypography.phonetic(
                                  fontSize: 11,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(growable: false),
                ),
              )
          else if (settings.showTajweed &&
              verse.textTajweed != null &&
              verse.textTajweed!.isNotEmpty)
            Text.rich(
              TextSpan(
                children: TajweedTextParser.buildSpans(
                  verse.textTajweed!,
                  baseStyle: baseStyle,
                  isNightMode: palette.isNightMode,
                ),
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            )
          else
            Text(
              verse.textUthmani,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: baseStyle,
            ),
          if (!isHifzHidden &&
              settings.showTranslation &&
              (inlineTranslationText != null ||
                  inlineTranslationLoading ||
                  inlineTranslationError != null)) ...[
            const SizedBox(height: 12),
            Divider(color: palette.cardBorder, height: 1),
            const SizedBox(height: 10),
            if (inlineTranslationLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'جارٍ تحميل الترجمة...',
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        color: palette.deepGold,
                      ),
                    ),
                  ],
                ),
              )
            else if (inlineTranslationText != null &&
                inlineTranslationText!.trim().isNotEmpty)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inlineTranslationText!,
                      style: AppTypography.phonetic(
                        fontSize: 14,
                        color: palette.textPrimary,
                      ).copyWith(height: 1.55),
                    ),
                    if (inlineTranslationSource != null &&
                        inlineTranslationSource!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            'المصدر: $inlineTranslationSource',
                            style: AppTypography.uiBody(
                              fontSize: 11,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else if (inlineTranslationError != null)
              Align(
                alignment: Alignment.centerRight,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    inlineTranslationError!,
                    style: AppTypography.uiBody(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onTranslation,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  ),
                  icon: Icon(
                    Icons.translate_rounded,
                    size: 15,
                    color: palette.deepGold,
                  ),
                  label: Text(
                    'الترجمة • ${_activeLangLabel(settings.translationLang)}',
                    style: AppTypography.uiBody(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.deepGold,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: onTafsir,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  ),
                  icon: Icon(
                    Icons.menu_book_outlined,
                    size: 15,
                    color: palette.deepGold,
                  ),
                  label: Text(
                    'التفسير',
                    style: AppTypography.uiBody(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.deepGold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

