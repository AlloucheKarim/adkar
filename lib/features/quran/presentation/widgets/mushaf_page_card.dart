import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/design_system.dart';
import '../../../../core/network/quran_api_client.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../../hifz/data/quran_hafs_metadata.dart';
import '../../data/services/qcf_page_service.dart';
import '../../domain/entities/quran_entities.dart';
import 'qcf_mushaf_page_view.dart';
import 'quran_theme_palette.dart';
import 'tajweed_text_parser.dart';

class MushafPageData {
  final int pageNumber;
  final List<QuranVerse> verses;

  const MushafPageData({required this.pageNumber, required this.verses});
}

/// بطاقة صفحة المصحف الرسمي الكاملة (15 سطراً عبر QCF أو خط بديل عند غياب الاتصال).
class MushafPageCard extends StatefulWidget {
  final QuranChapter chapter;
  final MushafPageData pageData;
  final QuranApiClient apiClient;
  final bool showHeaderAndBismillah;
  final bool showBismillah;
  final QuranThemePalette palette;
  final QuranReadingSettings settings;
  final String? selectedVerseKey;
  final String? activeAudioVerseKey;
  final Set<String> bookmarkedKeys;
  final ValueChanged<QuranVerse> onVerseTap;
  final double availableWidth;
  final double availableHeight;
  final bool hifzTestActive;
  final bool hifzWordByWord;
  final Set<String> revealedVerses;
  final Set<String> revealedWordKeys;
  final Set<String> flaggedVerses;
  final ValueChanged<QuranVerse>? onRevealVerse;
  final void Function(QuranVerse verse, QcfWordGlyph word)? onRevealWord;
  final ValueChanged<QuranVerse>? onToggleFlagVerse;

  const MushafPageCard({
    super.key,
    required this.chapter,
    required this.pageData,
    required this.apiClient,
    required this.showHeaderAndBismillah,
    required this.showBismillah,
    required this.palette,
    required this.settings,
    required this.selectedVerseKey,
    required this.activeAudioVerseKey,
    required this.bookmarkedKeys,
    required this.onVerseTap,
    required this.availableWidth,
    required this.availableHeight,
    this.hifzTestActive = false,
    this.hifzWordByWord = false,
    this.revealedVerses = const {},
    this.revealedWordKeys = const {},
    this.flaggedVerses = const {},
    this.onRevealVerse,
    this.onRevealWord,
    this.onToggleFlagVerse,
  });

  @override
  State<MushafPageCard> createState() => _MushafPageCardState();
}

class _MushafPageCardState extends State<MushafPageCard> {
  final List<TapGestureRecognizer> _recognizers = [];
  String? _fitCacheKey;
  double _cachedFontSize = 22.0;
  double _cachedLineHeight = 1.66;
  double _cachedWordSpacing = 0.0;
  bool _cachedNeedsScroll = false;

  QcfPageLayout? _qcfLayout;
  String? _qcfLoadKey;
  bool _qcfLoading = false;

  bool get _currentIsDarkPage {
    final pageTheme = widget.palette.effectivePageTheme(widget.settings);
    return widget.palette.isDarkMushafPage(pageTheme);
  }

  @override
  void initState() {
    super.initState();
    _scheduleQcfLoad();
  }

  @override
  void didUpdateWidget(covariant MushafPageCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldTheme = oldWidget.palette.effectivePageTheme(oldWidget.settings);
    final oldIsDark = oldWidget.palette.isDarkMushafPage(oldTheme);
    if (oldWidget.pageData.pageNumber != widget.pageData.pageNumber ||
        oldWidget.settings.showTajweed != widget.settings.showTajweed ||
        oldIsDark != _currentIsDarkPage) {
      _scheduleQcfLoad();
    }
  }

