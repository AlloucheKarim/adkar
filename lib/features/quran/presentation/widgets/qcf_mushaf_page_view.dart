import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../../core/design_system.dart';
import '../../../hifz/data/quran_hafs_metadata.dart';
import '../../data/services/qcf_page_service.dart';
import '../../domain/entities/quran_entities.dart';
import 'quran_theme_palette.dart';
import 'tajweed_text_parser.dart';

/// عارض صفحة المصحف الرسمي بـ 15 سطراً مطابقاً تماماً لمصحف المدينة المنورة
/// عبر خطوط QCF (`code_v2`) المحمّلة ديناميكياً لكل صفحة.
///
/// يضيف مسافة طبيعية واضحة بين كل كلمتين (كما في المصحف الورقي) مع إبقاء
/// جميع التفاعلات: الضغط على أي آية، التظليل الصوتي، العلامات المرجعية،
/// وتلوين أحكام التجويد في الوضعين النهاري والليلي.
class QcfMushafPageView extends StatelessWidget {
  final QcfPageLayout layout;
  final Map<String, QuranVerse> verseByKey;
  final QuranThemePalette palette;
  final Color textColor;
  final bool isOpeningPage;
  final bool isDarkPage;
  final String? selectedVerseKey;
  final String? activeAudioVerseKey;
  final Set<String> bookmarkedKeys;
  final ValueChanged<QuranVerse> onVerseTap;
  final bool hifzTestActive;
  final bool hifzWordByWord;
  final Set<String> revealedVerses;
  final Set<String> revealedWordKeys;
  final Set<String> flaggedVerses;
  final ValueChanged<QuranVerse>? onRevealVerse;
  final void Function(QuranVerse verse, QcfWordGlyph word)? onRevealWord;
  final ValueChanged<QuranVerse>? onToggleFlagVerse;
  final bool renderInlineSurahHeaders;
  final bool showHizbRubMarkers;
  final bool showThumunMarkers;
  final String Function(int chapterId)? surahNameResolver;

  const QcfMushafPageView({
    super.key,
    required this.layout,
    required this.verseByKey,
    required this.palette,
    required this.textColor,
    required this.isOpeningPage,
    this.isDarkPage = false,
    required this.selectedVerseKey,
    required this.activeAudioVerseKey,
    required this.bookmarkedKeys,
    required this.onVerseTap,
    this.hifzTestActive = false,
    this.hifzWordByWord = false,
    this.revealedVerses = const {},
    this.revealedWordKeys = const {},
    this.flaggedVerses = const {},
    this.onRevealVerse,
    this.onRevealWord,
    this.onToggleFlagVerse,
    this.renderInlineSurahHeaders = false,
    this.showHizbRubMarkers = true,
    this.showThumunMarkers = true,
    this.surahNameResolver,
  });

  static final Map<String, ({String label, String detail, int level})>
      _divisionMarkerByVerseKey = _buildDivisionMarkers();

