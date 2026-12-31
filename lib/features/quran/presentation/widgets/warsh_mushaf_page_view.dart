import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../../hifz/data/quran_hafs_metadata.dart';
import '../../data/services/warsh_page_service.dart';
import '../../data/warsh_divisions_metadata.dart';
import '../../domain/entities/quran_entities.dart';
import 'mushaf_surah_banner.dart';
import 'mushaf_verse_rosette.dart';
import 'quran_theme_palette.dart';

/// عارض صفحة مصحف ورش عن نافع (604 صفحات كاملة) بنفس هوية مصحف حفص:
/// - خط `NotoNaskhWarsh` مكبّر إلى أقصى حدّ متوازن وموحّد على كل أسطر الصفحة
/// - تلوين أحكام التجويد من `warsh-v30-604` (قابل للتفعيل/الإلغاء)
/// - شريط عنوان السورة وعدد آيات ورش الصحيح (يدعم عدة سور في الصفحة الواحدة مثل ص 604)
/// - زخرفة رقم الآية الوردية/الفيروزية/النعناعية المعتمدة
/// - دعم كامل لجميع ميزات حفص: التظليل الصوتي، العلامات، وضع الحفظ (آية/كلمة)، تعليم للمراجعة.
class WarshMushafPageCard extends StatefulWidget {
  final int pageNumber;
  final QuranThemePalette palette;
  final QuranReadingSettings settings;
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
  final void Function(QuranVerse verse, WarshWord word)? onRevealWord;
  final ValueChanged<QuranVerse>? onToggleFlagVerse;

  const WarshMushafPageCard({
    super.key,
    required this.pageNumber,
    required this.palette,
    required this.settings,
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
  });

  @override
  State<WarshMushafPageCard> createState() => _WarshMushafPageCardState();
}

class _WarshMushafPageCardState extends State<WarshMushafPageCard> {
  WarshPage? _page;
  Map<String, QuranVerse> _verseMap = const {};
  int _loadedPageNum = -1;
  String? _error;

  static final Map<String, ({String label, String detail, int level})>
      _divisionMarkerByVerseKey = _buildDivisionMarkers();

