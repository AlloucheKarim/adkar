import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_image_helper.dart';
import '../../core/design_system.dart';
import '../../core/gratitude_service.dart';
import '../../core/prayer_service.dart';
import '../../core/theme_service.dart';
import '../../core/transitions.dart';
import '../../shared/scaffold_with_background.dart';
import 'gratitude_history_screen.dart';

class GratitudeScreen extends StatefulWidget {
  const GratitudeScreen({super.key});

  @override
  State<GratitudeScreen> createState() => _GratitudeScreenState();
}

class _GratitudeScreenState extends State<GratitudeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<String> _imagePaths = [];
  late final AnimationController _entryController;
  bool _isSaving = false;
  bool _isWritingMode = false;

  static const int maxPhotos = 3;

  static const List<({String label, String starter})> _prompts = [
    (
      label: 'نِعْمَةٌ فِي صِحَّتِي',
      starter: 'الْحَمْدُ لِلَّهِ عَلَى نِعْمَةِ ',
    ),
    (
      label: 'شَخْصٌ أَسْعَدَنِي',
      starter: 'أَشْكُرُ اللَّهَ عَلَى وُجُودِ ',
    ),
    (
      label: 'مَوْقِفٌ جَمِيلٌ',
      starter: 'مِنَ الْمَوَاقِفِ اللَّطِيفَةِ الْيَوْمَ: ',
    ),
    (
      label: 'طَمَأْنِينَةٌ فِي قَلْبِي',
      starter: 'أَشْعُرُ بِالسَّكِينَةِ الْيَوْمَ لِأَنَّ ',
    ),
    (
      label: 'إِنْجَازٌ صَغِيرٌ',
      starter: 'أَحْمَدُ اللَّهَ أَنَّنِي وُفِّقْتُ إِلَى ',
    ),
  ];

  @override
  void initState() {
    super.initState();
    final todaysEntry = GratitudeService().getTodaysEntry();
    _controller.text = todaysEntry?.content ?? '';
    if (todaysEntry != null && todaysEntry.imagePaths.isNotEmpty) {
      _imagePaths.addAll(todaysEntry.imagePaths);
    }
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  void _onFocusChanged() {
    if (!mounted) return;
    if (_focusNode.hasFocus && !_isWritingMode) {
      setState(() => _isWritingMode = true);
    }
  }

  Future<void> _saveAndExitWritingMode() async {
    if (_isSaving) return;
    final trimmed = _controller.text.trim();
    final hasContent = trimmed.isNotEmpty || _imagePaths.isNotEmpty;
    _focusNode.unfocus();
    setState(() => _isWritingMode = false);
    if (hasContent) {
      setState(() => _isSaving = true);
      try {
        await GratitudeService().addEntry(
          trimmed,
          imagePaths: List<String>.from(_imagePaths),
        );
        if (mounted) {
          _showMessage('تَمَّ حِفْظُ خَاطِرَتِكِ بِنَجَاحٍ');
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    _entryController.dispose();
    super.dispose();
  }

  Widget _staggered(int index, Widget child) {
    final start = (index * 0.10).clamp(0.0, 0.45);
    final end = (start + 0.50).clamp(0.0, 1.0);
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

  int get _wordCount {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  void _insertPrompt(String starter) {
    final current = _controller.text;
    final prefix = current.trim().isEmpty
        ? ''
        : (current.endsWith('\n') ? '' : '\n');
    final nextText = '$current$prefix$starter';
    _controller.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
    );
    _focusNode.requestFocus();
  }

  String _todayArabicHeader() {
    final now = DateTime.now();
    const weekdays = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    const hijriMonths = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الثاني',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];
    final gregorian = GratitudeService.formatArabicDate(
      '${now.day}/${now.month}/${now.year}',
    );
    final hDate = PrayerService().currentHijriDate;
    final hMonth = (hDate.hMonth >= 1 && hDate.hMonth <= 12)
        ? hijriMonths[hDate.hMonth - 1]
        : '';
    return '${weekdays[now.weekday - 1]} $gregorian  •  ${hDate.hDay} $hMonth ${hDate.hYear} هـ';
  }

  void _showMessage(String message, {bool isError = false}) {
    final isNightMode = ThemeService().isNightMode;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          backgroundColor: isError
              ? (isNightMode
                  ? const Color(0xFF5D3A3E)
                  : const Color(0xFF8A4A52))
              : (isNightMode
                  ? const Color(0xFF4A332D)
                  : const Color(0xFF6B4C3B)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color(0xFFE6C98A).withValues(alpha: 0.45),
            ),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.uiBody(
              fontSize: 14,
              color: const Color(0xFFFFFBF3),
            ),
          ),
        ),
      );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (pickedFile != null && mounted) {
        setState(() {
          _imagePaths.add(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        _showMessage('تَعَذَّرَ اخْتِيَارُ الصُّورَةِ حَالِيًّا', isError: true);
      }
    }
  }

  void _showImagePickerOptions() {
    if (_imagePaths.length >= maxPhotos) {
      _showMessage('الْحَدُّ الأَقْصَى لِلصُّوَرِ هُوَ 3 صُوَرٍ', isError: true);
      return;
    }
    final isNightMode = ThemeService().isNightMode;
    final textColor =
        isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF5D4037);
    final subtleColor =
        isNightMode ? const Color(0xFFE6C98A) : const Color(0xFF9A7844);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor:
          isNightMode ? const Color(0xFF33201E) : const Color(0xFFFFFBF6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: Color(0xFFE6C98A), width: 0.9),
      ),
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6C98A).withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    'أَضِيفِي صُورَةً تَذْكَارِيَّةً',
                    style: AppTypography.header(
                      fontSize: 19,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SheetOptionTile(
                    icon: Icons.photo_library_outlined,
                    title: 'الْمَعْرِضُ',
                    subtitle: 'اخْتَارِي صُورَةً مِنْ جِهَازِكِ',
                    iconColor: subtleColor,
                    textColor: textColor,
                    isNightMode: isNightMode,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                  const SizedBox(height: 10),
                  _SheetOptionTile(
                    icon: Icons.camera_alt_outlined,
                    title: 'الْكَامِيرَا',
                    subtitle: 'الْتَقِطِي لَحْظَةً جَمِيلَةً الآنَ',
                    iconColor: subtleColor,
                    textColor: textColor,
                    isNightMode: isNightMode,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _removeImage(int index) {
    setState(() {
      _imagePaths.removeAt(index);
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty && _imagePaths.isEmpty) {
      _showMessage(
        'اكْتُبِي خَاطِرَةً أَوْ أَضِيفِي صُورَةً أَوَّلًا',
        isError: true,
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      await GratitudeService().addEntry(
        trimmed,
        imagePaths: List<String>.from(_imagePaths),
      );
      if (!mounted) return;
      Navigator.pop(context);
      _showMessage('تَمَّ حِفْظُ خَاطِرَتِكِ بِنَجَاحٍ');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([ThemeService(), GratitudeService()]),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor =
            isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF5D4037);
        final secondaryColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.90)
            : const Color(0xFF8D6E63);
        final goldOuter = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.56)
            : const Color(0xFFC9A66B).withValues(alpha: 0.68);
        final goldInner = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.18)
            : const Color(0xFFE6C98A).withValues(alpha: 0.36);

        final entriesCount = GratitudeService().entries.length;
        final hasSavedToday = GratitudeService().getTodaysEntry() != null;

        return PopScope(
          canPop: !_isWritingMode,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _isWritingMode) {
              _saveAndExitWritingMode();
            }
          },
          child: ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              'رُكْنُ الِامْتِنَانِ',
              style: AppTypography.thuluth(fontSize: 27).copyWith(
                color: primaryColor,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: _isWritingMode
                ? IconButton(
                    icon: Icon(Icons.arrow_back_rounded, color: primaryColor),
                    tooltip: 'حفظ والعودة',
                    onPressed: _saveAndExitWritingMode,
                  )
                : BackButton(color: primaryColor),
            actions: [
              if (!_isWritingMode)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: _CircularHistoryButton(
                      count: entriesCount,
                      isNightMode: isNightMode,
                      onTap: () => Navigator.push(
                        context,
                        BookPageRoute(page: const GratitudeHistoryScreen()),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    _isWritingMode ? 4 : 2,
                    18,
                    _isWritingMode ? 10 : 16,
                  ),
                  child: Column(
                    children: [
                      if (!_isWritingMode) ...[
                      // الفاصل الذهبي والآية الكريمة
                      _staggered(
                        0,
                        Column(
                          children: [
                            Image.asset(
                              'assets/images/divider.png',
                              width: 210,
                              height: 24,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: Column(
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      textDirection: TextDirection.rtl,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        CustomPaint(
                                          size: const Size(44, 19),
                                          painter: _GratitudeSprigPainter(
                                            leafColor: isNightMode
                                                ? const Color(0xFF8FB198)
                                                : const Color(0xFF7EA085),
                                            roseColor: isNightMode
                                                ? const Color(0xFFD490A6)
                                                : const Color(0xFFD994AA),
                                            goldColor: isNightMode
                                                ? const Color(0xFFDAB47B)
                                                : const Color(0xFFB98B52),
                                            flip: true,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          'لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
                                          textAlign: TextAlign.center,
                                          textDirection: TextDirection.rtl,
                                          style: AppTypography.scheherazade(
                                            fontSize: 23,
                                            fontWeight: FontWeight.w600,
                                            color: primaryColor,
                                          ).copyWith(height: 1.4),
                                        ),
                                        const SizedBox(width: 10),
                                        CustomPaint(
                                          size: const Size(44, 19),
                                          painter: _GratitudeSprigPainter(
                                            leafColor: isNightMode
                                                ? const Color(0xFF8FB198)
                                                : const Color(0xFF7EA085),
                                            roseColor: isNightMode
                                                ? const Color(0xFFD490A6)
                                                : const Color(0xFFD994AA),
                                            goldColor: isNightMode
                                                ? const Color(0xFFDAB47B)
                                                : const Color(0xFFB98B52),
                                            flip: false,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    textDirection: TextDirection.rtl,
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 0.75,
                                        color: goldOuter.withValues(alpha: 0.55),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'سُورَةُ إِبْرَاهِيمَ • ٧',
                                        textDirection: TextDirection.rtl,
                                        style: AppTypography.uiBody(
                                          fontSize: 11.5,
                                          color: secondaryColor.withValues(
                                            alpha: isNightMode ? 0.85 : 0.90,
                                          ),
                                        ).copyWith(height: 1.25),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 34,
                                        height: 0.75,
                                        color: goldOuter.withValues(alpha: 0.55),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ],

                      // بطاقة دفتر الامتنان (الورقة الفاخرة ذات الإطار الذهبي والزهور الرقيقة)
                      Expanded(
                        child: _staggered(
                          1,
                          _JournalSheetCard(
                            isNightMode: isNightMode,
                            goldOuter: goldOuter,
                            goldInner: goldInner,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (!_isWritingMode) ...[
                                // شريط التاريخ وحالة خاطرة اليوم
                                Row(
                                  textDirection: TextDirection.rtl,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        textDirection: TextDirection.rtl,
                                        children: [
                                          Icon(
                                            Icons.calendar_today_outlined,
                                            size: 13,
                                            color: isNightMode
                                                ? const Color(0xFFE6C98A)
                                                : const Color(0xFFB58E4E),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              _todayArabicHeader(),
                                              textDirection: TextDirection.rtl,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.uiBody(
                                                fontSize: 12.5,
                                                color: secondaryColor,
                                                fontWeight: FontWeight.w500,
                                              ).copyWith(height: 1.3),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: hasSavedToday
                                            ? (isNightMode
                                                ? const Color(0xFF4F6B54)
                                                    .withValues(alpha: 0.40)
                                                : const Color(0xFFDDEADE)
                                                    .withValues(alpha: 0.85))
                                            : (isNightMode
                                                ? const Color(0xFFE6C98A)
                                                    .withValues(alpha: 0.14)
                                                : const Color(0xFFF6E8CE)
                                                    .withValues(alpha: 0.72)),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: hasSavedToday
                                              ? (isNightMode
                                                  ? const Color(0xFF9AC0A1)
                                                      .withValues(alpha: 0.55)
                                                  : const Color(0xFF7CA083)
                                                      .withValues(alpha: 0.45))
                                              : goldOuter.withValues(
                                                  alpha: 0.5,
                                                ),
                                          width: 0.7,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        textDirection: TextDirection.rtl,
                                        children: [
                                          Icon(
                                            hasSavedToday
                                                ? Icons.check_circle_outline
                                                : Icons.auto_awesome,
                                            size: 12,
                                            color: hasSavedToday
                                                ? (isNightMode
                                                    ? const Color(0xFFBBD9C0)
                                                    : const Color(0xFF4A7152))
                                                : (isNightMode
                                                    ? const Color(0xFFE6C98A)
                                                    : const Color(0xFF9E783B)),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            hasSavedToday
                                                ? 'مَحْفُوظَةٌ'
                                                : 'خَاطِرَةُ الْيَوْمِ',
                                            style: AppTypography.uiBody(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: hasSavedToday
                                                  ? (isNightMode
                                                      ? const Color(0xFFBBD9C0)
                                                      : const Color(0xFF4A7152))
                                                  : (isNightMode
                                                      ? const Color(0xFFE6C98A)
                                                      : const Color(
                                                          0xFF8B652E,
                                                        )),
                                            ).copyWith(height: 1.2),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  height: 0.8,
                                  color: goldOuter.withValues(alpha: 0.32),
                                ),
                                const SizedBox(height: 6),
                                ],

                                // منطقة الكتابة الطبيعية (RTL)
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    focusNode: _focusNode,
                                    maxLines: null,
                                    expands: true,
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.right,
                                    textAlignVertical: TextAlignVertical.top,
                                    cursorColor: isNightMode
                                        ? const Color(0xFFE6C98A)
                                        : const Color(0xFFB58A48),
                                    style: AppTypography.arabic(
                                      fontSize: 19,
                                      color: isNightMode
                                          ? const Color(0xFFF5F5DC)
                                          : const Color(0xFF4A342A),
                                    ).copyWith(height: 1.75),
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 8,
                                      ),
                                      hintText:
                                          'اُكْتُبِي نِعَمَ يَوْمِكِ وَلَوْ كَانَتْ بَسِيطَةً...\nمَا الَّذِي جَعَلَكِ تَبْتَسِمِينَ أَوْ تَشْعُرِينَ بِالطُّمَأْنِينَةِ الْيَوْمَ؟',
                                      hintTextDirection: TextDirection.rtl,
                                      hintStyle: AppTypography.arabic(
                                        fontSize: 16.5,
                                        color: isNightMode
                                            ? const Color(0xFFF5F5DC)
                                                .withValues(alpha: 0.38)
                                            : const Color(0xFF8D6E63)
                                                .withValues(alpha: 0.50),
                                      ).copyWith(height: 1.75),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),

                                // معاينة الصور بأسلوب بولارويد دافئ
                                if (!_isWritingMode && _imagePaths.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: 98,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      reverse: true,
                                      itemCount: _imagePaths.length,
                                      itemBuilder: (ctx, idx) {
                                        return _PolaroidThumbnail(
                                          path: _imagePaths[idx],
                                          isNightMode: isNightMode,
                                          onRemove: () => _removeImage(idx),
                                        );
                                      },
                                    ),
                                  ),
                                ],

                                if (!_isWritingMode) ...[
                                // شريط سفلي هادئ داخل الورقة (عدد الكلمات والصور)
                                Container(
                                  height: 0.7,
                                  margin: const EdgeInsets.only(
                                    top: 8,
                                    bottom: 6,
                                  ),
                                  color: goldOuter.withValues(alpha: 0.25),
                                ),
                                Row(
                                  textDirection: TextDirection.rtl,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _wordCount == 0
                                          ? 'الْحَمْدُ لِلَّهِ حَمْدًا كَثِيرًا طَيِّبًا'
                                          : '$_wordCount كَلِمَةً',
                                      textDirection: TextDirection.rtl,
                                      style: AppTypography.uiBody(
                                        fontSize: 12,
                                        color: secondaryColor.withValues(
                                          alpha: isNightMode ? 0.65 : 0.75,
                                        ),
                                      ).copyWith(height: 1.2),
                                    ),
                                    Text(
                                      '${_imagePaths.length}/$maxPhotos صُوَرٍ',
                                      textDirection: TextDirection.rtl,
                                      style: AppTypography.uiBody(
                                        fontSize: 12,
                                        color: secondaryColor.withValues(
                                          alpha: isNightMode ? 0.65 : 0.75,
                                        ),
                                      ).copyWith(height: 1.2),
                                    ),
                                  ],
                                ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // أفكار سريعة لبداية الكتابة
                      _staggered(
                        2,
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            itemCount: _prompts.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, idx) {
                              final prompt = _prompts[idx];
                              return _PromptChip(
                                label: prompt.label,
                                isNightMode: isNightMode,
                                onTap: () => _insertPrompt(prompt.starter),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // أزرار الإجراءات السفلية (متوازنة وعالية التباين)
                      _staggered(
                        3,
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: isNightMode
                                          ? const [
                                              Color(0xFFD2AB67),
                                              Color(0xFFB3863F),
                                            ]
                                          : const [
                                              Color(0xFFC8A05E),
                                              Color(0xFFA97E3B),
                                            ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF9E7434)
                                            .withValues(
                                          alpha: isNightMode ? 0.30 : 0.28,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _isSaving ? null : _save,
                                      borderRadius: BorderRadius.circular(22),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (_isSaving)
                                            const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Color(0xFFFFFCF5),
                                              ),
                                            )
                                          else
                                            const Icon(
                                              Icons.check_rounded,
                                              color: Color(0xFFFFFCF5),
                                              size: 20,
                                            ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'حِفْظٌ',
                                            style: AppTypography.header(
                                              fontSize: 17,
                                              color: const Color(0xFFFFFCF5),
                                            ).copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 5,
                                child: SizedBox(
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: _showImagePickerOptions,
                                    icon: Icon(
                                      Icons.add_a_photo_outlined,
                                      color: isNightMode
                                          ? const Color(0xFFE6C98A)
                                          : const Color(0xFF8B652E),
                                      size: 19,
                                    ),
                                    label: Text(
                                      _imagePaths.isEmpty
                                          ? 'إِضَافَةُ صُورَةٍ'
                                          : 'صُورَةٌ (${_imagePaths.length}/$maxPhotos)',
                                      style: AppTypography.uiBody(
                                        fontSize: 14.5,
                                        color: isNightMode
                                            ? const Color(0xFFE6C98A)
                                            : const Color(0xFF7A5626),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: isNightMode
                                          ? const Color(0xFF2B1A19)
                                              .withValues(alpha: 0.56)
                                          : const Color(0xFFFFFCF8)
                                              .withValues(alpha: 0.85),
                                      side: BorderSide(
                                        color: goldOuter,
                                        width: 1.15,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                    ),
                                  ),
                                ),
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
          ),
        );
      },
    );
  }
}

class _JournalSheetCard extends StatelessWidget {
  final bool isNightMode;
  final Color goldOuter;
  final Color goldInner;
  final Widget child;

  const _JournalSheetCard({
    required this.isNightMode,
    required this.goldOuter,
    required this.goldInner,
    required this.child,
  });

  static const double _nightW = 1406.0;
  static const double _nightH = 922.0;

  Widget _cornerRose() {
    const scale = 0.16;
    if (!isNightMode) {
      return Opacity(
        opacity: 0.52,
        child: Image.asset(
          'assets/images/day_rose_corner.png',
          width: 310 * scale * 1.1,
          height: 250 * scale * 1.1,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    return Opacity(
      opacity: 0.45,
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
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isNightMode
                ? const Color(0xFF2B1A19).withValues(alpha: 0.62)
                : const Color(0xFFFFFCF8).withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: goldOuter, width: 1.2),
            boxShadow: isNightMode
                ? [
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: const Color(0xFFC9A66B).withValues(alpha: 0.16),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: goldInner, width: 0.75),
            ),
            child: child,
          ),
        ),
        // زهرة رقيقة في الزاوية العلوية اليسرى
        Positioned(
          left: -10,
          top: -10,
          child: IgnorePointer(child: _cornerRose()),
        ),
        // زهرة مقابلة في الزاوية السفلية اليمنى
        Positioned(
          right: -10,
          bottom: -10,
          child: IgnorePointer(
            child: Transform.rotate(angle: math.pi, child: _cornerRose()),
          ),
        ),
      ],
    );
  }
}

class _CircularHistoryButton extends StatelessWidget {
  final int count;
  final bool isNightMode;
  final VoidCallback onTap;

  const _CircularHistoryButton({
    required this.count,
    required this.isNightMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'سِجِلُّ الِامْتِنَانِ',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: isNightMode
                ? const Color(0xFF2B1A19).withValues(alpha: 0.70)
                : const Color(0xFFFFFCF7).withValues(alpha: 0.88),
            shape: CircleBorder(
              side: BorderSide(
                color: const Color(0xFFE6C98A).withValues(
                  alpha: isNightMode ? 0.55 : 0.72,
                ),
                width: 1.0,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: isNightMode
                      ? const Color(0xFFE6C98A)
                      : const Color(0xFF7A5626),
                ),
              ),
            ),
          ),
          if (count > 0)
            Positioned(
              top: -3,
              right: -3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isNightMode
                      ? const Color(0xFFD2AB67)
                      : const Color(0xFFB58A48),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isNightMode
                        ? const Color(0xFF2B1A19)
                        : const Color(0xFFFFFCF8),
                    width: 1.1,
                  ),
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PromptChip extends StatelessWidget {
  final String label;
  final bool isNightMode;
  final VoidCallback onTap;

  const _PromptChip({
    required this.label,
    required this.isNightMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isNightMode
          ? const Color(0xFF33201E).withValues(alpha: 0.72)
          : const Color(0xFFFFF8F2).withValues(alpha: 0.90),
      shape: StadiumBorder(
        side: BorderSide(
          color: const Color(0xFFE6C98A).withValues(
            alpha: isNightMode ? 0.36 : 0.62,
          ),
          width: 0.9,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              Icon(
                Icons.add_rounded,
                size: 13,
                color: isNightMode
                    ? const Color(0xFFE6C98A)
                    : const Color(0xFFB58A48),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTypography.uiBody(
                  fontSize: 12.5,
                  color: isNightMode
                      ? const Color(0xFFF5F5DC).withValues(alpha: 0.90)
                      : const Color(0xFF6B4C3B),
                ).copyWith(height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolaroidThumbnail extends StatelessWidget {
  final String path;
  final bool isNightMode;
  final VoidCallback onRemove;

  const _PolaroidThumbnail({
    required this.path,
    required this.isNightMode,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(left: 10, top: 6, right: 4),
          padding: const EdgeInsets.fromLTRB(5, 5, 5, 13),
          decoration: BoxDecoration(
            color: isNightMode
                ? const Color(0xFF422C28)
                : const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE6C98A).withValues(
                alpha: isNightMode ? 0.42 : 0.65,
              ),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5D4037).withValues(
                  alpha: isNightMode ? 0.25 : 0.12,
                ),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: AppImageHelper.buildWidget(
            path,
            width: 68,
            height: 68,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isNightMode
                    ? const Color(0xFF7E464D)
                    : const Color(0xFF8A4A52),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isNightMode
                      ? const Color(0xFF2B1A19)
                      : const Color(0xFFFFFCF8),
                  width: 1.2,
                ),
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final Color textColor;
  final bool isNightMode;
  final VoidCallback onTap;

  const _SheetOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.textColor,
    required this.isNightMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isNightMode
          ? const Color(0xFF422C28).withValues(alpha: 0.65)
          : const Color(0xFFFFF5EC).withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE6C98A).withValues(
                alpha: isNightMode ? 0.30 : 0.45,
              ),
              width: 0.8,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE6C98A).withValues(
                    alpha: isNightMode ? 0.16 : 0.25,
                  ),
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.header(
                        fontSize: 16.5,
                        color: textColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTypography.uiBody(
                        fontSize: 12.5,
                        color: textColor.withValues(alpha: 0.68),
                      ),
                    ),
                  ],
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: iconColor.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GratitudeSprigPainter extends CustomPainter {
  final Color leafColor;
  final Color roseColor;
  final Color goldColor;
  final bool flip;

  const _GratitudeSprigPainter({
    required this.leafColor,
    required this.roseColor,
    required this.goldColor,
    required this.flip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (flip) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final w = size.width;
    final h = size.height;
    final cy = h / 2;

    final stemPath = Path()
      ..moveTo(w * 0.10, cy)
      ..quadraticBezierTo(w * 0.50, cy - h * 0.16, w * 0.90, cy + h * 0.04);
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = goldColor.withValues(alpha: 0.72)
        ..strokeWidth = 0.85
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    void drawLeaf(double cx, double dy, double rx, double ry, double deg) {
      canvas.save();
      canvas.translate(cx, cy + dy);
      canvas.rotate(deg * math.pi / 180);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        Paint()..color = leafColor.withValues(alpha: 0.58),
      );
      canvas.restore();
    }

    drawLeaf(w * 0.40, -h * 0.24, w * 0.09, h * 0.115, -30);
    drawLeaf(w * 0.42, h * 0.18, w * 0.088, h * 0.11, 24);
    drawLeaf(w * 0.65, -h * 0.19, w * 0.072, h * 0.095, -24);
    drawLeaf(w * 0.67, h * 0.19, w * 0.07, h * 0.09, 24);

    final flowerCenter = Offset(w * 0.16, cy);
    final petalPaint = Paint()..color = roseColor.withValues(alpha: 0.74);
    for (int i = 0; i < 5; i++) {
      final angle = (i * 2 * math.pi) / 5 - math.pi / 2;
      final px = flowerCenter.dx + h * 0.145 * math.cos(angle);
      final py = flowerCenter.dy + h * 0.145 * math.sin(angle);
      canvas.drawCircle(Offset(px, py), h * 0.105, petalPaint);
    }
    canvas.drawCircle(
      flowerCenter,
      h * 0.085,
      Paint()..color = goldColor.withValues(alpha: 0.92),
    );
    canvas.drawCircle(
      Offset(w * 0.89, cy + h * 0.04),
      h * 0.07,
      Paint()..color = goldColor.withValues(alpha: 0.82),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GratitudeSprigPainter oldDelegate) =>
      oldDelegate.leafColor != leafColor ||
      oldDelegate.roseColor != roseColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.flip != flip;
}