  /// خريطة مرّة واحدة لجميع علامات الأجزاء والأحزاب والأنصاف والأرباع والأثمان
  /// من البيانات الموثّقة في `QuranHafsMetadata` (حزب = 0، نصف = 1، ربع = 2، ثمن = 3).
  static Map<String, ({String label, String detail, int level})>
      _buildDivisionMarkers() {
    final map = <String, ({String label, String detail, int level})>{};

    // 1. 60 حزبًا
    for (var i = 0; i < QuranHafsMetadata.hizbStarts.length; i++) {
      final ref = QuranHafsMetadata.hizbStarts[i];
      final hizbNum = i + 1;
      final surah = QuranHafsMetadata.surahById(ref.chapterId).nameAr;
      map['${ref.chapterId}:${ref.verse}'] = (
        label: 'حزب $hizbNum',
        detail: 'بداية الحزب $hizbNum — سورة $surah: ${ref.verse}',
        level: 0,
      );
    }

    // 2. 240 ربعًا (منها 60 نصف حزب)
    for (var i = 0; i < QuranHafsMetadata.rubStarts.length; i++) {
      final ref = QuranHafsMetadata.rubStarts[i];
      final key = '${ref.chapterId}:${ref.verse}';
      if (map.containsKey(key)) continue;
      final hizbNum = (i ~/ 4) + 1;
      final qInHizb = i % 4;
      final surah = QuranHafsMetadata.surahById(ref.chapterId).nameAr;
      if (qInHizb == 2) {
        map[key] = (
          label: 'نصف حزب',
          detail: 'نصف الحزب $hizbNum — سورة $surah: ${ref.verse}',
          level: 1,
        );
      } else {
        final label = qInHizb == 1 ? 'ربع' : '¾ حزب';
        final detail = qInHizb == 1
            ? 'ربع الحزب $hizbNum — سورة $surah: ${ref.verse}'
            : 'ثلاثة أرباع الحزب $hizbNum — سورة $surah: ${ref.verse}';
        map[key] = (label: label, detail: detail, level: 2);
      }
    }

    // 3. 480 ثمنًا (نُظهر الثمن الإضافي فقط عند عدم تطابقه مع حزب أو نصف أو ربع)
    for (var i = 0; i < QuranHafsMetadata.thumunStarts.length; i++) {
      final ref = QuranHafsMetadata.thumunStarts[i];
      final key = '${ref.chapterId}:${ref.verse}';
      if (map.containsKey(key)) continue;
      final hizbNum = (i ~/ 8) + 1;
      final tInHizb = (i % 8) + 1;
      final surah = QuranHafsMetadata.surahById(ref.chapterId).nameAr;
      map[key] = (
        label: 'ثمن',
        detail: 'الثمن $tInHizb من الحزب $hizbNum (تقسيم مثمّن) — سورة $surah: ${ref.verse}',
        level: 3,
      );
    }

    return map;
  }

  ({String label, String detail, int level})? _markerForWord(
    QcfWordGlyph word,
  ) {
    if (isOpeningPage || word.isEnd || word.position > 1) return null;
    if (!showHizbRubMarkers && !showThumunMarkers) return null;
    final m = _divisionMarkerByVerseKey[word.verseKey];
    if (m == null) return null;
    if (m.level <= 2 && !showHizbRubMarkers) return null;
    if (m.level == 3 && !showThumunMarkers) return null;
    return m;
  }

  /// لون ذهبي غني ومقروء يتكيّف مع خلفية الصفحة نفسه (فاتح/داكن) وليس فقط مع ثيم التطبيق:
  /// على الصفحة الكريمية/البيضاء نستخدم برونزيًا ذهبيًا داكنًا لوضوح أرقام الآيات والعلامات.
  Color get _pageGold =>
      isDarkPage ? palette.deepGold : const Color(0xFF7A5826);