  /// خريطة علامات الأجزاء والأحزاب والأنصاف والأرباع الرسمية لرواية ورش
  /// (حزب/جزء = 0، نصف = 1، ربع/¾ = 2) بنفس أسلوب عرض حفص تماماً.
  static Map<String, ({String label, String detail, int level})>
      _buildDivisionMarkers() {
    final map = <String, ({String label, String detail, int level})>{};

    final juzByKey = <String, int>{
      for (var i = 0; i < WarshDivisionsMetadata.juzStarts.length; i++)
        '${WarshDivisionsMetadata.juzStarts[i].surah}:${WarshDivisionsMetadata.juzStarts[i].verse}':
            i + 1,
    };

    for (var i = 0; i < WarshDivisionsMetadata.rubStarts.length; i++) {
      final ref = WarshDivisionsMetadata.rubStarts[i];
      final key = '${ref.surah}:${ref.verse}';
      final hizbNum = (i ~/ 4) + 1;
      final qInHizb = i % 4;
      final surah = QuranHafsMetadata.surahById(ref.surah).nameAr;
      final juzNum = juzByKey[key];

      if (qInHizb == 0) {
        final detail = juzNum != null
            ? 'بداية الجزء $juzNum • الحزب $hizbNum — سورة $surah: ${ref.verse}'
            : 'بداية الحزب $hizbNum — سورة $surah: ${ref.verse}';
        map[key] = (
          label: 'حزب $hizbNum',
          detail: detail,
          level: 0,
        );
      } else if (qInHizb == 2) {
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

    return map;
  }

  ({String label, String detail, int level})? _markerForWord({
    required WarshWord word,
    required bool isOpening,
  }) {
    if (isOpening || word.charType == 'end' || word.position > 1) return null;
    if (!widget.settings.showHizbRubMarkers) return null;
    return _divisionMarkerByVerseKey[word.verseKey];
  }

  Widget _buildLineMarkerTag({
    required BuildContext context,
    required ({String label, String detail, int level}) marker,
    required bool isDarkPage,
  }) {
    final pageGold =
        isDarkPage ? widget.palette.deepGold : const Color(0xFF7A5826);
    final bgColor = switch (marker.level) {
      0 => isDarkPage ? const Color(0xFF4B3721) : const Color(0xFFFAF0DC),
      1 => isDarkPage ? const Color(0xFF4A2B35) : const Color(0xFFFBE7EE),
      _ => isDarkPage ? const Color(0xFF392B25) : const Color(0xFFF8F1E7),
    };
    final borderColor = switch (marker.level) {
      0 => pageGold,
      1 => isDarkPage ? const Color(0xFFE8B4C4) : const Color(0xFF9C4E63),
      _ => pageGold.withValues(alpha: 0.78),
    };
    final fgColor = switch (marker.level) {
      0 => pageGold,
      1 => isDarkPage ? const Color(0xFFF2CAD7) : const Color(0xFF7C3B4E),
      _ => pageGold,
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
  void initState() {
    super.initState();
    _loadCurrentPage();
  }

  @override
  void didUpdateWidget(covariant WarshMushafPageCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber) {
      _loadCurrentPage();
    }
  }

  void _loadCurrentPage() {
    final p = widget.pageNumber.clamp(1, WarshPageService.totalPages);
    if (_loadedPageNum == p && _page != null) return;

    final syncPage = WarshPageService.instance.getCachedPageSync(p);
    if (syncPage != null) {
      final verses = WarshPageService.instance.getCachedPageVersesSync(p) ??
          syncPage.toQuranVerses();
      _page = syncPage;
      _verseMap = {for (final v in verses) v.verseKey: v};
      _loadedPageNum = p;
      _error = null;
      WarshPageService.instance.preloadNeighbors(p);
      return;
    }

    _loadedPageNum = p;
    WarshPageService.instance.loadPage(p).then((loaded) {
      if (!mounted || _loadedPageNum != p) return;
      final verses = WarshPageService.instance.getCachedPageVersesSync(p) ??
          loaded.toQuranVerses();
      setState(() {
        _page = loaded;
        _verseMap = {for (final v in verses) v.verseKey: v};
        _error = null;
      });
      WarshPageService.instance.preloadNeighbors(p);
    }).catchError((Object e) {
      if (!mounted || _loadedPageNum != p) return;
      setState(() {
        _error = 'تعذّر تحميل الصفحة $p من مصحف ورش.';
      });
    });
  }

  /// يحسب أكبر حجم خط موحّد واحد تتّسع به كل أسطر الصفحة عرضاً وارتفاعاً.
  /// للصفحتين الافتتاحيتين (الفاتحة ص 1 والبقرة ص 2)، يحسب الحجم المشترك بينهما
  /// معاً بحيث تكون الصفحتان متناسقتين 100% تماماً مثل الصفحة المزدوجة في المصحف الورقي!
  double _computeUniformFontSize({
    required WarshPage page,
    required bool isOpening,
    required double maxWidth,
    required double maxHeight,
    required double headerHeightUnit,
  }) {
    final pagesToMeasure = <WarshPage>[page];
    if (isOpening) {
      final p1 = WarshPageService.instance.getCachedPageSync(1);
      final p2 = WarshPageService.instance.getCachedPageSync(2);
      if (p1 != null && p2 != null) {
        pagesToMeasure
          ..clear()
          ..add(p1)
          ..add(p2);
      }
    }

    final bismillahText = WarshPageService.instance.bismillahWords
        .map((w) => w.text)
        .join(' ');
    final safeMaxW = (maxWidth - 4.0).clamp(60.0, 2000.0);
    final showTajweed = widget.settings.showTajweed;

    double measureWordWidth(
      TextPainter painter,
      WarshWord w,
      double fontSize,
      double rosetteSize,
    ) {
      if (w.charType == 'end') {
        return rosetteSize + 0.8;
      }
      if (showTajweed && w.tajweed.isNotEmpty) {
        final segments = WarshPageService.segmentWord(
          word: w,
          isDarkPage: false,
        );
        if (segments.length > 1) {
          painter.text = TextSpan(
            style: TextStyle(
              fontFamily: WarshPageService.fontFamily,
              fontSize: fontSize,
              height: 1.22,
            ),
            children: [
              for (final seg in segments) TextSpan(text: seg.text),
            ],
          );
          painter.layout();
          return painter.width + 1.4;
        }
      }
      painter.text = TextSpan(
        text: w.text,
        style: TextStyle(
          fontFamily: WarshPageService.fontFamily,
          fontSize: fontSize,
          height: 1.22,
        ),
      );
      painter.layout();
      return painter.width + 1.1;
    }

    double measureLineWordsWidth(
      WarshLine line,
      double fontSize,
      double rosetteSize,
    ) {
      final painter = TextPainter(
        textDirection: TextDirection.rtl,
        maxLines: 1,
      );
      double total = 0.0;
      for (final w in line.words) {
        total += measureWordWidth(painter, w, fontSize, rosetteSize);
      }
      return total;
    }

    double fitSinglePage(WarshPage targetPage) {
      final textLines =
          targetPage.lines.where((l) => l.lineType == 'text').toList();
      final bismillahCount =
          targetPage.lines.where((l) => l.lineType == 'bismillah').length;
      final headerCount =
          targetPage.lines.where((l) => l.lineType == 'header').length;
      final reservedHeaderH = headerCount * headerHeightUnit;
      final usableH = (maxHeight - reservedHeaderH).clamp(120.0, 2000.0);
      final totalTextLines = textLines.length + bismillahCount;
      if (totalTextLines == 0) return 24.0;

      final maxByHeight =
          (usableH / totalTextLines) * (isOpening ? 0.76 : 0.80);
      final upper = isOpening ? 56.0 : 46.0;
      const lower = 10.0;
      final upperBound = maxByHeight.clamp(lower, upper);

      double maxLineWidthAt(double fontSize) {
        final rosetteSize = isOpening
            ? (fontSize * 0.84).clamp(20.0, 34.0)
            : (fontSize * 0.80).clamp(16.5, 25.0);
        final minWordGap = isOpening ? fontSize * 0.10 : fontSize * 0.055;
        final painter = TextPainter(
          textDirection: TextDirection.rtl,
          maxLines: 1,
        );
        double widest = 0.0;

        if (bismillahCount > 0 && bismillahText.isNotEmpty) {
          painter.text = TextSpan(
            text: bismillahText,
            style: TextStyle(
              fontFamily: WarshPageService.fontFamily,
              fontSize: isOpening ? fontSize : fontSize * 0.96,
            ),
          );
          painter.layout();
          widest = math.max(widest, painter.width + 4.0);
        }

        for (final line in textLines) {
          final gaps =
              line.words.length > 1 ? (line.words.length - 1) * minWordGap : 0.0;
          final lineW =
              measureLineWordsWidth(line, fontSize, rosetteSize) + gaps;
          if (lineW > widest) widest = lineW;
        }
        return widest;
      }

      if (maxLineWidthAt(upperBound) <= safeMaxW) {
        return upperBound;
      }
      var lo = lower;
      var hi = upperBound;
      for (var i = 0; i < 12; i++) {
        final mid = (lo + hi) / 2;
        if (maxLineWidthAt(mid) <= safeMaxW) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      return lo;
    }

    var best = double.infinity;
    for (final p in pagesToMeasure) {
      best = math.min(best, fitSinglePage(p));
    }
    return best.isFinite ? best : 22.0;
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

  @override
  Widget build(BuildContext context) {
    final pageTheme = widget.palette.effectivePageTheme(widget.settings);
    final isDarkPage = widget.palette.isDarkMushafPage(pageTheme);
    final paperColor = widget.palette.mushafPageBackground(pageTheme);
    final baseInk = widget.palette.mushafTextColor(pageTheme);
    final pageGold =
        isDarkPage ? widget.palette.deepGold : const Color(0xFF7A5826);
    final isOpening = widget.pageNumber == 1 || widget.pageNumber == 2;
    final outerColor =
        widget.palette.deepGold.withValues(alpha: isDarkPage ? 0.68 : 0.82);
    final innerColor =
        widget.palette.deepGold.withValues(alpha: isDarkPage ? 0.36 : 0.44);
    final outerInset = isOpening ? 9.0 : 7.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: paperColor,
        borderRadius: BorderRadius.circular(11),
        boxShadow: pageTheme == MushafPageTheme.floral
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDarkPage ? 0.35 : 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: CustomPaint(
        painter: _WarshMushafFramePainter(
          outerColor: outerColor,
          innerColor: innerColor,
          isOpeningPage: isOpening,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            outerInset + 4,
            outerInset + (isOpening ? 5 : 3),
            outerInset + 4,
            outerInset + 2,
          ),
          child: Column(
            children: [
              Expanded(
                child: _error != null
                    ? Center(
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: AppTypography.uiBody(
                            fontSize: 13.5,
                            color: widget.palette.textSecondary,
                          ),
                        ),
                      )
                    : _page == null
                        ? Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: widget.palette.deepGold,
                            ),
                          )
                        : _buildPageContent(
                            page: _page!,
                            isOpening: isOpening,
                            isDarkPage: isDarkPage,
                            baseInk: baseInk,
                          ),
              ),
              const SizedBox(height: 2),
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
                    '﴿${_toArabicDigits(widget.pageNumber)}﴾',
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

  Widget _buildPageContent({
    required WarshPage page,
    required bool isOpening,
    required bool isDarkPage,
    required Color baseInk,
  }) {
    final bismillahText = WarshPageService.instance.bismillahWords
        .map((w) => w.text)
        .join(' ');
    final headerCount = page.lines.where((l) => l.lineType == 'header').length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final headerH = headerCount >= 3
            ? 40.0
            : (headerCount == 2 ? 44.0 : (isOpening ? 52.0 : 46.0));
        final uniformFontSize = _computeUniformFontSize(
          page: page,
          isOpening: isOpening,
          maxWidth: constraints.maxWidth,
          maxHeight: constraints.maxHeight,
          headerHeightUnit: headerH,
        );
        final uniformRosetteSize = isOpening
            ? (uniformFontSize * 0.84).clamp(20.0, 34.0)
            : (uniformFontSize * 0.80).clamp(16.5, 25.0);

        return Column(
          mainAxisAlignment: isOpening
              ? MainAxisAlignment.spaceEvenly
              : MainAxisAlignment.spaceBetween,
          children: [
            for (final line in page.lines)
              if (line.lineType == 'header')
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: headerCount >= 3 ? 1.5 : 2.5,
                  ),
                  child: SizedBox(
                    height: headerH - (headerCount >= 3 ? 3 : 5),
                    child: _buildSurahBanner(
                      surahNumber: line.surahNumber ?? line.chapterId ?? 1,
                      textColor: baseInk,
                      isDarkPage: isDarkPage,
                      compact: headerCount >= 2,
                    ),
                  ),
                )
              else if (line.lineType == 'bismillah')
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        bismillahText,
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: WarshPageService.fontFamily,
                          fontSize:
                              isOpening ? uniformFontSize : uniformFontSize * 0.96,
                          color: baseInk,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _buildTextLineRow(
                          line: line,
                          isOpening: isOpening,
                          maxWidth: constraints.maxWidth,
                          fontSize: uniformFontSize,
                          rosetteSize: uniformRosetteSize,
                          baseInk: baseInk,
                          isDarkPage: isDarkPage,
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }

  Widget _buildSurahBanner({
    required int surahNumber,
    required Color textColor,
    required bool isDarkPage,
    required bool compact,
  }) {
    final warshCount = WarshPageService.instance.ayahCountForSurah(surahNumber);
    return MushafSurahBanner(
      surahNumber: surahNumber,
      versesCount: warshCount,
      palette: widget.palette,
      textColor: textColor,
      isDarkPage: isDarkPage,
      compact: compact,
    );
  }

  Widget _buildTextLineRow({
    required WarshLine line,
    required bool isOpening,
    required double maxWidth,
    required double fontSize,
    required double rosetteSize,
    required Color baseInk,
    required bool isDarkPage,
  }) {
    final highlightColor = widget.palette.accentGold.withValues(alpha: 0.34);

    // في المصحف الورقي: كل أسطر الصفحة القياسية تمتد بالكامل من اليمين إلى اليسار (justify)
    // بينما الصفحات الافتتاحية (ص 1 وص 2) وأسطر الخاتمة القصيرة جداً تُوسَّط برشاقة.
    // نحسب عرض الكلمات بأجزاء التجويد الفعلية لضمان عدم تجاوز عرض السطر أبداً على الويب أو الهاتف.
    final showTajweed = widget.settings.showTajweed;
    final shouldTryJustify = !isOpening && line.words.length >= 4;
    if (shouldTryJustify) {
      final painter = TextPainter(
        textDirection: TextDirection.rtl,
        maxLines: 1,
      );
      double wordsW = 0.0;
      for (final w in line.words) {
        if (w.charType == 'end') {
          wordsW += rosetteSize + 0.8;
        } else if (showTajweed && w.tajweed.isNotEmpty) {
          final segments = WarshPageService.segmentWord(
            word: w,
            isDarkPage: isDarkPage,
          );
          if (segments.length > 1) {
            painter.text = TextSpan(
              style: TextStyle(
                fontFamily: WarshPageService.fontFamily,
                fontSize: fontSize,
                height: 1.22,
              ),
              children: [
                for (final seg in segments) TextSpan(text: seg.text),
              ],
            );
            painter.layout();
            wordsW += painter.width + 1.4;
          } else {
            painter.text = TextSpan(
              text: w.text,
              style: TextStyle(
                fontFamily: WarshPageService.fontFamily,
                fontSize: fontSize,
                height: 1.22,
              ),
            );
            painter.layout();
            wordsW += painter.width + 1.1;
          }
        } else {
          painter.text = TextSpan(
            text: w.text,
            style: TextStyle(
              fontFamily: WarshPageService.fontFamily,
              fontSize: fontSize,
              height: 1.22,
            ),
          );
          painter.layout();
          wordsW += painter.width + 1.1;
        }
      }
      final availableGapTotal = maxWidth - wordsW - 4.0;
      final evenGap = availableGapTotal / (line.words.length - 1);
      final fillsEnough = wordsW >= maxWidth * 0.38;
      if (wordsW <= maxWidth - 4.0 &&
          evenGap >= fontSize * 0.06 &&
          (fillsEnough || line.words.length >= 6) &&
          evenGap <= fontSize * 2.2) {
        // نستخدم mainAxisSize.min + فواصل محسوبة بدلاً من SizedBox ثابت:
        // هكذا تمتد الكلمات من الحافة للحافة تماماً، وفي حال أي فرق subpixel بالويب
        // يتكفّل FittedBox الخارجي بتصغير السطر بسلاسة بدون أي overflow أبداً.
        final children = <Widget>[
          for (var i = 0; i < line.words.length; i++) ...[
            if (i > 0) SizedBox(width: evenGap),
            _buildWordTile(
              word: line.words[i],
              isOpening: isOpening,
              fontSize: fontSize,
              rosetteSize: rosetteSize,
              baseInk: baseInk,
              isDarkPage: isDarkPage,
              highlightColor: highlightColor,
            ),
          ],
        ];
        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          textDirection: TextDirection.rtl,
          children: children,
        );
      }
    }

    final wordGap = isOpening ? fontSize * 0.10 : fontSize * 0.06;
    final children = <Widget>[
      for (var i = 0; i < line.words.length; i++) ...[
        if (i > 0) SizedBox(width: wordGap),
        _buildWordTile(
          word: line.words[i],
          isOpening: isOpening,
          fontSize: fontSize,
          rosetteSize: rosetteSize,
          baseInk: baseInk,
          isDarkPage: isDarkPage,
          highlightColor: highlightColor,
        ),
      ],
    ];

    // الصفحات الافتتاحية وأسطر الخاتمة القصيرة تُوسَّط برشاقة
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      textDirection: TextDirection.rtl,
      children: children,
    );
  }

  Widget _buildWordTile({
    required WarshWord word,
    required bool isOpening,
    required double fontSize,
    required double rosetteSize,
    required Color baseInk,
    required bool isDarkPage,
    required Color highlightColor,
  }) {
    final verseKey = word.verseKey;
    final verseObj = _verseMap[verseKey];
    final isEnd = word.charType == 'end';
    final isHighlighted = widget.selectedVerseKey == verseKey ||
        widget.activeAudioVerseKey == verseKey;
    final isBookmarked = widget.bookmarkedKeys.contains(verseKey);
    final isFlagged = widget.flaggedVerses.contains(verseKey);

    final isVerseHidden =
        widget.hifzTestActive && !widget.revealedVerses.contains(verseKey);
    final wordHifzKey = '$verseKey#${word.position}';
    final isWordHidden = isVerseHidden &&
        !isEnd &&
        (!widget.hifzWordByWord ||
            !widget.revealedWordKeys.contains(wordHifzKey));

    Color? bgColor;
    if (isWordHidden) {
      bgColor = isDarkPage
          ? widget.palette.cardBackground.withValues(alpha: 0.90)
          : widget.palette.roseWash.withValues(alpha: 0.90);
    } else if (isFlagged) {
      bgColor = Colors.redAccent.withValues(alpha: isDarkPage ? 0.22 : 0.14);
    } else if (isHighlighted) {
      bgColor = highlightColor;
    }

    final wordMarker = _markerForWord(word: word, isOpening: isOpening);
    Widget content = GestureDetector(
      onTap: () {
        if (verseObj == null) return;
        if (widget.hifzTestActive) {
          if (isEnd || !widget.hifzWordByWord) {
            widget.onRevealVerse?.call(verseObj);
          } else {
            widget.onRevealWord?.call(verseObj, word);
          }
        } else {
          widget.onVerseTap(verseObj);
        }
      },
      onLongPress: verseObj == null
          ? null
          : () => widget.onToggleFlagVerse?.call(verseObj),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 0.4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(5),
        ),
        child: isEnd
            ? Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  MushafVerseRosetteMarker(
                    digitText: word.text,
                    size: rosetteSize,
                    isDarkPage: isDarkPage,
                  ),
                  if (isBookmarked)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: widget.palette.deepGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              )
            : _buildColoredWord(
                word: word,
                fontSize: fontSize,
                baseInk: isWordHidden ? Colors.transparent : baseInk,
                isDarkPage: isDarkPage,
                showTajweed: widget.settings.showTajweed && !isWordHidden,
              ),
      ),
    );
    if (wordMarker != null) {
      content = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          content,
          Positioned(
            top: -9,
            child: _buildLineMarkerTag(
              context: context,
              marker: wordMarker,
              isDarkPage: isDarkPage,
            ),
          ),
        ],
      );
    }
    return content;
  }

