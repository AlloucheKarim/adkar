import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system.dart';
import '../../core/theme_service.dart';
import '../../core/utils.dart';
import '../../shared/scaffold_with_background.dart';
import '../home/widgets/vintage_floral_card.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _suggestions = [
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'لَا إِلَهَ إِلَّا اللَّهُ',
    'اللَّهُ أَكْبَرُ',
    'أَسْتَغْفِرُ اللَّهَ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    'اللَّهُمَّ صَلِّ عَلَى النَّبِيِّ',
  ];

  static const List<int> _targets = [33, 100, 1000, 0]; // 0 = ∞
  static const int _maxCustomTasbihat = 5;
  static const String _kCustomPrefsKey = 'tasbih_custom_suggestions';
  static const String _kHapticPrefsKey = 'tasbih_haptic_enabled';

  int _counter = 0;
  int _totalCounter = 0;
  int _target = 33;
  bool _hapticEnabled = true;
  List<String> _customSuggestions = [];
  late String _currentTasbih = _suggestions.first;

  late final AnimationController _beadController;

  @override
  void initState() {
    super.initState();
    _beadController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _loadCounter();
  }

  Future<void> _loadCounter() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCounter = prefs.getInt('tasbih_counter') ?? 0;
    final savedTotal = prefs.getInt('tasbih_total_counter') ?? 0;
    final savedTarget = prefs.getInt('tasbih_target') ?? 33;
    final savedCustom = prefs.getStringList(_kCustomPrefsKey) ?? const [];
    final savedHaptic = prefs.getBool(_kHapticPrefsKey) ?? true;
    final lastUpdated = prefs.getString('tasbih_last_updated');

    if (!mounted) return;
    setState(() {
      _totalCounter = savedTotal;
      _target = _targets.contains(savedTarget) ? savedTarget : 33;
      _hapticEnabled = savedHaptic;
      _customSuggestions = savedCustom
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .take(_maxCustomTasbihat)
          .toList();
    });

    if (lastUpdated != null) {
      final lastDate = DateTime.parse(lastUpdated);
      if (DateTime.now().difference(lastDate).inHours >= 24) {
        _reset();
      } else if (mounted) {
        setState(() => _counter = savedCounter);
      }
    }
  }

  Future<void> _saveCounter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tasbih_counter', _counter);
    await prefs.setInt('tasbih_total_counter', _totalCounter);
    await prefs.setInt('tasbih_target', _target);
    await prefs.setString(
      'tasbih_last_updated',
      DateTime.now().toIso8601String(),
    );
  }

  Future<void> _saveCustomSuggestions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kCustomPrefsKey, _customSuggestions);
  }

  Future<void> _showAddCustomDialog(bool isNightMode) async {
    if (_customSuggestions.length >= _maxCustomTasbihat) return;
    final controller = TextEditingController();
    final primaryColor = isNightMode
        ? const Color(0xFFF5F5DC)
        : const Color(0xFF5D4037);
    final secondaryColor = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.85)
        : const Color(0xFF8D6E63);

    final added = await showDialog<String>(
      context: context,
      builder: (dialogCtx) {
        String? errorText;
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: isNightMode
                      ? const Color(0xFF3A2423)
                      : const Color(0xFFFFFCF7),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFE6C98A),
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE6C98A).withValues(alpha: 0.22),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: Color(0xFFE6C98A),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'إضافة تسبيحة جديدة',
                          style: AppTypography.thuluth(
                            fontSize: 22,
                          ).copyWith(color: primaryColor),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: Color(0xFFE6C98A),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'يمكنكِ إضافة حتى $_maxCustomTasbihat تسبيحات خاصة (${_customSuggestions.length}/$_maxCustomTasbihat)',
                      textAlign: TextAlign.center,
                      style: AppTypography.arabic(fontSize: 12.5).copyWith(
                        color: secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      textDirection: TextDirection.rtl,
                      maxLength: 60,
                      style: AppTypography.arabic(fontSize: 16).copyWith(
                        color: primaryColor,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتبي الذكر أو التسبيحة…',
                        hintStyle: AppTypography.arabic(fontSize: 14).copyWith(
                          color: secondaryColor.withValues(alpha: 0.7),
                        ),
                        errorText: errorText,
                        filled: true,
                        fillColor: isNightMode
                            ? Colors.white.withValues(alpha: 0.05)
                            : const Color(0xFFFCF2F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFE6C98A),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: const Color(0xFFE6C98A)
                                .withValues(alpha: 0.55),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFC09D63),
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogCtx),
                          child: Text(
                            'إلغاء',
                            style: AppTypography.arabic(fontSize: 14).copyWith(
                              color: secondaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            final text = controller.text.trim();
                            if (text.isEmpty) {
                              setDialogState(
                                () => errorText = 'اكتبي الذكر أولاً',
                              );
                              return;
                            }
                            if (_suggestions.contains(text) ||
                                _customSuggestions.contains(text)) {
                              setDialogState(
                                () => errorText = 'هذا الذكر مضاف مسبقاً',
                              );
                              return;
                            }
                            Navigator.pop(dialogCtx, text);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC09D63),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'إضافة',
                            style: AppTypography.arabic(fontSize: 14).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    controller.dispose();

    if (added != null && mounted) {
      setState(() {
        _customSuggestions.add(added);
        _currentTasbih = added;
      });
      await _saveCustomSuggestions();
    }
  }

  void _removeCustomSuggestion(String item) {
    setState(() {
      _customSuggestions.remove(item);
      if (_currentTasbih == item) {
        _currentTasbih = _suggestions.first;
      }
    });
    _saveCustomSuggestions();
  }

  @override
  void dispose() {
    _beadController.dispose();
    super.dispose();
  }

  void _increment() {
    setState(() {
      _counter++;
      _totalCounter++;
    });
    if (_hapticEnabled) {
      if (_target > 0 && _counter == _target) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
    _saveCounter();
    _beadController.reset();
    _beadController.forward();
  }

  void _reset() {
    if (_hapticEnabled && _counter > 0) {
      HapticFeedback.selectionClick();
    }
    setState(() => _counter = 0);
    _saveCounter();
  }

  Future<void> _toggleHaptic() async {
    final next = !_hapticEnabled;
    setState(() => _hapticEnabled = next);
    if (next) {
      HapticFeedback.lightImpact();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHapticPrefsKey, next);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor = isNightMode
            ? const Color(0xFFF5F5DC)
            : const Color(0xFF5D4037);
        final secondaryColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.90)
            : const Color(0xFF8D6E63);
        final goalReached = _target > 0 && _counter >= _target;
        final ringProgress =
            _target > 0 ? (_counter / _target).clamp(0.0, 1.0) : 0.0;

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              'سَبْحَتِي'.preventOrphan(),
              style: AppTypography.thuluth(
                fontSize: 28,
              ).copyWith(color: primaryColor),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Tooltip(
                  message: _hapticEnabled
                      ? 'إيقاف الاهتزاز'
                      : 'تفعيل الاهتزاز',
                  child: Material(
                    color: isNightMode
                        ? const Color(0xFF2B1A19).withValues(alpha: 0.65)
                        : const Color(0xFFFFFCF7).withValues(alpha: 0.85),
                    shape: CircleBorder(
                      side: BorderSide(
                        color: const Color(0xFFE6C98A).withValues(
                          alpha: _hapticEnabled ? 0.72 : 0.35,
                        ),
                        width: 1.0,
                      ),
                    ),
                    child: InkWell(
                      onTap: _toggleHaptic,
                      customBorder: const CircleBorder(),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          _hapticEnabled
                              ? Icons.vibration_rounded
                              : Icons.phone_android_rounded,
                          size: 19,
                          color: _hapticEnabled
                              ? (isNightMode
                                  ? const Color(0xFFE6C98A)
                                  : const Color(0xFF9E783B))
                              : primaryColor.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: GestureDetector(
            onTap: _increment,
            behavior: HitTestBehavior.opaque,
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/divider.png',
                          width: 220,
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'تَسْبِيحَاتٌ تُرَدَّدُ بِهُدُوءٍ… وَمَعَ حُضُورِ الْقَلْبِ'
                              .preventOrphan(),
                          textAlign: TextAlign.center,
                          style: AppTypography.arabic(fontSize: 14).copyWith(
                            color: secondaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // الذكر المختار داخل الإطار الزهري الأصلي دون أي تشويه
                        VintageFloralCard(
                          isNightMode: isNightMode,
                          featured: true,
                          height: 100,
                          roseScale: 0.19,
                          onTap: _increment,
                          child: Text(
                            _currentTasbih,
                            textAlign: TextAlign.center,
                            style: AppTypography.arabic(fontSize: 23).copyWith(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // السبحة التفاعلية بالخرز الوردي واللؤلؤي
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // هالة ناعمة داخل دائرة السبحة
                            Container(
                              width: 174,
                              height: 174,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    (goalReached
                                            ? const Color(0xFF9AC5A2)
                                            : (isNightMode
                                                ? const Color(0xFFE6C98A)
                                                : const Color(0xFFF4C6D7)))
                                        .withValues(
                                      alpha: isNightMode ? 0.16 : 0.28,
                                    ),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            if (_target > 0)
                              SizedBox(
                                width: 176,
                                height: 176,
                                child: CircularProgressIndicator(
                                  value: ringProgress,
                                  strokeWidth: 2.5,
                                  backgroundColor: const Color(0xFFE6C98A)
                                      .withValues(alpha: 0.16),
                                  valueColor: AlwaysStoppedAnimation(
                                    goalReached
                                        ? const Color(0xFF6FA37A)
                                        : const Color(0xFFC99D62),
                                  ),
                                ),
                              ),
                            AnimatedBuilder(
                              animation: _beadController,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: (_counter + _beadController.value) *
                                      (2 * math.pi / 33),
                                  child: child,
                                );
                              },
                              child: SizedBox(
                                width: 250,
                                height: 250,
                                child: Stack(
                                  children: List.generate(33, (index) {
                                    final angle = (index * 2 * math.pi) / 33;
                                    final isMarker = index == 0;
                                    return Positioned(
                                      left: 125 + 106 * math.cos(angle) - 10,
                                      top: 125 + 106 * math.sin(angle) - 10,
                                      child: Container(
                                        width: isMarker ? 22 : 19,
                                        height: isMarker ? 22 : 19,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              isNightMode
                                                  ? const Color(0xFFEADCD5)
                                                  : const Color(0xFFFFF8FA),
                                              isMarker
                                                  ? const Color(0xFFE6C98A)
                                                  : (isNightMode
                                                      ? const Color(0xFF5D3A3E)
                                                      : const Color(
                                                          0xFFF2BFD2,
                                                        )),
                                            ],
                                            center: const Alignment(-0.3, -0.3),
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFE6C98A)
                                                .withValues(
                                              alpha: isMarker ? 0.95 : 0.72,
                                            ),
                                            width: isMarker ? 1.4 : 0.9,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: (isNightMode
                                                      ? Colors.black
                                                      : const Color(0xFFC98FA2))
                                                  .withValues(alpha: 0.16),
                                              blurRadius: 4,
                                              offset: const Offset(1, 2),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                            // العداد المركزي
                            TweenAnimationBuilder<double>(
                              key: ValueKey(_counter),
                              tween: Tween(begin: 1.0, end: 1.12),
                              duration: const Duration(milliseconds: 110),
                              curve: Curves.easeOut,
                              builder: (context, scale, child) {
                                return Transform.scale(
                                  scale: scale,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '$_counter',
                                        style: AppTypography.phonetic(
                                          fontSize: 48,
                                          fontWeight: FontWeight.w700,
                                          color: primaryColor,
                                        ).copyWith(
                                          height: 1.05,
                                          shadows: [
                                            Shadow(
                                              color: const Color(0xFFE6C98A)
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 10,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _target > 0
                                            ? (goalReached
                                                ? 'مَا شَاءَ اللَّهُ • تَمَّ الْعَدَدُ'
                                                : 'مِنْ $_target تَسْبِيحَةً')
                                            : 'تَسْبِيحَةً',
                                        style: AppTypography.arabic(
                                          fontSize: 13,
                                        ).copyWith(
                                          color: goalReached
                                              ? const Color(0xFF6FA37A)
                                              : secondaryColor,
                                          fontWeight: goalReached
                                              ? FontWeight.w700
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // شريط اختيار الهدف + زر إعادة الضبط الدائري
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ..._targets.map((t) {
                              final selected = _target == t;
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () {
                                    setState(() => _target = t);
                                    _saveCounter();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? (isNightMode
                                              ? const Color(0xFFE6C98A)
                                              : const Color(0xFFF6D9E4))
                                          : (isNightMode
                                              ? const Color(0xFF3A2423)
                                                  .withValues(alpha: 0.65)
                                              : Colors.white
                                                  .withValues(alpha: 0.80)),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: const Color(0xFFE6C98A)
                                            .withValues(
                                          alpha: selected ? 0.95 : 0.45,
                                        ),
                                        width: selected ? 1.2 : 0.9,
                                      ),
                                    ),
                                    child: Text(
                                      t == 0 ? '∞' : '$t',
                                      style: AppTypography.phonetic(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? (isNightMode
                                                ? const Color(0xFF2B1A19)
                                                : const Color(0xFF5D4037))
                                            : secondaryColor,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(width: 8),
                            Tooltip(
                              message: 'إعادة الضبط',
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _reset,
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isNightMode
                                        ? const Color(0xFF3A2423)
                                            .withValues(alpha: 0.65)
                                        : Colors.white.withValues(alpha: 0.82),
                                    border: Border.all(
                                      color: const Color(0xFFE6C98A)
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.refresh_rounded,
                                    color: Color(0xFFC09D63),
                                    size: 19,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // اختيار الذكر بكبسولات أنثوية واضحة ومحددة
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 13,
                              color: const Color(0xFFE6C98A)
                                  .withValues(alpha: 0.9),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'اخْتَارِي ذِكْرَكِ'.preventOrphan(),
                              style:
                                  AppTypography.arabic(fontSize: 15.5).copyWith(
                                color: primaryColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.auto_awesome,
                              size: 13,
                              color: const Color(0xFFE6C98A)
                                  .withValues(alpha: 0.9),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 9,
                          children: [
                            ..._suggestions.map((suggestion) {
                              final isSelected = suggestion == _currentTasbih;
                              return _buildSuggestionPill(
                                label: suggestion,
                                isSelected: isSelected,
                                isNightMode: isNightMode,
                                primaryColor: primaryColor,
                                onTap: () =>
                                    setState(() => _currentTasbih = suggestion),
                              );
                            }),
                            ..._customSuggestions.map((custom) {
                              final isSelected = custom == _currentTasbih;
                              return _buildSuggestionPill(
                                label: custom,
                                isSelected: isSelected,
                                isNightMode: isNightMode,
                                primaryColor: primaryColor,
                                onTap: () =>
                                    setState(() => _currentTasbih = custom),
                                onRemove: () => _removeCustomSuggestion(custom),
                              );
                            }),
                            // أيقونة + لإضافة حتى 5 تسبيحات خاصة
                            if (_customSuggestions.length < _maxCustomTasbihat)
                              Tooltip(
                                message:
                                    'إضافة تسبيحة (${_customSuggestions.length}/$_maxCustomTasbihat)',
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(22),
                                    onTap: () =>
                                        _showAddCustomDialog(isNightMode),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 13,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isNightMode
                                            ? const Color(0xFF3A2423)
                                                .withValues(alpha: 0.72)
                                            : const Color(0xFFFCEEF3),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: const Color(0xFFC09D63)
                                              .withValues(alpha: 0.75),
                                          width: 1.1,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.add_rounded,
                                            size: 18,
                                            color: Color(0xFFC09D63),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // بطاقة رصيد التسبيح الإجمالي
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isNightMode
                                ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
                                : const Color(0xFFFFFCF7).withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: const Color(0xFFE6C98A)
                                  .withValues(alpha: 0.65),
                              width: 1.1,
                            ),
                            boxShadow:
                                isNightMode ? null : AppColors.premiumShadow,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 14,
                                color: Color(0xFFC09D63),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'رَصِيدُكِ مِنَ التَّسْبِيحِ: ',
                                style:
                                    AppTypography.arabic(fontSize: 14).copyWith(
                                  color: secondaryColor,
                                ),
                              ),
                              Text(
                                '$_totalCounter',
                                style: AppTypography.phonetic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFC09D63),
                                ),
                              ),
                            ],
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

  Widget _buildSuggestionPill({
    required String label,
    required bool isSelected,
    required bool isNightMode,
    required Color primaryColor,
    required VoidCallback onTap,
    VoidCallback? onRemove,
  }) {
    final textColor = isSelected
        ? (isNightMode ? const Color(0xFF2B1A19) : const Color(0xFF5D4037))
        : primaryColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.fromLTRB(
            onRemove != null ? 8 : 14,
            8,
            14,
            8,
          ),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: isNightMode
                        ? const [
                            Color(0xFFE6C98A),
                            Color(0xFFD5AF70),
                          ]
                        : const [
                            Color(0xFFF6D9E4),
                            Color(0xFFF5E6CB),
                          ],
                  )
                : null,
            color: isSelected
                ? null
                : (isNightMode
                    ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
                    : Colors.white.withValues(alpha: 0.84)),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFFE6C98A).withValues(
                alpha: isSelected ? 0.95 : 0.45,
              ),
              width: isSelected ? 1.25 : 0.9,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFC99D62).withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.arabic(fontSize: 13.5).copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: textColor,
                ),
              ),
              if (onRemove != null) ...[
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: onRemove,
                  child: Icon(
                    Icons.close_rounded,
                    size: 15,
                    color: textColor.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
