import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../core/design_system.dart';
import '../core/theme_service.dart';

enum _ShareCardStyle { cream, rose, night }

enum _ShareCardFormat { square, story }

/// نافذة معاينة ومشاركة الآيات والأدعية والأذكار كصورة أنيقة بلمسة زهرية فاخرة.
class ShareCardSheet extends StatefulWidget {
  final String text;
  final String? secondaryArabicText;
  final String? translation;
  final String sourceLabel;
  final String badgeLabel;
  final bool isQuranVerse;

  const ShareCardSheet({
    super.key,
    required this.text,
    this.secondaryArabicText,
    this.translation,
    required this.sourceLabel,
    this.badgeLabel = 'ذِكْرٌ وَطُمَأْنِينَةٌ',
    this.isQuranVerse = false,
  });

  static Future<void> show(
    BuildContext context, {
    required String text,
    String? secondaryArabicText,
    String? translation,
    required String sourceLabel,
    String badgeLabel = 'ذِكْرٌ وَطُمَأْنِينَةٌ',
    bool isQuranVerse = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShareCardSheet(
        text: text,
        secondaryArabicText: secondaryArabicText,
        translation: translation,
        sourceLabel: sourceLabel,
        badgeLabel: badgeLabel,
        isQuranVerse: isQuranVerse,
      ),
    );
  }

  @override
  State<ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends State<ShareCardSheet> {
  final GlobalKey _repaintKey = GlobalKey();
  late _ShareCardStyle _style = ThemeService().isNightMode
      ? _ShareCardStyle.night
      : _ShareCardStyle.cream;
  _ShareCardFormat _format = _ShareCardFormat.square;
  late bool _includeTranslation =
      widget.translation != null && widget.translation!.trim().isNotEmpty;
  bool _isExporting = false;

  String _plainTextCaption() {
    final buf = StringBuffer()
      ..writeln(widget.isQuranVerse ? '﴿ ${widget.text} ﴾' : widget.text)
      ..writeln();
    if (widget.secondaryArabicText != null &&
        widget.secondaryArabicText!.trim().isNotEmpty) {
      buf
        ..writeln(widget.secondaryArabicText!.trim())
        ..writeln();
    }
    if (_includeTranslation &&
        widget.translation != null &&
        widget.translation!.trim().isNotEmpty) {
      buf
        ..writeln(widget.translation!.trim())
        ..writeln();
    }
    if (widget.sourceLabel.trim().isNotEmpty) {
      buf.writeln('— ${widget.sourceLabel.trim()}');
    }
    buf.write('أَذْكَارُ الْمُسْلِمَةِ ✨');
    return buf.toString();
  }

  Rect? _shareOrigin() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _shareImage() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      // انتظار إطار واحد لضمان اكتمال الرسم والصور قبل الالتقاط
      await Future<void>.delayed(const Duration(milliseconds: 60));
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('RepaintBoundary unavailable');
      }