  Widget _buildLineMarkerTag({
    required BuildContext context,
    required ({String label, String detail, int level}) marker,
  }) {
    final bgColor = switch (marker.level) {
      0 => isDarkPage
          ? const Color(0xFF4B3721)
          : const Color(0xFFFAF0DC),
      1 => isDarkPage
          ? const Color(0xFF4A2B35)
          : const Color(0xFFFBE7EE),
      2 => isDarkPage
          ? const Color(0xFF392B25)
          : const Color(0xFFF8F1E7),
      _ => isDarkPage
          ? const Color(0xFF2D2527)
          : const Color(0xFFF4EFEA),
    };
    final borderColor = switch (marker.level) {
      0 => _pageGold,
      1 => isDarkPage ? const Color(0xFFE8B4C4) : const Color(0xFF9C4E63),
      2 => _pageGold.withValues(alpha: 0.78),
      _ => _pageGold.withValues(alpha: 0.55),
    };
    final fgColor = switch (marker.level) {
      0 => _pageGold,
      1 => isDarkPage ? const Color(0xFFF2CAD7) : const Color(0xFF7C3B4E),
      2 => _pageGold,
      _ => isDarkPage ? palette.textSecondary : const Color(0xFF5D463E),
    };

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 2),
              content: Text(marker.detail, textDirection: TextDirection.rtl),
            ),
          );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor, width: 0.7),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDarkPage ? 0.25 : 0.08),
              blurRadius: 3,
            ),
          ],
        ),
        child: Text(
          marker.label,
          textDirection: TextDirection.rtl,
          style: AppTypography.uiBody(
            fontSize: 8.2,
            fontWeight: FontWeight.w700,
            color: fgColor,
          ).copyWith(height: 1.05),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lines = layout.lines;
    if (lines.isEmpty) return const SizedBox.shrink();

    // خريطة الأسطر الحقيقية (1..15) كما في مصحف المدينة المنورة تماماً.
    final lineByNumber = <int, QcfMushafLine>{
      for (final l in lines) l.lineNumber: l,
    };

    // مواضع بداية كل سورة داخل الصفحة (رأس السورة + البسملة في موضعهما الرسمي الدقيق).
    final bannerAtSlot = <int, int>{}; // slotNumber -> chapterId
    final bismillahAtSlot = <int, int>{}; // slotNumber -> chapterId
    if (renderInlineSurahHeaders && !isOpeningPage) {
      final seenHeaders = <int>{};
      for (final line in lines) {
        for (final w in line.words) {
          final parts = w.verseKey.split(':');
          if (parts.length != 2) continue;
          final chId = int.tryParse(parts[0]);
          final verseNum = int.tryParse(parts[1]);
          if (chId != null &&
              verseNum == 1 &&
              !seenHeaders.contains(chId)) {
            seenHeaders.add(chId);
            final ln = line.lineNumber;
            if (chId == 9) {
              // سورة التوبة بدون بسملة: إطار السورة في السطر السابق مباشرةً.
              if (ln - 1 >= 1 && !lineByNumber.containsKey(ln - 1)) {
                bannerAtSlot[ln - 1] = chId;
              }
            } else if (chId != 1) {
              if (ln - 2 >= 1 &&
                  !lineByNumber.containsKey(ln - 2) &&
                  !lineByNumber.containsKey(ln - 1)) {
                bannerAtSlot[ln - 2] = chId;
                bismillahAtSlot[ln - 1] = chId;
              } else if (ln == 2 && !lineByNumber.containsKey(1)) {
                // في مصحف المدينة حين يقع إطار السورة في السطر 15 من الصفحة السابقة،
                // توضَع البسملة في السطر 1 من هذه الصفحة.
                bismillahAtSlot[1] = chId;
              } else if (ln - 1 >= 1 && !lineByNumber.containsKey(ln - 1)) {
                bannerAtSlot[ln - 1] = chId;
              }
            }
            break;
          }
        }
      }
      // حين تنتهي سورة في السطر 14 ويبقى السطر 15 فارغاً (مثل ص 584 قبل سورة عبس)،
      // نضع إطار السورة التالية في السطر 15 كما في مصحف المدينة الورقي تماماً.
      final lastLine = lineByNumber[14];
      if (lastLine != null &&
          !lineByNumber.containsKey(15) &&
          !bannerAtSlot.containsKey(15) &&
          _isLastLineOfSurah(lines, lines.indexOf(lastLine))) {
        final lastChId = int.tryParse(lastLine.words.last.verseKey.split(':').first);
        if (lastChId != null && lastChId >= 1 && lastChId < 114) {
          bannerAtSlot[15] = lastChId + 1;
        }
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;

        if (isOpeningPage) {
          final baseFontSize =
              (maxHeight / (lines.length * 1.68)).clamp(20.0, 36.0);
          final gap = (baseFontSize * 0.14).clamp(2.5, 5.5);
          final uniformFontSize = _fitUniformFontSize(
            lines: lines,
            initialFontSize: baseFontSize,
            minWordGap: gap,
            maxWidth: maxWidth,
          );
          final fittedGap = (uniformFontSize * 0.14).clamp(2.0, 5.5);
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < lines.length; i++)
                  _buildLineWidget(
                    context: context,
                    line: lines[i],
                    fontSize: uniformFontSize,
                    minWordGap: fittedGap,
                    centeredWordGap: fittedGap,
                    maxWidth: maxWidth,
                    isLastLineOfSurah: true,
                  ),
              ],
            ),
          );
        }

        // شبكة صارمة من 15 سطراً متساوية الارتفاع كما في المصحف الورقي تماماً.
        const totalSlots = 15;
        final slotHeight = maxHeight / totalSlots;
        final isFallbackUthmanic = !layout.usesQcfFont;
        final initialFontSize =
            (slotHeight / (isFallbackUthmanic ? 1.28 : 1.35))
                .clamp(14.5, 31.0);
        final initialMinGap =
            (initialFontSize * (isFallbackUthmanic ? 0.065 : 0.055))
                .clamp(1.0, 2.8);

        // نحسب حجم خطٍّ موحّد لكامل الصفحة مع أولوية امتلاء العرض ومنع أي تجاوز.
        final uniformFontSize = _fitUniformFontSize(
          lines: lines,
          initialFontSize: initialFontSize,
          minWordGap: initialMinGap,
          maxWidth: maxWidth,
        );
        final minWordGap =
            (uniformFontSize * (isFallbackUthmanic ? 0.06 : 0.055))
                .clamp(1.0, 2.6);
        final centeredWordGap = (uniformFontSize * 0.09).clamp(1.6, 3.4);
        final bannerHeight = (slotHeight * 0.88).clamp(24.0, 38.0);

        final slots = <Widget>[];
        for (var slot = 1; slot <= totalSlots; slot++) {
          final line = lineByNumber[slot];
          final bannerCh = bannerAtSlot[slot];
          final bismCh = bismillahAtSlot[slot];

          if (line != null) {
            final lineIdx = lines.indexOf(line);
            slots.add(
              SizedBox(
                height: slotHeight,
                child: Align(
                  alignment: Alignment.center,
                  child: _buildLineWidget(
                    context: context,
                    line: line,
                    fontSize: uniformFontSize,
                    minWordGap: minWordGap,
                    centeredWordGap: centeredWordGap,
                    maxWidth: maxWidth,
                    isLastLineOfSurah: _isLastLineOfSurah(lines, lineIdx),
                  ),
                ),
              ),
            );
          } else if (bannerCh != null) {
            final meta = QuranHafsMetadata.surahById(bannerCh);
            final surahName = surahNameResolver?.call(bannerCh) ?? meta.nameAr;
            slots.add(
              SizedBox(
                height: slotHeight,
                child: Align(
                  alignment: Alignment.center,
                  child: surahName.isEmpty
                      ? const SizedBox.shrink()
                      : _InlineMushafSurahBanner(
                          chapterId: bannerCh,
                          versesCount: meta.versesCount,
                          surahName: surahName,
                          height: bannerHeight,
                          palette: palette,
                          textColor: textColor,
                          isDarkPage: isDarkPage,
                        ),
                ),
              ),
            );
          } else if (bismCh != null) {
            slots.add(
              SizedBox(
                height: slotHeight,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.uthmanicHafs(
                        fontSize: (uniformFontSize * 0.98).clamp(15.0, 24.0),
                        color: _pageGold,
                      ).copyWith(height: 1.05),
                    ),
                  ),
                ),
              ),
            );
          } else {
            slots.add(SizedBox(height: slotHeight));
          }
        }

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: slots,
          ),
        );
      },
    );
  }

  /// يحسب أكبر حجم خط موحّد يجعل جميع أسطر الصفحة تتّسع داخل `maxWidth`
  /// دون الحاجة لتصغير سطر واحد دون غيره.
  double _fitUniformFontSize({
    required List<QcfMushafLine> lines,
    required double initialFontSize,
    required double minWordGap,
    required double maxWidth,
  }) {
    var fontSize = initialFontSize;
    for (var pass = 0; pass < 5; pass++) {
      var widest = 0.0;
      for (final line in lines) {
        final w = _measureNaturalLineWidth(line, fontSize, minWordGap);
        if (w > widest) widest = w;
      }
      if (widest <= maxWidth * 0.955 || widest <= 0) break;
      final ratio = (maxWidth * 0.945) / widest;
      fontSize = (fontSize * ratio).clamp(11.0, initialFontSize);
    }
    return fontSize;
  }

  /// يتحقّق مما إذا كانت هذه السطر يختم سورةً (آخر آية فيها أو يسبقه إطار السورة التالية).
  bool _isLastLineOfSurah(List<QcfMushafLine> lines, int index) {
    final words = lines[index].words;
    if (words.isEmpty) return false;
    final last = words.last;
    if (last.isEnd) {
      final parts = last.verseKey.split(':');
      if (parts.length == 2) {
        final chId = int.tryParse(parts[0]);
        final vNum = int.tryParse(parts[1]);
        if (chId != null && vNum != null) {
          final meta = QuranHafsMetadata.surahById(chId);
          if (vNum >= meta.versesCount) return true;
        }
      }
    }
    if (index + 1 < lines.length) {
      final nextFirst = lines[index + 1].words.firstOrNull;
      final currLastCh = last.verseKey.split(':').first;
      final nextCh = nextFirst?.verseKey.split(':').first;
      if (nextCh != null && nextCh != currLastCh) return true;
    }
    return false;
  }

  static String _toArabicDigits(int value) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return value
        .toString()
        .split('')
        .map((c) => digits[int.tryParse(c) ?? 0])
        .join();
  }

  TextStyle _glyphStyle(double fontSize, {Color? color}) {
    if (!layout.usesQcfFont) {
      return AppTypography.uthmanicHafs(
        fontSize: fontSize,
        color: color ?? textColor,
      ).copyWith(height: 1.25);
    }
    return TextStyle(
      fontFamily: layout.fontFamily,
      fontSize: fontSize,
      color: color ?? textColor,
      height: 1.24,
    );
  }

  double _measureNaturalLineWidth(
    QcfMushafLine line,
    double fontSize,
    double gap,
  ) {
    var total = 0.0;
    final painter = TextPainter(textDirection: TextDirection.rtl);
    for (var i = 0; i < line.words.length; i++) {
      final w = line.words[i];
      if (!layout.usesQcfFont) {
        if (w.isEnd) {
          final vNum = int.tryParse(w.verseKey.split(':').last) ?? 0;
          painter.text = TextSpan(
            text: _toArabicDigits(vNum),
            style: _glyphStyle(fontSize * 0.96),
          );
        } else {
          final plain = TajweedTextParser.stripTajweedTags(
            w.tajweedText ?? '',
          );
          painter.text = TextSpan(
            text: plain,
            style: _glyphStyle(fontSize),
          );
        }
      } else {
        painter.text = TextSpan(
          text: w.codeV2,
          style: _glyphStyle(fontSize),
        );
      }
      painter.layout();
      total += painter.width;
      if (i < line.words.length - 1) total += gap;
    }
    return total;
  }

  Widget _buildLineWidget({
    required BuildContext context,
    required QcfMushafLine line,
    required double fontSize,
    required double minWordGap,
    required double centeredWordGap,
    required double maxWidth,
    required bool isLastLineOfSurah,
  }) {
    final wordWidgets = <Widget>[];
    final words = line.words;

    final centeredWidth =
        _measureNaturalLineWidth(line, fontSize, centeredWordGap);
    // كما في المصحف الورقي: نملأ السطر من الحافة إلى الحافة، ولا نُمرّكز
    // إلا الأسطر القصيرة جداً التي تختم السورة أو صفحات الفاتحة/البقرة.
    final shouldCenter = isOpeningPage ||
        words.length < 4 ||
        (isLastLineOfSurah && centeredWidth < maxWidth * 0.72);
    final gapToUse = shouldCenter ? centeredWordGap : minWordGap;

    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      final verse = verseByKey[word.verseKey];
      final isHighlighted = selectedVerseKey == word.verseKey ||
          activeAudioVerseKey == word.verseKey;
      final isBookmarked = word.isEnd && bookmarkedKeys.contains(word.verseKey);
      final isFlagged = flaggedVerses.contains(word.verseKey);
      final wordKey = '${word.verseKey}#${word.position}';
      final isVerseRevealed = revealedVerses.contains(word.verseKey);
      final isHidden = hifzTestActive &&
          !word.isEnd &&
          !isVerseRevealed &&
          (!hifzWordByWord || !revealedWordKeys.contains(wordKey));

      final wordColor = word.isEnd
          ? (isFlagged ? Colors.redAccent : _pageGold)
          : textColor;

      Widget glyph;
      if (!layout.usesQcfFont) {
        if (word.isEnd) {
          final vNum = int.tryParse(word.verseKey.split(':').last) ?? 0;
          glyph = Text(
            _toArabicDigits(vNum),
            maxLines: 1,
            softWrap: false,
            textDirection: TextDirection.rtl,
            style: _glyphStyle(fontSize * 0.96, color: wordColor),
          );
        } else {
          final rawTajweed = word.tajweedText ?? '';
          final spans = TajweedTextParser.buildSpans(
            rawTajweed,
            baseStyle: _glyphStyle(fontSize, color: textColor),
            isNightMode: isDarkPage,
          );
          glyph = Text.rich(
            TextSpan(children: spans),
            maxLines: 1,
            softWrap: false,
            textDirection: TextDirection.rtl,
          );
        }
      } else {
        glyph = Text(
          word.codeV2,
          maxLines: 1,
          softWrap: false,
          textDirection: TextDirection.rtl,
          style: _glyphStyle(fontSize, color: wordColor),
        );
      }

      if (isHidden) {
        // نحفظ العرض والارتفاع الحقيقيين للغليف مع قناع ناعم ثابت حتى لا تتحرك الأسطر عند الكشف.
        glyph = Container(
          decoration: BoxDecoration(
            color: isDarkPage
                ? palette.cardBackground.withValues(alpha: 0.92)
                : palette.roseWash.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isFlagged
                  ? Colors.redAccent.withValues(alpha: 0.7)
                  : palette.goldBorder.withValues(alpha: 0.45),
              width: 0.9,
            ),
          ),
          child: Opacity(opacity: 0.0, child: glyph),
        );
      } else if (isHighlighted || isBookmarked || isFlagged) {
        glyph = DecoratedBox(
          decoration: BoxDecoration(
            color: isFlagged
                ? Colors.redAccent.withValues(alpha: isDarkPage ? 0.22 : 0.14)
                : (isHighlighted
                    ? palette.accentGold.withValues(alpha: 0.30)
                    : palette.accentGold.withValues(alpha: 0.16)),
            borderRadius: BorderRadius.circular(4),
            border: isFlagged && word.isEnd
                ? Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.75),
                    width: 1.0,
                  )
                : null,
          ),
          child: glyph,
        );
      }

      final wordMarker = _markerForWord(word);
      if (wordMarker != null) {
        glyph = Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            glyph,
            Positioned(
              top: -9,
              child: _buildLineMarkerTag(
                context: context,
                marker: wordMarker,
              ),
            ),
          ],
        );
      }

      // للأسطر الممركزة نضيف فجوة بين الكلمات؛ وللأسطر الممتدة يتولّى `_JustifiedArabicLine`
      // توزيع الفراغ الفعلي بدقة ومنع أي تجاوز (overflow) في كامل المصحف.
      final horizontalGap =
          (!shouldCenter || i == words.length - 1) ? 0.0 : gapToUse;
      Widget item = horizontalGap > 0
          ? Padding(
              padding: EdgeInsetsDirectional.only(end: horizontalGap),
              child: glyph,
            )
          : glyph;

      if (verse != null) {
        item = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (hifzTestActive) {
              if (hifzWordByWord && !word.isEnd && !isVerseRevealed) {
                onRevealWord?.call(verse, word);
                return;
              }
              if (word.isEnd || isHidden) {
                onRevealVerse?.call(verse);
                return;
              }
            }
            onVerseTap(verse);
          },
          onLongPress: hifzTestActive && onToggleFlagVerse != null
              ? () => onToggleFlagVerse!(verse)
              : null,
          child: item,
        );
      }

      wordWidgets.add(item);
    }

    if (isOpeningPage) {
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: wordWidgets,
          ),
        ),
      );
    }

    // في الصفحات القياسية (3..604): يوزّع `_JustifiedArabicLine` الكلمات فعلياً من الحافة
    // إلى الحافة اعتماداً على القياس الحقيقي لكل كلمة، وإن ضاقت المساحة يصغّر السطر بسلاسة
    // دون أي شريط تجاوز أصفر (overflow) في أي صفحة من صفحات المصحف الـ 604.
    if (shouldCenter) {
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: wordWidgets,
          ),
        ),
      );
    }
    return SizedBox(
      width: maxWidth,
      child: _JustifiedArabicLine(
        minGap: minWordGap,
        children: wordWidgets,
      ),
    );
  }
}