  Widget _buildColoredWord({
    required WarshWord word,
    required double fontSize,
    required Color baseInk,
    required bool isDarkPage,
    required bool showTajweed,
  }) {
    if (!showTajweed || word.tajweed.isEmpty) {
      return Text(
        word.text,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: WarshPageService.fontFamily,
          fontSize: fontSize,
          color: baseInk,
          height: 1.22,
        ),
      );
    }

    final segments = WarshPageService.segmentWord(
      word: word,
      isDarkPage: isDarkPage,
    );

    if (segments.length == 1) {
      return Text(
        segments.first.text,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: WarshPageService.fontFamily,
          fontSize: fontSize,
          color: segments.first.color ?? baseInk,
          height: 1.22,
        ),
      );
    }

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontFamily: WarshPageService.fontFamily,
          fontSize: fontSize,
          color: baseInk,
          height: 1.22,
        ),
        children: [
          for (final seg in segments)
            TextSpan(
              text: seg.text,
              style: seg.color != null ? TextStyle(color: seg.color) : null,
            ),
        ],
      ),
      textDirection: TextDirection.rtl,
    );
  }
}

/// دليل أحكام التجويد المكبّر لرواية ورش على **سطرين ثابتين دائماً** (5 + 4).
class WarshTajweedLegendBar extends StatelessWidget {
  final QuranThemePalette palette;
  final bool isDarkPage;