      final pixelRatio = kIsWeb ? 2.5 : 3.0;
      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Failed to encode PNG bytes');
      }
      final pngBytes = byteData.buffer.asUint8List();
      final xFile = XFile.fromData(
        pngBytes,
        mimeType: 'image/png',
        name: 'adhkar_elmuslima_${DateTime.now().millisecondsSinceEpoch}.png',
      );

      final origin = _shareOrigin();
      await Share.shareXFiles(
        [xFile],
        text: _plainTextCaption(),
        sharePositionOrigin: origin,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('ShareCard image export fallback to text: $e');
      if (!mounted) return;
      await Share.share(
        _plainTextCaption(),
        sharePositionOrigin: _shareOrigin(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'تَمَّتِ الْمُشَارَكَةُ كَنَصٍّ لِأَنَّ هَذَا الْمُتَصَفِّحَ لَا يَدْعَمُ مُشَارَكَةَ الصُّوَرِ.',
            textDirection: TextDirection.rtl,
            style: AppTypography.uiBody(fontSize: 13, color: Colors.white),
          ),
        ),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _shareTextOnly() async {
    final origin = _shareOrigin();
    await Share.share(_plainTextCaption(), sharePositionOrigin: origin);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isNightUi = ThemeService().isNightMode;
    final sheetBg =
        isNightUi ? const Color(0xFF2B1A19) : const Color(0xFFFFFCF8);
    final primaryColor =
        isNightUi ? const Color(0xFFF5F5DC) : const Color(0xFF5D4037);
    final secondaryColor = isNightUi
        ? const Color(0xFFE6C98A).withValues(alpha: 0.88)
        : const Color(0xFF8D6E63);
    final goldBorder = const Color(0xFFE6C98A).withValues(
      alpha: isNightUi ? 0.55 : 0.70,
    );

    final hasTranslation =
        widget.translation != null && widget.translation!.trim().isNotEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: goldBorder, width: 1.0),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // مقبض السحب
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6C98A).withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'مُعَايَنَةُ بِطَاقَةِ الْمُشَارَكَةِ',
                  style: AppTypography.thuluth(
                    fontSize: 23,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 12),

                // معاينة البطاقة التي سيتم تصديرها كصورة عالية الدقة
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: _format == _ShareCardFormat.square ? 330 : 270,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isNightUi ? 0.35 : 0.14,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: RepaintBoundary(
                          key: _repaintKey,
                          child: _RenderedShareCard(
                            text: widget.text,
                            secondaryArabicText: widget.secondaryArabicText,
                            translation:
                                _includeTranslation ? widget.translation : null,
                            sourceLabel: widget.sourceLabel,
                            badgeLabel: widget.badgeLabel,
                            isQuranVerse: widget.isQuranVerse,
                            style: _style,
                            format: _format,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // اختيار تصميم البطاقة
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _StyleChip(
                      label: 'كْرِيمٌ وَوُرُودٌ',
                      swatch: const Color(0xFFFAF2E4),
                      selected: _style == _ShareCardStyle.cream,
                      isNightUi: isNightUi,
                      onTap: () => setState(() => _style = _ShareCardStyle.cream),
                    ),
                    _StyleChip(
                      label: 'وَرْدِيٌّ هَادِئٌ',
                      swatch: const Color(0xFFF4D5E0),
                      selected: _style == _ShareCardStyle.rose,
                      isNightUi: isNightUi,
                      onTap: () => setState(() => _style = _ShareCardStyle.rose),
                    ),
                    _StyleChip(
                      label: 'لَيْلٌ وَذَهَبٌ',
                      swatch: const Color(0xFF2B1A19),
                      selected: _style == _ShareCardStyle.night,
                      isNightUi: isNightUi,
                      onTap: () => setState(() => _style = _ShareCardStyle.night),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // اختيار المقاس + إظهار/إخفاء الترجمة
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _OptionPill(
                      icon: Icons.crop_square_rounded,
                      label: 'مُرَبَّعٌ (1:1)',
                      selected: _format == _ShareCardFormat.square,
                      isNightUi: isNightUi,
                      onTap: () =>
                          setState(() => _format = _ShareCardFormat.square),
                    ),
                    _OptionPill(
                      icon: Icons.crop_portrait_rounded,
                      label: 'قِصَّةٌ (Story)',
                      selected: _format == _ShareCardFormat.story,
                      isNightUi: isNightUi,
                      onTap: () =>
                          setState(() => _format = _ShareCardFormat.story),
                    ),
                    if (hasTranslation)
                      _OptionPill(
                        icon: Icons.translate_rounded,
                        label: 'التَّرْجَمَةُ',
                        selected: _includeTranslation,
                        isNightUi: isNightUi,
                        onTap: () => setState(
                          () => _includeTranslation = !_includeTranslation,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // أزرار المشاركة
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _isExporting ? null : _shareImage,
                          icon: _isExporting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFFFFCF5),
                                  ),
                                )
                              : const Icon(Icons.image_outlined, size: 19),
                          label: Text(
                            _isExporting
                                ? 'جَارٍ التَّجْهِيزُ…'
                                : 'مُشَارَكَةُ الصُّورَةِ',
                            style: AppTypography.header(
                              fontSize: 15.5,
                              color: const Color(0xFFFFFCF5),
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isNightUi
                                ? const Color(0xFFC8A05E)
                                : const Color(0xFFB58A48),
                            foregroundColor: const Color(0xFFFFFCF5),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _isExporting ? null : _shareTextOnly,
                          icon: Icon(
                            Icons.text_fields_rounded,
                            size: 18,
                            color: secondaryColor,
                          ),
                          label: Text(
                            'نَصٌّ فَقَطْ',
                            style: AppTypography.uiBody(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: goldBorder, width: 1.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RenderedShareCard extends StatelessWidget {
  final String text;
  final String? secondaryArabicText;
  final String? translation;
  final String sourceLabel;
  final String badgeLabel;
  final bool isQuranVerse;
  final _ShareCardStyle style;
  final _ShareCardFormat format;

  const _RenderedShareCard({
    required this.text,
    this.secondaryArabicText,
    this.translation,
    required this.sourceLabel,
    required this.badgeLabel,
    required this.isQuranVerse,
    required this.style,
    required this.format,
  });

  static const double _nightW = 1406.0;
  static const double _nightH = 922.0;

  double _pickFontSize(int len) {
    if (len < 65) return isQuranVerse ? 25 : 22;
    if (len < 130) return isQuranVerse ? 21 : 19;
    if (len < 220) return isQuranVerse ? 18 : 16.5;
    if (len < 340) return isQuranVerse ? 15.5 : 14.5;
    return isQuranVerse ? 13.5 : 13;
  }

  Widget _cornerRose(bool isNight) {
    const scale = 0.21;
    if (!isNight) {
      return Opacity(
        opacity: 0.78,
        child: Image.asset(
          'assets/images/day_rose_corner.png',
          width: 310 * scale * 1.12,
          height: 250 * scale * 1.12,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    return Opacity(
      opacity: 0.75,
      child: SizedBox(
        width: 370 * scale,
        height: 260 * scale,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: _nightW * scale,
            maxWidth: _nightW * scale,
            minHeight: _nightH * scale,
            maxHeight: _nightH * scale,
            child: Image.asset(
              'assets/images/doua_frame-night.png',
              width: _nightW * scale,
              height: _nightH * scale,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNight = style == _ShareCardStyle.night;
    final gradientColors = switch (style) {
      _ShareCardStyle.cream => const [
          Color(0xFFFFFDF8),
          Color(0xFFFBF1E4),
        ],
      _ShareCardStyle.rose => const [
          Color(0xFFFFF5F7),
          Color(0xFFF7DDE6),
        ],
      _ShareCardStyle.night => const [
          Color(0xFF33201E),
          Color(0xFF1E1313),
        ],
    };
    final textColor = isNight
        ? const Color(0xFFFBF6E8)
        : (style == _ShareCardStyle.rose
            ? const Color(0xFF5A343E)
            : const Color(0xFF4A342A));
    final accentColor = isNight
        ? const Color(0xFFE6C98A)
        : (style == _ShareCardStyle.rose
            ? const Color(0xFFA66B7A)
            : const Color(0xFFB08949));
    final outerBorder = isNight
        ? const Color(0xFFE6C98A).withValues(alpha: 0.75)
        : const Color(0xFFC9A66B).withValues(alpha: 0.85);
    final innerBorder = isNight
        ? const Color(0xFFE6C98A).withValues(alpha: 0.28)
        : const Color(0xFFC9A66B).withValues(alpha: 0.36);

    final aspectRatio = format == _ShareCardFormat.square ? 1.0 : 9 / 15.2;
    final displayText = isQuranVerse ? '﴿ $text ﴾' : text;
    final mainFontSize = _pickFontSize(text.length);
    final showSecondaryArabic =
        secondaryArabicText != null && secondaryArabicText!.trim().isNotEmpty;
    final showTranslation =
        translation != null && translation!.trim().isNotEmpty;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: gradientColors,
          ),
        ),
        child: Stack(
          children: [
            // هالة ضوء ناعمة في المنتصف
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.85,
                    colors: [
                      (isNight ? const Color(0xFFE6C98A) : Colors.white)
                          .withValues(alpha: isNight ? 0.08 : 0.45),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // الإطار الذهبي المزدوج
            Positioned.fill(
              child: Container(
                margin: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: outerBorder, width: 1.2),
                ),
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: innerBorder, width: 0.7),
                  ),
                ),
              ),
            ),

            // الزهور غير المشوهة في الزاويتين المتقابلتين
            Positioned(
              left: 0,
              top: 0,
              child: IgnorePointer(child: _cornerRose(isNight)),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: math.pi,
                  child: _cornerRose(isNight),
                ),
              ),
            ),

            // المحتوى
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  26,
                  format == _ShareCardFormat.story ? 44 : 28,
                  26,
                  format == _ShareCardFormat.story ? 38 : 24,
                ),
                child: Column(
                  children: [
                    // الشارة العلوية
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(
                          alpha: isNight ? 0.14 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.42),
                          width: 0.7,
                        ),
                      ),
                      child: Text(
                        badgeLabel,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.uiBody(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ).copyWith(height: 1.2),
                      ),
                    ),
                    const Spacer(),

                    // النص الأساسي (يُحفظ النص القرآني حرفيًا دون أي تعديل)
                    Flexible(
                      flex: 6,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth:
                                  format == _ShareCardFormat.square ? 270 : 218,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  displayText,
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: (isQuranVerse
                                          ? AppTypography.scheherazade(
                                              fontSize: mainFontSize,
                                              color: textColor,
                                            )
                                          : AppTypography.arabic(
                                              fontSize: mainFontSize,
                                              color: textColor,
                                            ))
                                      .copyWith(height: isQuranVerse ? 1.85 : 1.7),
                                ),
                                if (showSecondaryArabic) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: 48,
                                    height: 0.8,
                                    color: accentColor.withValues(alpha: 0.45),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    secondaryArabicText!.trim(),
                                    textAlign: TextAlign.center,
                                    textDirection: TextDirection.rtl,
                                    style: AppTypography.arabic(
                                      fontSize: mainFontSize > 16 ? 12.5 : 11.5,
                                      color: textColor.withValues(alpha: 0.82),
                                    ).copyWith(height: 1.55),
                                  ),
                                ],
                                if (showTranslation) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: 48,
                                    height: 0.8,
                                    color: accentColor.withValues(alpha: 0.45),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    translation!.trim(),
                                    textAlign: TextAlign.center,
                                    textDirection: TextDirection.ltr,
                                    style: AppTypography.phonetic(
                                      fontSize: 10.5,
                                      color: textColor.withValues(alpha: 0.78),
                                    ).copyWith(height: 1.45),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),

                    // المصدر
                    if (sourceLabel.trim().isNotEmpty) ...[
                      Text(
                        '— ${sourceLabel.trim()}',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.uiBody(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ).copyWith(height: 1.25),
                      ),
                      const SizedBox(height: 6),
                    ],

                    Image.asset(
                      'assets/images/divider.png',
                      width: 110,
                      height: 12,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'أَذْكَارُ الْمُسْلِمَةِ',
                      style: AppTypography.thuluth(
                        fontSize: 13.5,
                        color: textColor.withValues(alpha: 0.72),
                      ).copyWith(height: 1.2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StyleChip extends StatelessWidget {
  final String label;
  final Color swatch;
  final bool selected;
  final bool isNightUi;
  final VoidCallback onTap;

  const _StyleChip({
    required this.label,
    required this.swatch,
    required this.selected,
    required this.isNightUi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? (isNightUi
              ? const Color(0xFFD2AB67).withValues(alpha: 0.22)
              : const Color(0xFFF6E8CE).withValues(alpha: 0.80))
          : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? const Color(0xFFC9A66B)
              : const Color(0xFFE6C98A).withValues(alpha: 0.40),
          width: selected ? 1.2 : 0.8,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: swatch,
                  border: Border.all(
                    color: const Color(0xFFC9A66B),
                    width: 0.9,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.uiBody(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: isNightUi
                      ? const Color(0xFFF5F5DC)
                      : const Color(0xFF5D4037),
                ).copyWith(height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool isNightUi;
  final VoidCallback onTap;

  const _OptionPill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.isNightUi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? (isNightUi
              ? const Color(0xFFD2AB67).withValues(alpha: 0.22)
              : const Color(0xFFF4C6D7).withValues(alpha: 0.42))
          : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? (isNightUi
                  ? const Color(0xFFE6C98A)
                  : const Color(0xFFC28799))
              : const Color(0xFFE6C98A).withValues(alpha: 0.35),
          width: selected ? 1.1 : 0.8,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isNightUi
                    ? const Color(0xFFE6C98A)
                    : const Color(0xFF8B652E),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppTypography.uiBody(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: isNightUi
                      ? const Color(0xFFF5F5DC)
                      : const Color(0xFF5D4037),
                ).copyWith(height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