class _JustifiedLineParentData extends ContainerBoxParentData<RenderBox> {}

/// تخطيط مخصّص لسطر المصحف العربي (RTL):
/// - يوزّع الفراغ المتبقي بالتساوي بين الكلمات من الحافة اليمنى إلى اليسرى.
/// - إن تجاوز العرض الحقيقي للكلمات عرض السطر (ولو بنصف بكسل في الويب أو الخطوط)،
///   يُصغّر السطر بالكامل بسلاسة وبنسبة متوازنة دون أي overflow ودون قصّ أي حرف.
class _JustifiedArabicLine extends MultiChildRenderObjectWidget {
  final double minGap;

  const _JustifiedArabicLine({
    required this.minGap,
    required super.children,
  });

  @override
  _RenderJustifiedArabicLine createRenderObject(BuildContext context) =>
      _RenderJustifiedArabicLine(minGap: minGap);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderJustifiedArabicLine renderObject,
  ) {
    renderObject.minGap = minGap;
  }
}

class _RenderJustifiedArabicLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _JustifiedLineParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _JustifiedLineParentData> {
  _RenderJustifiedArabicLine({required double minGap}) : _minGap = minGap;

  double _minGap;
  double get minGap => _minGap;
  set minGap(double value) {
    if (_minGap == value) return;
    _minGap = value;
    markNeedsLayout();
  }

