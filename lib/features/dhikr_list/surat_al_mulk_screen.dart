import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system.dart';
import '../../core/models.dart';
import '../../core/theme_service.dart';
import '../../core/transitions.dart';
import '../../shared/scaffold_with_background.dart';
import '../quran/presentation/providers/quran_providers.dart';
import '../quran/presentation/screens/quran_reader_screen.dart';
import 'dhikr_list_screen.dart';

class SuratAlMulkScreen extends ConsumerStatefulWidget {
  const SuratAlMulkScreen({super.key});

  @override
  ConsumerState<SuratAlMulkScreen> createState() => _SuratAlMulkScreenState();
}

class _SuratAlMulkScreenState extends ConsumerState<SuratAlMulkScreen> {
  static const String _kScalePrefsKey = 'surat_al_mulk_font_scale';
  static const double _minScale = 0.85;
  static const double _maxScale = 1.35;
  static const double _scaleStep = 0.12;

  // نص احتياطي محفوظ حرفيًا كما هو دون أي تعديل يدوي إلى حين مزامنة السورة 67 رسميًا.
  static const String _fallbackSurahText =
      '''تَبَارَكَ الَّذِي بِيَدِهِ الْمُلْكُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ (1) الَّذِي خَلَقَ الْمَوْتَ وَالْحَيَاةَ لِيَبْلُوَكُمْ أَيُّكُمْ أَحْسَنُ عَمَلا وَهُوَ الْعَزِيزُ الْغَفُورُ (2) الَّذِي خَلَقَ سَبْعَ سَمَاوَاتٍ طِبَاقًا مَّا تَرَى فِي خَلْقِ الرَّحْمَنِ مِن تَفَاوُتٍ فَارْجِعِ الْبَصَرَ هَلْ تَرَى مِن فُطُورٍ (3) ثُمَّ ارْجِعِ الْبَصَرَ كَرَّتَيْنِ يَنقَلِبْ إِلَيْكَ الْبَصَرُ خَاسِئًا وَهُوَ حَسِيرٌ (4) وَلَقَدْ زَيَّنَّا السَّمَاء الدُّنْيَا بِمَصَابِيحَ وَجَعَلْنَاهَا رُجُومًا لِّلشَّيَاطِينِ وَأَعْتَدْنَا لَهُمْ عَذَابَ السَّعِيرِ (5) وَلِلَّذِينَ كَفَرُوا بِرَبِّهِمْ عَذَابُ جَهَنَّمَ وَبِئْسَ الْمَصِيرُ (6) إِذَا أُلْقُوا فِيهَا سَمِعُوا لَهَا شَهِيقًا وَهِيَ تَفُورُ (7) تَكَادُ تَمَيَّزُ مِنَ الْغَيْظِ كُلَّمَا أُلْقِيَ فِيهَا فَوْجٌ سَأَلَهُمْ خَزَنَتُهَا أَلَمْ يَأْتِكُمْ نَذِيرٌ (8) قَالُوا بَلَى قَدْ جَاءَنَا نَذِيرٌ فَكَذَّبْنَا وَقُلْنَا مَا نَزَّلَ اللَّهُ مِن شَيْءٍ إِنْ أَنتُمْ إِلاَّ فِي ضَلالٍ كَبِيرٍ (9) وَقَالُوا لَوْ كُنَّا نَسْمَعُ أَوْ نَعْقِلُ مَا كُنَّا فِي أَصْحَابِ السَّعِيرِ (10) فَاعْتَرَفُوا بِذَنبِهِمْ فَسُحْقًا لِّأَصْحَابِ السَّعِيرِ (11) إِنَّ الَّذِينَ يَخْشَوْنَ رَبَّهُم بِالْغَيْبِ لَهُم مَّغْفِرَةٌ وَأَجْرٌ كَبِيرٌ (12) وَأَسِرُّوا قَوْلَكُمْ أَوِ اجْهرُوا بِهِ إِنَّهُ عَلِيمٌ بِذَاتِ الصُّدُورِ (13) أَلا يَعْلَمُ مَنْ خَلَقَ وَهُوَ اللَّطِيفُ الْخَبِيرُ (14) هُوَ الَّذِي جَعَلَ لَكُمُ الأَرْضَ ذَلُولا فَامْشُوا فِي مَنَاكِبِهَا وَكُلُوا مِن رِّزْقِهِ وَإِلَيْهِ النُّشُورُ (15) أَأَمِنتُم مَّن فِي السَّمَاء أَن يَخْسِفَ بِكُمُ الأَرْضَ فَإِذَا هِيَ تَمُورُ (16) أَمْ أَمِنتُم مَّن فِي السَّمَاء أَن يُرْسِلَ عَلَيْكُمْ حَاصِبًا فَسَتَعْلَمُونَ كَيْفَ نَذِيرِ (17) وَلَقَدْ كَذَّبَ الَّذِينَ مِن قَبْلِهِمْ فَكَيْفَ كَانَ نَكِيرِ (18) أَوَلَمْ يَرَوْا إِلَى الطَّيْرِ فَوْقَهُمْ صَافَّاتٍ وَيَقْبِضْنَ مَا يُمْسِكُهُنَّ إِلاَّ الرَّحْمَنُ إِنَّهُ بِكُلِّ شَيْءٍ بَصِيرٌ (19) أَمَّنْ هَذَا الَّذِي هُوَ جُندٌ لَّكُمْ يَنصُرُكُم مِّن دُونِ الرَّحْمَنِ إِنِ الْكَافِرُونَ إِلاَّ فِي غُرُورٍ (20) أَمَّنْ هَذَا الَّذِي يَرْزُقُكُمْ إِنْ أَمْسَكَ رِزْقَهُ بَل لَّجُّوا فِي عُتُوٍّ وَنُفُورٍ (21) أَفَمَن يَمْشِي مُكِبًّا عَلَى وَجْهِهِ أَهْدَى أَمَّن يَمْشِي سَوِيًّا عَلَى صِرَاطٍ مُّسْتَقِيمٍ (22) قُلْ هُوَ الَّذِي أَنشَأَكُمْ وَجَعَلَ لَكُمُ السَّمْعَ وَالأَبْصَارَ وَالأَفْئِدَةَ قَلِيلا مَّا تَشْكُرُونَ (23) قُلْ هُوَ الَّذِي ذَرَأَكُمْ فِي الأَرْضِ وَإِلَيْهِ تُحْشَرُونَ (24) وَيَقُولُونَ مَتَى هَذَا الْوَعْدُ إِن كُنتُمْ صَادِقِينَ (25) قُلْ إِنَّمَا الْعِلْمُ عِندَ اللَّهِ وَإِنَّمَا أَنَا نَذِيرٌ مُّبِينٌ (26) فَلَمَّا رَأَوْهُ زُلْفَةً سِيئَتْ وُجُوهُ الَّذِينَ كَفَرُوا وَقِيلَ هَذَا الَّذِي كُنتُم بِهِ تَدَّعُونَ (27) قُلْ أَرَأَيْتُمْ إِنْ أَهْلَكَنِيَ اللَّهُ وَمَن مَّعِيَ أَوْ رَحِمَنَا فَمَن يُجِيرُ الْكَافِرِينَ مِنْ عَذَابٍ أَلِيمٍ (28) قُلْ هُوَ الرَّحْمَنُ آمَنَّا بِهِ وَعَلَيْهِ تَوَكَّلْنَا فَسَتَعْلَمُونَ مَنْ هُوَ فِي ضَلالٍ مُّبِينٍ (29) قُلْ أَرَأَيْتُمْ إِنْ أَصْبَحَ مَاؤُكُمْ غَوْرًا فَمَن يَأْتِيكُم بِمَاء مَّعِينٍ (30)''';