  void _scheduleQcfLoad() {
    final pageNumber = widget.pageData.pageNumber;
    final useTajweedFont = widget.settings.showTajweed;
    final isDark = _currentIsDarkPage;
    final key =
        '$pageNumber|${useTajweedFont ? 'v4' : 'v2'}|${useTajweedFont && isDark ? 'd' : 'l'}';
    if (_qcfLoadKey == key) return;
    _qcfLoadKey = key;

    // 1. قراءة متزامنة من الذاكرة: لا يظهر أي خط آخر مطلقًا للصفحات المحمّلة مسبقًا.
    final cached = QcfPageService.instance.getCachedPageSync(
      pageNumber: pageNumber,
      useTajweedFont: useTajweedFont,
      isDark: isDark,
    );
    if (cached != null) {
      _qcfLayout = cached;
      _qcfLoading = false;
      QcfPageService.instance.preloadNeighbors(
        apiClient: widget.apiClient,
        currentPage: pageNumber,
        useTajweedFont: useTajweedFont,
        isDark: isDark,
      );
      return;
    }

    // 2. إن كان الخادم مهيّأً، ننتظر خط QCF الرسمي بهدوء دون عرض خط مختلف مؤقتًا.
    if (!widget.apiClient.isConfigured) {
      _qcfLoading = false;
      return;
    }

    _qcfLoading = true;
    QcfPageService.instance
        .loadPage(
      apiClient: widget.apiClient,
      pageNumber: pageNumber,
      useTajweedFont: useTajweedFont,
      isDark: isDark,
    )
        .then((layout) {
      if (!mounted || _qcfLoadKey != key) return;
      if (layout != null) {
        setState(() {
          _qcfLayout = layout;
          _qcfLoading = false;
        });
        QcfPageService.instance.preloadNeighbors(
          apiClient: widget.apiClient,
          currentPage: pageNumber,
          useTajweedFont: useTajweedFont,
          isDark: isDark,
        );
      } else {
        setState(() {
          _qcfLoading = false;
          if (_qcfLayout != null && _qcfLayout!.pageNumber != pageNumber) {
            _qcfLayout = null;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  String _toArabicDigits(int number) {
    const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = number.toString();
    for (var i = 0; i < western.length; i++) {
      result = result.replaceAll(western[i], arabic[i]);
    }
    return result;
  }

  bool get _isOpeningPage =>
      widget.pageData.pageNumber == 1 || widget.pageData.pageNumber == 2;

  List<InlineSpan> _buildVerseSpans({
    required double fontSize,
    required double lineHeight,
    required double wordSpacing,
    required Color textColor,
    required bool isDarkPage,
    required bool attachRecognizers,
  }) {
    final spans = <InlineSpan>[];
    for (final verse in widget.pageData.verses) {
      TapGestureRecognizer? recognizer;
      if (attachRecognizers) {
        recognizer = TapGestureRecognizer()
          ..onTap = () => widget.onVerseTap(verse);
        _recognizers.add(recognizer);
      }

      final isHighlighted = widget.selectedVerseKey == verse.verseKey ||
          widget.activeAudioVerseKey == verse.verseKey;
      final isBookmarked = widget.bookmarkedKeys.contains(verse.verseKey);
      final isFlagged = widget.flaggedVerses.contains(verse.verseKey);
      final isVerseHidden = widget.hifzTestActive &&
          !widget.revealedVerses.contains(verse.verseKey);

      TapGestureRecognizer? markerRecognizer;
      if (attachRecognizers) {
        markerRecognizer = TapGestureRecognizer()
          ..onTap = () {
            if (widget.hifzTestActive) {
              widget.onRevealVerse?.call(verse);
            } else {
              widget.onVerseTap(verse);
            }
          };
        _recognizers.add(markerRecognizer);
      }

      final baseStyle = AppTypography.scheherazade(
        fontSize: fontSize,
        color: isVerseHidden && !widget.hifzWordByWord
            ? Colors.transparent
            : textColor,
      ).copyWith(
        height: lineHeight,
        wordSpacing: wordSpacing == 0.0 ? null : wordSpacing,
        backgroundColor: isVerseHidden && !widget.hifzWordByWord
            ? (isDarkPage
                ? widget.palette.cardBackground.withValues(alpha: 0.90)
                : widget.palette.roseWash.withValues(alpha: 0.90))
            : (isFlagged
                ? Colors.redAccent.withValues(alpha: isDarkPage ? 0.22 : 0.14)
                : (isHighlighted
                    ? widget.palette.accentGold.withValues(alpha: 0.34)
                    : null)),
      );

      if (isVerseHidden && widget.hifzWordByWord && attachRecognizers) {
        final rawWords = verse.textUthmani
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .toList(growable: false);
        for (var wi = 0; wi < rawWords.length; wi++) {
          final wPos = wi + 1;
          final wKey = '${verse.verseKey}#$wPos';
          final wordRevealed = widget.revealedWordKeys.contains(wKey);
          final wRec = TapGestureRecognizer()
            ..onTap = () {
              if (!wordRevealed) {
                widget.onRevealWord?.call(
                  verse,
                  QcfWordGlyph(
                    verseKey: verse.verseKey,
                    position: wPos,
                    lineNumber: 1,
                    codeV2: rawWords[wi],
                    isEnd: false,
                  ),
                );
              } else {
                widget.onVerseTap(verse);
              }
            };
          _recognizers.add(wRec);
          spans.add(
            TextSpan(
              text: rawWords[wi],
              recognizer: wRec,
              style: AppTypography.scheherazade(
                fontSize: fontSize,
                color: wordRevealed ? textColor : Colors.transparent,
              ).copyWith(
                height: lineHeight,
                wordSpacing: wordSpacing == 0.0 ? null : wordSpacing,
                backgroundColor: wordRevealed
                    ? null
                    : (isDarkPage
                        ? widget.palette.cardBackground.withValues(alpha: 0.90)
                        : widget.palette.roseWash.withValues(alpha: 0.90)),
              ),
            ),
          );
          spans.add(TextSpan(text: ' ', style: baseStyle));
        }
      } else if (isVerseHidden) {
        spans.add(
          TextSpan(
            text: '${verse.textUthmani} ',
            recognizer: markerRecognizer,
            style: baseStyle,
          ),
        );
      } else if (widget.settings.showTajweed &&
          verse.textTajweed != null &&
          verse.textTajweed!.isNotEmpty) {
        spans.addAll(
          TajweedTextParser.buildSpans(
            verse.textTajweed!,
            baseStyle: baseStyle,
            isNightMode: isDarkPage,
            recognizer: recognizer,
          ),
        );
        spans.add(
          TextSpan(text: ' ', style: baseStyle, recognizer: recognizer),
        );
      } else {
        spans.add(
          TextSpan(
            text: '${verse.textUthmani} ',
            recognizer: recognizer,
            style: baseStyle,
          ),
        );
      }

      spans.add(
        TextSpan(
          text:
              '﴿${_toArabicDigits(verse.verseNumber)}﴾${isBookmarked ? '★' : ''} ',
          recognizer: markerRecognizer ?? recognizer,
          style: AppTypography.scheherazade(
            fontSize: fontSize * 0.80,
            color: isFlagged ? Colors.redAccent : widget.palette.deepGold,
            fontWeight: FontWeight.bold,
          ).copyWith(
            height: lineHeight,
            backgroundColor: isHighlighted
                ? widget.palette.accentGold.withValues(alpha: 0.34)
                : null,
          ),
        ),
      );
    }
    return spans;
  }

  ({
    double fontSize,
    double lineHeight,
    double wordSpacing,
    bool needsScroll,
  }) _computeBestFit({
    required double textMaxWidth,
    required double textMaxHeight,
    required double baseLineHeight,
    required Color textColor,
    required bool isDarkPage,
    required TextScaler textScaler,
  }) {
    final key =
        '${widget.pageData.pageNumber}|${widget.pageData.verses.length}|'
        '${textMaxWidth.round()}|${textMaxHeight.round()}|'
        '${widget.settings.showTajweed}|'
        '${widget.showHeaderAndBismillah}|${widget.showBismillah}|'
        '${isDarkPage ? 1 : 0}|${textScaler.scale(10).round()}';
    if (_fitCacheKey == key) {
      return (
        fontSize: _cachedFontSize,
        lineHeight: _cachedLineHeight,
        wordSpacing: _cachedWordSpacing,
        needsScroll: _cachedNeedsScroll,
      );
    }

    const minSize = 11.5;
    final maxSize = _isOpeningPage ? 32.0 : 30.0;
    final align = _isOpeningPage ? TextAlign.center : TextAlign.justify;
    final safeHeight = textMaxHeight * 0.965;

    ({double height, double lastFill, int lines}) measureLayout(
      double size,
      double lh,
      double ws,
    ) {
      final painter = TextPainter(
        text: TextSpan(
          children: _buildVerseSpans(
            fontSize: size,
            lineHeight: lh,
            wordSpacing: ws,
            textColor: textColor,
            isDarkPage: isDarkPage,
            attachRecognizers: false,
          ),
        ),
        textAlign: align,
        textDirection: TextDirection.rtl,
        textScaler: textScaler,
      )..layout(maxWidth: textMaxWidth);
      final metrics = painter.computeLineMetrics();
      final lastFill = metrics.isNotEmpty
          ? (metrics.last.width / textMaxWidth).clamp(0.0, 1.0)
          : 1.0;
      return (height: painter.height, lastFill: lastFill, lines: metrics.length);
    }

    double low = minSize;
    double high = maxSize;
    double best = minSize;
    double bestWordSpacing = 0.0;
    final fitsMin =
        measureLayout(minSize, baseLineHeight, 0.0).height <= safeHeight;

    if (fitsMin) {
      for (var i = 0; i < 9; i++) {
        final mid = (low + high) / 2;
        if (measureLayout(mid, baseLineHeight, 0.0).height <= safeHeight) {
          best = mid;
          low = mid;
        } else {
          high = mid;
        }
      }

      if (!_isOpeningPage) {
        final initial = measureLayout(best, baseLineHeight, 0.0);
        if (initial.lines >= 3 && initial.lastFill < 0.84) {
          var bestScore = initial.lastFill;
          final wsCandidates = [0.0, 0.4, 0.8, 1.2, 1.6, 2.0, 2.4, 2.8];
          final sizeCandidates = [
            best,
            (best - 0.35).clamp(minSize, maxSize),
            (best - 0.7).clamp(minSize, maxSize),
            (best - 1.1).clamp(minSize, maxSize),
          ];
          for (final sz in sizeCandidates) {
            for (final ws in wsCandidates) {
              if (sz == best && ws == 0.0) continue;
              final m = measureLayout(sz, baseLineHeight, ws);
              if (m.height <= safeHeight && m.lastFill > bestScore + 0.01) {
                best = sz;
                bestWordSpacing = ws;
                bestScore = m.lastFill;
                if (bestScore >= 0.90) break;
              }
            }
            if (bestScore >= 0.90) break;
          }
        }
      }
    }

    var finalLineHeight = baseLineHeight;
    if (fitsMin && !_isOpeningPage) {
      final h = measureLayout(best, baseLineHeight, bestWordSpacing).height;
      if (h > 0 && h < textMaxHeight * 0.95) {
        final candidate = (baseLineHeight * (textMaxHeight * 0.965) / h)
            .clamp(baseLineHeight, 2.38);
        if (measureLayout(best, candidate, bestWordSpacing).height <=
            textMaxHeight * 0.99) {
          finalLineHeight = candidate;
        }
      }
    }

    _fitCacheKey = key;
    _cachedFontSize = best;
    _cachedLineHeight = finalLineHeight;
    _cachedWordSpacing = bestWordSpacing;
    _cachedNeedsScroll = !fitsMin;
    return (
      fontSize: best,
      lineHeight: finalLineHeight,
      wordSpacing: bestWordSpacing,
      needsScroll: !fitsMin,
    );
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final pageTheme = widget.palette.effectivePageTheme(widget.settings);
    final isDarkPage = widget.palette.isDarkMushafPage(pageTheme);
    final pageBg = widget.palette.mushafPageBackground(pageTheme);
    final pageGold = isDarkPage
        ? widget.palette.deepGold
        : const Color(0xFF7A5826);
    final textColor = widget.palette.mushafTextColor(pageTheme);
    final baseLineHeight = _isOpeningPage ? 2.02 : 1.66;
    final textAlign = _isOpeningPage ? TextAlign.center : TextAlign.justify;
    final isFullBleed = widget.availableWidth <= 540;

    final outerInset = isFullBleed ? 4.5 : 6.0;
    final innerPadH = _isOpeningPage
        ? (isFullBleed ? 16.0 : 22.0)
        : (isFullBleed ? 11.5 : 16.0);
    final innerPadTop = _isOpeningPage
        ? (isFullBleed ? 14.0 : 16.0)
        : (isFullBleed ? 8.5 : 11.0);
    final innerPadBottom = isFullBleed ? 5.0 : 8.0;

    final headerHeightEstimate = widget.showHeaderAndBismillah
        ? (widget.showBismillah ? 104.0 : 60.0)
        : 0.0;
    final footerHeightEstimate = isFullBleed ? 22.0 : 28.0;

    final innerWidth = (widget.availableWidth - outerInset * 2 - innerPadH * 2)
        .clamp(160.0, double.infinity);
    final textMaxHeight = (widget.availableHeight -
            outerInset * 2 -
            innerPadTop -
            innerPadBottom -
            headerHeightEstimate -
            footerHeightEstimate)
        .clamp(100.0, double.infinity);

    final fit = _computeBestFit(
      textMaxWidth: innerWidth,
      textMaxHeight: textMaxHeight,
      baseLineHeight: baseLineHeight,
      textColor: textColor,
      isDarkPage: isDarkPage,
      textScaler: MediaQuery.textScalerOf(context),
    );

    final spans = _buildVerseSpans(
      fontSize: fit.fontSize,
      lineHeight: fit.lineHeight,
      wordSpacing: fit.wordSpacing,
      textColor: textColor,
      isDarkPage: isDarkPage,
      attachRecognizers: true,
    );

    final verseWidget = Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
    );

    final qcfReady = _qcfLayout != null &&
        _qcfLayout!.pageNumber == widget.pageData.pageNumber &&
        _qcfLayout!.isTajweedFont == widget.settings.showTajweed &&
        (!_qcfLayout!.isTajweedFont || _qcfLayout!.isDark == isDarkPage);
    // على الصفحات القياسية (3..604)، يتولّى عارض QCF رسم إطار كل سورة وبسملتها
    // في موضعهما الحقيقي داخل الصفحة (ضروري لصفحات جزء عمّ متعددة السور مثل ص 604).
    final useInlineQcfHeaders = qcfReady && !_isOpeningPage;

    return Container(
      decoration: BoxDecoration(
        color: pageBg,
        borderRadius: BorderRadius.circular(isFullBleed ? 12 : 10),
        boxShadow: pageTheme == MushafPageTheme.floral
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDarkPage ? 0.35 : 0.08),
                  blurRadius: isFullBleed ? 10 : 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: CustomPaint(
        painter: _MushafFramePainter(
          outerColor: pageGold.withValues(
            alpha: isDarkPage ? 0.72 : 0.78,
          ),
          innerColor: pageGold.withValues(
            alpha: isDarkPage ? 0.45 : 0.50,
          ),
          isOpeningPage: _isOpeningPage,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            outerInset + innerPadH,
            outerInset + innerPadTop,
            outerInset + innerPadH,
            outerInset + innerPadBottom,
          ),
          child: Column(
            children: [
              if (widget.showHeaderAndBismillah && !useInlineQcfHeaders) ...[
                _MushafSurahBanner(
                  chapterId: widget.chapter.id,
                  versesCount: widget.chapter.versesCount,
                  surahName: widget.chapter.nameArabic,
                  palette: widget.palette,
                  textColor: textColor,
                  isDarkPage: isDarkPage,
                ),
                if (widget.showBismillah) ...[
                  const SizedBox(height: 8),
                  Text(
                    'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.scheherazade(
                      fontSize: (fit.fontSize * 0.98).clamp(17.0, 26.0),
                      color: pageGold,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
              ],
              Expanded(
                child: qcfReady
                    ? QcfMushafPageView(
                        layout: _qcfLayout!,
                        verseByKey: {
                          for (final v in widget.pageData.verses) v.verseKey: v,
                        },
                        palette: widget.palette,
                        textColor: textColor,
                        isOpeningPage: _isOpeningPage,
                        isDarkPage: isDarkPage,
                        selectedVerseKey: widget.selectedVerseKey,
                        activeAudioVerseKey: widget.activeAudioVerseKey,
                        bookmarkedKeys: widget.bookmarkedKeys,
                        onVerseTap: widget.onVerseTap,
                        hifzTestActive: widget.hifzTestActive,
                        hifzWordByWord: widget.hifzWordByWord,
                        revealedVerses: widget.revealedVerses,
                        revealedWordKeys: widget.revealedWordKeys,
                        flaggedVerses: widget.flaggedVerses,
                        onRevealVerse: widget.onRevealVerse,
                        onRevealWord: widget.onRevealWord,
                        onToggleFlagVerse: widget.onToggleFlagVerse,
                        renderInlineSurahHeaders: useInlineQcfHeaders,
                        showHizbRubMarkers: widget.settings.showHizbRubMarkers,
                        showThumunMarkers: widget.settings.showThumunMarkers,
                        surahNameResolver: (chId) =>
                            QuranHafsMetadata.surahById(chId).nameAr,
                      )
                    : _qcfLoading
                        ? Center(
                            child: SizedBox(
                              width: 26,
                              height: 26,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: widget.palette.deepGold,
                              ),
                            ),
                          )
                        : (fit.needsScroll
                            ? SingleChildScrollView(
                                child: Center(child: verseWidget),
                              )
                            : Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.center,
                                  child: SizedBox(
                                    width: innerWidth,
                                    child: verseWidget,
                                  ),
                                ),
                              )),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Divider(
                      color: pageGold.withValues(alpha: 0.36),
                      thickness: 0.75,
                      endIndent: 12,
                    ),
                  ),
                  Text(
                    '﴿${_toArabicDigits(widget.pageData.pageNumber)}﴾',
                    style: AppTypography.scheherazade(
                      fontSize: 14.5,
                      color: pageGold,
                      fontWeight: FontWeight.bold,
                    ).copyWith(height: 1.1),
                  ),
                  Expanded(
                    child: Divider(
                      color: pageGold.withValues(alpha: 0.36),
                      thickness: 0.75,
                      indent: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MushafSurahBanner extends StatelessWidget {
  final int chapterId;
  final int versesCount;
  final String surahName;
  final QuranThemePalette palette;
  final Color textColor;
  final bool isDarkPage;

  const _MushafSurahBanner({
    required this.chapterId,
    required this.versesCount,
    required this.surahName,
    required this.palette,
    required this.textColor,
    required this.isDarkPage,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = palette.deepGold.withValues(alpha: isDarkPage ? 0.72 : 0.80);
    Widget badge(String label, String value) => Container(
          constraints: const BoxConstraints(minWidth: 46),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: isDarkPage
                ? Colors.black.withValues(alpha: 0.22)
                : Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: borderColor.withValues(alpha: 0.55),
              width: 0.7,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              Text(
                label,
                style: AppTypography.uiBody(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                  color: palette.deepGold,
                ).copyWith(height: 1.05),
              ),
              const SizedBox(width: 4),
              Text(
                value,
                textDirection: TextDirection.ltr,
                style: AppTypography.uiBody(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ).copyWith(height: 1.05),
              ),
            ],
          ),
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.blushRose.withValues(alpha: isDarkPage ? 0.24 : 0.34),
            palette.accentGold.withValues(alpha: isDarkPage ? 0.24 : 0.28),
            palette.blushRose.withValues(alpha: isDarkPage ? 0.24 : 0.34),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: 1.1,
        ),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          badge('ترتيبها', '$chapterId'),
          const SizedBox(width: 6),
          Icon(
            Icons.auto_awesome,
            size: 13,
            color: palette.deepGold.withValues(alpha: 0.88),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'سُورَةُ $surahName',
                  textAlign: TextAlign.center,
                  style: AppTypography.thuluth(
                    fontSize: 22,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ),
          Icon(
            Icons.auto_awesome,
            size: 13,
            color: palette.deepGold.withValues(alpha: 0.88),
          ),
          const SizedBox(width: 6),
          badge('آياتها', '$versesCount'),
        ],
      ),
    );
  }
}

class _MushafFramePainter extends CustomPainter {
  final Color outerColor;
  final Color innerColor;
  final bool isOpeningPage;

  const _MushafFramePainter({
    required this.outerColor,
    required this.innerColor,
    required this.isOpeningPage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..color = outerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isOpeningPage ? 1.8 : 1.25;
    final innerPaint = Paint()
      ..color = innerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    final outerRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(11),
    );
    canvas.drawRRect(outerRect.deflate(2.0), outerPaint);

    final innerInset = isOpeningPage ? 7.0 : 4.8;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset(innerInset, innerInset) &
            Size(size.width - innerInset * 2, size.height - innerInset * 2),
        const Radius.circular(7),
      ),
      innerPaint,
    );

    final dotPaint = Paint()..color = outerColor;
    final cOffset = innerInset + 0.4;
    final corners = [
      Offset(cOffset, cOffset),
      Offset(size.width - cOffset, cOffset),
      Offset(cOffset, size.height - cOffset),
      Offset(size.width - cOffset, size.height - cOffset),
    ];
    for (final c in corners) {
      final path = Path()
        ..moveTo(c.dx, c.dy - 2.8)
        ..lineTo(c.dx + 2.8, c.dy)
        ..lineTo(c.dx, c.dy + 2.8)
        ..lineTo(c.dx - 2.8, c.dy)
        ..close();
      canvas.drawPath(path, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MushafFramePainter oldDelegate) =>
      outerColor != oldDelegate.outerColor ||
      innerColor != oldDelegate.innerColor ||
      isOpeningPage != oldDelegate.isOpeningPage;
}