  const WarshTajweedLegendBar({
    super.key,
    required this.palette,
    required this.isDarkPage,
  });

  @override
  Widget build(BuildContext context) {
    final row1 = WarshPageService.ahkamClasses.sublist(0, 5);
    final row2 = WarshPageService.ahkamClasses.sublist(5);

    Widget buildRow(List<WarshAhkamClass> items) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4.5,
                  ),
                  decoration: BoxDecoration(
                    color: palette.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: palette.goldBorder.withValues(alpha: 0.72),
                      width: 0.9,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: isDarkPage
                              ? items[i].darkColor
                              : items[i].color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        items[i].labelAr,
                        style: AppTypography.uiBody(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 3, 8, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          buildRow(row1),
          const SizedBox(height: 4),
          buildRow(row2),
        ],
      ),
    );
  }
}

/// اسم توافقي للزخرفة الموحّدة لحفص وورش.
typedef WarshVerseRosetteMarker = MushafVerseRosetteMarker;

class _WarshMushafFramePainter extends CustomPainter {
  final Color outerColor;
  final Color innerColor;
  final bool isOpeningPage;

  const _WarshMushafFramePainter({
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
  bool shouldRepaint(covariant _WarshMushafFramePainter oldDelegate) =>
      outerColor != oldDelegate.outerColor ||
      innerColor != oldDelegate.innerColor ||
      isOpeningPage != oldDelegate.isOpeningPage;
}