  final ScrollController _scrollController = ScrollController();
  double _fontScale = 1.0;
  double _readProgress = 0.0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _loadScale();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _loadScale() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getDouble(_kScalePrefsKey);
    if (saved != null && mounted) {
      setState(() => _fontScale = saved.clamp(_minScale, _maxScale));
    }
  }

  Future<void> _saveScale(double scale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kScalePrefsKey, scale);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    final next =
        maxExtent <= 0 ? 1.0 : (_scrollController.offset / maxExtent).clamp(0.0, 1.0);
    if ((next - _readProgress).abs() > 0.01 && mounted) {
      setState(() => _readProgress = next);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _zoomIn() {
    if (_fontScale >= _maxScale) return;
    final next = (_fontScale + _scaleStep).clamp(_minScale, _maxScale);
    HapticFeedback.selectionClick();
    setState(() => _fontScale = next);
    _saveScale(next);
  }

  void _zoomOut() {
    if (_fontScale <= _minScale) return;
    final next = (_fontScale - _scaleStep).clamp(_minScale, _maxScale);
    HapticFeedback.selectionClick();
    setState(() => _fontScale = next);
    _saveScale(next);
  }

  static String _toArabicIndicDigits(String western) {
    const map = {
      '0': '٠',
      '1': '١',
      '2': '٢',
      '3': '٣',
      '4': '٤',
      '5': '٥',
      '6': '٦',
      '7': '٧',
      '8': '٨',
      '9': '٩',
    };
    final buf = StringBuffer();
    for (final ch in western.split('')) {
      buf.write(map[ch] ?? ch);
    }
    return buf.toString();
  }

  List<InlineSpan> _buildStyledText({
    required String text,
    required bool isNightMode,
  }) {
    final spans = <InlineSpan>[];
    final regex = RegExp(r'\(([\d]+)\)');
    final matches = regex.allMatches(text);

    var lastEnd = 0;
    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      final digits = _toArabicIndicDigits(match.group(1)!);
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: _VerseMedallion(
              digits: digits,
              scale: _fontScale,
              isNightMode: isNightMode,
            ),
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }
    return spans;
  }

  void _markCompleted() {
    HapticFeedback.mediumImpact();
    setState(() => _completed = true);
    final isNightMode = ThemeService().isNightMode;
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
              color: const Color(0xFFE6C98A).withValues(alpha: 0.45),
            ),
          ),
          content: Text(
            'تَقَبَّلَ اللَّهُ مِنْكِ… نُورٌ يُرَافِقُكِ فِي لَيْلَتِكِ ✨',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.uiBody(
              fontSize: 13.5,
              color: const Color(0xFFFFFBF3),
            ),
          ),
        ),
      );
  }

  void _openSleepAdhkar() {
    Navigator.push(
      context,
      BookPageRoute(
        page: const DhikrListScreen(
          category: DhikrCategory.sleep,
          title: 'أَذْكَار قَبْلَ النَّوْم',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chaptersAsync = ref.watch(quranChaptersProvider);
    final syncedMulk = chaptersAsync.maybeWhen(
      data: (list) {
        for (final c in list) {
          if (c.id == 67) return c;
        }
        return null;
      },
      orElse: () => null,
    );

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor =
            isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF4A342A);
        final secondaryColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.90)
            : const Color(0xFF8D6E63);
        final goldOuter = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.58)
            : const Color(0xFFC9A66B).withValues(alpha: 0.70);
        final goldInner = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.18)
            : const Color(0xFFE6C98A).withValues(alpha: 0.36);

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              'سُورَةُ الْمُلْكِ',
              style: AppTypography.thuluth(fontSize: 27).copyWith(
                color: primaryColor,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
            actions: [
              _ZoomPillButton(
                icon: Icons.remove_rounded,
                tooltip: 'تصغير الخط',
                enabled: _fontScale > _minScale,
                isNightMode: isNightMode,
                onTap: _zoomOut,
              ),
              const SizedBox(width: 6),
              _ZoomPillButton(
                icon: Icons.add_rounded,
                tooltip: 'تكبير الخط',
                enabled: _fontScale < _maxScale,
                isNightMode: isNightMode,
                onTap: _zoomIn,
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // شريط تقدم القراءة الرقيق
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _readProgress,
                      minHeight: 2.5,
                      backgroundColor: goldOuter.withValues(alpha: 0.16),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isNightMode
                            ? const Color(0xFFE6C98A)
                            : const Color(0xFFB58A48),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/images/divider.png',
                              width: 210,
                              height: 24,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 10),

                            // ورقة المصحف ذات الإطار الذهبي المزدوج
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: isNightMode
                                    ? const Color(0xFF281918)
                                        .withValues(alpha: 0.66)
                                    : const Color(0xFFFFFCF6)
                                        .withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: goldOuter,
                                  width: 1.25,
                                ),
                                boxShadow: isNightMode
                                    ? [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.28),
                                          blurRadius: 18,
                                          offset: const Offset(0, 6),
                                        ),
                                      ]
                                    : [
                                        BoxShadow(
                                          color: const Color(0xFFC9A66B)
                                              .withValues(alpha: 0.16),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                              ),
                              child: Container(
                                margin: const EdgeInsets.all(5),
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  20,
                                  20,
                                  24,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(19),
                                  border: Border.all(
                                    color: goldInner,
                                    width: 0.8,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    // شارة تعريف السورة
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isNightMode
                                            ? const Color(0xFFE6C98A)
                                                .withValues(alpha: 0.10)
                                            : const Color(0xFFF7ECDA)
                                                .withValues(alpha: 0.72),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: goldOuter.withValues(
                                            alpha: 0.40,
                                          ),
                                          width: 0.7,
                                        ),
                                      ),
                                      child: Text(
                                        'الْمَانِعَةُ مِنْ عَذَابِ الْقَبْرِ  •  ٣٠ آيَةً  •  مَكِّيَّةٌ',
                                        textAlign: TextAlign.center,
                                        textDirection: TextDirection.rtl,
                                        style: AppTypography.uiBody(
                                          fontSize: 12.5,
                                          color: secondaryColor,
                                          fontWeight: FontWeight.w500,
                                        ).copyWith(height: 1.25),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // إطار البسملة الفيكتور الأنيق (بدون أي تشويه)
                                    _BasmalaCartouche(
                                      isNightMode: isNightMode,
                                      primaryColor: primaryColor,
                                      goldOuter: goldOuter,
                                      goldInner: goldInner,
                                    ),
                                    const SizedBox(height: 16),

                                    // زر اختياري للانتقال للمصحف الرسمي عند توفر السورة 67 محليًا
                                    if (syncedMulk != null) ...[
                                      OutlinedButton.icon(
                                        onPressed: () => Navigator.push(
                                          context,
                                          BookPageRoute(
                                            page: QuranReaderScreen(
                                              chapter: syncedMulk,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.menu_book_rounded,
                                          size: 16,
                                          color: Color(0xFFC9A66B),
                                        ),
                                        label: Text(
                                          'فَتْحُهَا فِي الْمُصْحَفِ التَّفَاعُلِيِّ',
                                          style: AppTypography.uiBody(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: secondaryColor,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: goldOuter.withValues(
                                              alpha: 0.55,
                                            ),
                                            width: 0.9,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 6,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                    ],

                                    // النص القرآني مع فواصل آيات ذهبية
                                    Directionality(
                                      textDirection: TextDirection.rtl,
                                      child: Text.rich(
                                        TextSpan(
                                          children: _buildStyledText(
                                            text: _fallbackSurahText,
                                            isNightMode: isNightMode,
                                          ),
                                        ),
                                        textAlign: TextAlign.justify,
                                        textDirection: TextDirection.rtl,
                                        style: AppTypography.scheherazade(
                                          fontSize: 25 * _fontScale,
                                          color: primaryColor,
                                        ).copyWith(height: 2.08),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),

                            // بطاقة الختام اللطيفة والانتقال لأذكار قبل النوم
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isNightMode
                                    ? const Color(0xFF2B1A19)
                                        .withValues(alpha: 0.58)
                                    : const Color(0xFFFFFCF7)
                                        .withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: goldOuter.withValues(alpha: 0.65),
                                  width: 1.0,
                                ),
                              ),
                              child: Directionality(
                                textDirection: TextDirection.rtl,
                                child: Column(
                                  children: [
                                    Text(
                                      _completed
                                          ? 'جُزِيتِ خَيْرًا… نُورٌ وَأَمَانٌ لِلَيْلَتِكِ 🌙'
                                          : 'إِذَا أَتْمَمْتِ تِلَاوَتَهَا، واصِلِي بِأَذْكَارِ قَبْلَ النَّوْمِ',
                                      textAlign: TextAlign.center,
                                      style: AppTypography.uiBody(
                                        fontSize: 13.5,
                                        color: secondaryColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 44,
                                            child: ElevatedButton.icon(
                                              onPressed: _completed
                                                  ? null
                                                  : _markCompleted,
                                              icon: Icon(
                                                _completed
                                                    ? Icons.check_circle_rounded
                                                    : Icons
                                                        .check_circle_outline_rounded,
                                                size: 18,
                                              ),
                                              label: Text(
                                                _completed
                                                    ? 'تَمَّتِ الْقِرَاءَةُ'
                                                    : 'أَتْمَمْتُ قِرَاءَتَهَا',
                                                style: AppTypography.uiBody(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                    0xFFFFFCF5,
                                                  ),
                                                ),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: isNightMode
                                                    ? const Color(0xFFC8A05E)
                                                    : const Color(0xFFB58A48),
                                                disabledBackgroundColor:
                                                    const Color(0xFF6B8E72)
                                                        .withValues(
                                                  alpha: 0.72,
                                                ),
                                                foregroundColor:
                                                    const Color(0xFFFFFCF5),
                                                disabledForegroundColor:
                                                    const Color(0xFFFFFCF5),
                                                elevation: 0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(18),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: SizedBox(
                                            height: 44,
                                            child: OutlinedButton.icon(
                                              onPressed: _openSleepAdhkar,
                                              icon: Icon(
                                                Icons.bedtime_outlined,
                                                size: 17,
                                                color: isNightMode
                                                    ? const Color(0xFFE6C98A)
                                                    : const Color(0xFF7A5626),
                                              ),
                                              label: Text(
                                                'أَذْكَارُ النَّوْمِ',
                                                style: AppTypography.uiBody(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: isNightMode
                                                      ? const Color(0xFFE6C98A)
                                                      : const Color(0xFF7A5626),
                                                ),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                side: BorderSide(
                                                  color: goldOuter,
                                                  width: 1.0,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(18),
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
                          ],
                        ),
                      ),
                    ),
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

class _BasmalaCartouche extends StatelessWidget {
  final bool isNightMode;
  final Color primaryColor;
  final Color goldOuter;
  final Color goldInner;

  const _BasmalaCartouche({
    required this.isNightMode,
    required this.primaryColor,
    required this.goldOuter,
    required this.goldInner,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 0.9,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  goldOuter.withValues(alpha: 0.0),
                  goldOuter.withValues(alpha: 0.75),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Transform.rotate(
          angle: 0.785398,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xFFE6C98A),
              border: Border.all(color: goldOuter, width: 0.6),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
            decoration: BoxDecoration(
              color: isNightMode
                  ? const Color(0xFF3E2926).withValues(alpha: 0.55)
                  : const Color(0xFFFAF2E4).withValues(alpha: 0.80),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: goldOuter, width: 1.0),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: goldInner, width: 0.6),
              ),
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTypography.scheherazade(
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ).copyWith(height: 1.45),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Transform.rotate(
          angle: 0.785398,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xFFE6C98A),
              border: Border.all(color: goldOuter, width: 0.6),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 0.9,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  goldOuter.withValues(alpha: 0.75),
                  goldOuter.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VerseMedallion extends StatelessWidget {
  final String digits;
  final double scale;
  final bool isNightMode;

  const _VerseMedallion({
    required this.digits,
    required this.scale,
    required this.isNightMode,
  });

  @override
  Widget build(BuildContext context) {
    final size = (24 * scale).clamp(21.0, 32.0);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.14)
            : const Color(0xFFF6EBD8).withValues(alpha: 0.85),
        border: Border.all(
          color: isNightMode
              ? const Color(0xFFE6C98A).withValues(alpha: 0.78)
              : const Color(0xFFC09D63).withValues(alpha: 0.82),
          width: 1.0,
        ),
      ),
      child: Text(
        digits,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: (12 * scale).clamp(10.5, 16.0),
          fontWeight: FontWeight.bold,
          color: isNightMode
              ? const Color(0xFFEBD39D)
              : const Color(0xFF8B652E),
          height: 1.05,
        ),
      ),
    );
  }
}

class _ZoomPillButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final bool isNightMode;
  final VoidCallback onTap;

  const _ZoomPillButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.isNightMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: isNightMode
              ? const Color(0xFF2B1A19).withValues(alpha: 0.65)
              : const Color(0xFFFFFCF7).withValues(alpha: 0.85),
          shape: CircleBorder(
            side: BorderSide(
              color: const Color(0xFFE6C98A).withValues(
                alpha: enabled ? 0.68 : 0.25,
              ),
              width: 0.9,
            ),
          ),
          child: InkWell(
            onTap: enabled ? onTap : null,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                icon,
                size: 18,
                color: (isNightMode
                        ? const Color(0xFFE6C98A)
                        : const Color(0xFF8B652E))
                    .withValues(alpha: enabled ? 1.0 : 0.35),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