  double _scale = 1.0;
  double _offsetY = 0.0;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _JustifiedLineParentData) {
      child.parentData = _JustifiedLineParentData();
    }
  }

  @override
  void performLayout() {
    final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 0.0;
    final childConstraints = const BoxConstraints();

    var totalWordsW = 0.0;
    var maxH = 0.0;
    var count = 0;

    var child = firstChild;
    while (child != null) {
      child.layout(childConstraints, parentUsesSize: true);
      totalWordsW += child.size.width;
      if (child.size.height > maxH) maxH = child.size.height;
      count++;
      child = (child.parentData! as _JustifiedLineParentData).nextSibling;
    }

    if (count == 0) {
      _scale = 1.0;
      _offsetY = 0.0;
      size = constraints.constrain(Size.zero);
      return;
    }

    final gapsCount = count > 1 ? count - 1 : 0;
    final minTotalW = totalWordsW + _minGap * gapsCount;
    final freeSpace = maxW - totalWordsW;

    if (maxW > 0 && minTotalW > maxW) {
      // تجاوز طبيعي طفيف: نُصغّر السطر بدقة ليملأ كامل العرض دون أي overflow.
      _scale = maxW / minTotalW;
      _offsetY = (maxH - maxH * _scale) * 0.5;
      var cursorX = minTotalW;
      child = firstChild;
      while (child != null) {
        final pd = child.parentData! as _JustifiedLineParentData;
        cursorX -= child.size.width;
        pd.offset = Offset(cursorX, (maxH - child.size.height) * 0.5);
        cursorX -= _minGap;
        child = pd.nextSibling;
      }
    } else {
      // توزيع عادل من اليمين إلى اليسار على كامل عرض السطر.
      _scale = 1.0;
      _offsetY = 0.0;
      final gap = gapsCount > 0 ? math.max(_minGap, freeSpace / gapsCount) : 0.0;
      var cursorX = count == 1 ? (maxW + totalWordsW) * 0.5 : maxW;
      child = firstChild;
      while (child != null) {
        final pd = child.parentData! as _JustifiedLineParentData;
        cursorX -= child.size.width;
        pd.offset = Offset(cursorX, (maxH - child.size.height) * 0.5);
        cursorX -= gap;
        child = pd.nextSibling;
      }
    }

    size = constraints.constrain(Size(maxW, maxH));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale >= 0.9999) {
      defaultPaint(context, offset);
      return;
    }
    final transform = Matrix4.identity()
      ..translateByDouble(0.0, _offsetY, 0.0, 1.0)
      ..scaleByDouble(_scale, _scale, 1.0, 1.0);
    context.pushTransform(
      needsCompositing,
      offset,
      transform,
      defaultPaint,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_scale >= 0.9999) {
      return defaultHitTestChildren(result, position: position);
    }
    final local = Offset(position.dx / _scale, (position.dy - _offsetY) / _scale);
    return defaultHitTestChildren(result, position: local);
  }
}

class _InlineMushafSurahBanner extends StatelessWidget {
  final int chapterId;
  final int versesCount;
  final String surahName;
  final double height;
  final QuranThemePalette palette;
  final Color textColor;
  final bool isDarkPage;

  const _InlineMushafSurahBanner({
    required this.chapterId,
    required this.versesCount,
    required this.surahName,
    required this.height,
    required this.palette,
    required this.textColor,
    required this.isDarkPage,
  });

  @override
  Widget build(BuildContext context) {
    final pageGold = isDarkPage ? palette.deepGold : const Color(0xFF7A5826);
    final borderColor = pageGold.withValues(alpha: isDarkPage ? 0.72 : 0.78);
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.blushRose.withValues(alpha: isDarkPage ? 0.24 : 0.34),
            palette.accentGold.withValues(alpha: isDarkPage ? 0.24 : 0.28),
            palette.blushRose.withValues(alpha: isDarkPage ? 0.24 : 0.34),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: 1.0,
        ),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          _BannerMetaBadge(
            label: 'ترتيبها',
            value: '$chapterId',
            accentColor: pageGold,
            textColor: textColor,
            borderColor: borderColor,
            isDarkPage: isDarkPage,
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.auto_awesome,
            size: 12,
            color: pageGold.withValues(alpha: 0.88),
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
                    fontSize: 21,
                    color: textColor,
                  ).copyWith(height: 1.15),
                ),
              ),
            ),
          ),
          Icon(
            Icons.auto_awesome,
            size: 12,
            color: pageGold.withValues(alpha: 0.88),
          ),
          const SizedBox(width: 6),
          _BannerMetaBadge(
            label: 'آياتها',
            value: '$versesCount',
            accentColor: pageGold,
            textColor: textColor,
            borderColor: borderColor,
            isDarkPage: isDarkPage,
          ),
        ],
      ),
    );
  }
}

class _BannerMetaBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;
  final Color textColor;
  final Color borderColor;
  final bool isDarkPage;

  const _BannerMetaBadge({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.textColor,
    required this.borderColor,
    required this.isDarkPage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.rtl,
          children: [
            Text(
              label,
              style: AppTypography.uiBody(
                fontSize: 8.5,
                fontWeight: FontWeight.w600,
                color: accentColor,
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
      ),
    );
  }
}
