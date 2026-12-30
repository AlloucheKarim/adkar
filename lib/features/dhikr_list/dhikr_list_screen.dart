import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../core/design_system.dart';
import '../../core/models.dart';
import '../../core/repository.dart';
import '../../shared/scaffold_with_background.dart';
import '../dhikr_detail/dhikr_detail_screen.dart';
import '../../core/progress_service.dart';
import '../../core/transitions.dart';
import '../../core/theme_service.dart';
import '../../core/utils.dart';
import 'surat_al_mulk_screen.dart';

class DhikrListScreen extends StatefulWidget {
  final DhikrCategory category;
  final String title;

  const DhikrListScreen({
    super.key,
    required this.category,
    required this.title,
  });

  @override
  State<DhikrListScreen> createState() => _DhikrListScreenState();
}

class _DhikrListScreenState extends State<DhikrListScreen> {
  late List<Dhikr> adhkars;
  final Set<String> completedIds = {};
  double fontSizeMultiplier = 1.0;
  bool isShortMode = false;
  final List<String> _completionHistory = [];

  @override
  void initState() {
    super.initState();
    adhkars = DhikrRepository.getByCategory(widget.category);
    // Load existing progress
    completedIds.addAll(
      ProgressService().completedIds.intersection(
        adhkars.map((d) => d.id).toSet(),
      ),
    );
  }

  void _handleCompleted(String id) async {
    // On attend un court instant pour que l'utilisateur voit "تم بحمد الله"
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      setState(() {
        completedIds.add(id);
        _completionHistory.add(id);
      });
      ProgressService().markCompleted(id);
    }
  }

  void _undoLastCompleted() {
    if (_completionHistory.isNotEmpty) {
      final lastId = _completionHistory.removeLast();
      setState(() {
        completedIds.remove(lastId);
      });
      ProgressService().unmarkCompleted(lastId);
    }
  }

  void _resetProgress() {
    setState(() {
      for (var dhikr in adhkars) {
        completedIds.remove(dhikr.id);
        ProgressService().unmarkCompleted(dhikr.id);
      }
      _completionHistory.clear();
    });
    // Haptic removed
  }

  void _zoomIn() {
    setState(() {
      if (fontSizeMultiplier < 1.3) fontSizeMultiplier += 0.3;
    });
    // Haptic removed
  }

  void _zoomOut() {
    setState(() {
      if (fontSizeMultiplier > 0.71) fontSizeMultiplier -= 0.3;
    });
    // Haptic removed
  }

  void _toggleNightMode() {
    ThemeService().toggle();
    // Haptic removed
  }

  void _toggleShortMode() {
    setState(() {
      isShortMode = !isShortMode;
    });
    // Haptic removed
  }

  @override
  Widget build(BuildContext context) {
    // Filter adhkars based on mode
    final currentAdhkars = isShortMode
        ? adhkars.where((d) => d.isEssential).toList()
        : adhkars;

    double progress = currentAdhkars.isEmpty
        ? 0
        : completedIds
                  .where((id) => currentAdhkars.any((d) => d.id == id))
                  .length /
              currentAdhkars.length;
    final visibleAdhkars = currentAdhkars
        .where((d) => !completedIds.contains(d.id))
        .toList();

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;

        return ScaffoldWithBackground(
          appBar: AppBar(
            toolbarHeight: isShortMode ? 54 : 46,
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title.preventOrphan(),
                  style: AppTypography.header(fontSize: 21).copyWith(
                    color: isNightMode
                        ? const Color(0xFFF5F5DC)
                        : const Color(0xFF5D4037),
                    height: 1.15,
                  ),
                ),
                if (isShortMode)
                  Text(
                    'أَدْوَمُهَا وَإِنْ قَلَّ'.preventOrphan(),
                    style: AppTypography.arabic(fontSize: 12).copyWith(
                      color: const Color(0xFFC09D63),
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                    ),
                  ),
              ],
            ),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            leading: BackButton(
              color: isNightMode
                  ? const Color(0xFFF5F5DC)
                  : const Color(0xFF5D4037),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(38),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildActionButton(
                        icon: isNightMode ? Icons.light_mode : Icons.dark_mode,
                        onPressed: _toggleNightMode,
                        tooltip: 'وضع القراءة',
                        color: const Color(0xFFC09D63),
                      ),
                      if (widget.category == DhikrCategory.morning ||
                          widget.category == DhikrCategory.evening) ...[
                        const SizedBox(width: 6),
                        _buildActionButton(
                          icon: isShortMode
                              ? Icons.auto_awesome
                              : Icons.auto_awesome_outlined,
                          onPressed: _toggleShortMode,
                          tooltip: 'أذكار مختصرة',
                          color: isShortMode
                              ? Colors.orangeAccent
                              : const Color(0xFFC09D63),
                        ),
                      ],
                      if (widget.category == DhikrCategory.sleep) ...[
                        const SizedBox(width: 6),
                        _buildActionButton(
                          icon: Icons.auto_stories_outlined,
                          onPressed: () {
                            Navigator.push(
                              context,
                              BookPageRoute(page: const SuratAlMulkScreen()),
                            );
                          },
                          tooltip: 'سورة الملك',
                          color: const Color(0xFFC09D63),
                        ),
                      ],
                      const SizedBox(width: 6),
                      _buildActionButton(
                        icon: Icons.replay,
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('إِعَادَةُ ضَبْطِ التَّقَدُّمِ'),
                              content: const Text(
                                'هَلْ أَنْتِ مُتَأَكِّدَةٌ مِنْ رَغْبَتِكِ فِي إِعَادَةِ ضَبْطِ التَّقَدُّمِ لِهَذِهِ الْفِئَةِ؟',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text(
                                    'إِلْغَاءٌ',
                                    style: TextStyle(
                                      color: Color(0xFF8D6E63),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    _resetProgress();
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    'إِعَادَةُ الضَّبْطِ',
                                    style: TextStyle(
                                      color: Color(0xFFC09D63),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        tooltip: 'إِعَادَةُ ضَبْطِ التَّقَدُّمِ',
                        color: const Color(0xFFC09D63),
                      ),
                      const SizedBox(width: 6),
                      _buildActionButton(
                        icon: Icons.zoom_out,
                        onPressed: _zoomOut,
                        tooltip: 'تصغير الخط',
                        color: const Color(0xFFC09D63),
                      ),
                      _buildActionButton(
                        icon: Icons.zoom_in,
                        onPressed: _zoomIn,
                        tooltip: 'تكبير الخط',
                        color: const Color(0xFFC09D63),
                      ),
                      const SizedBox(width: 6),
                      _buildActionButton(
                        icon: Icons.undo_rounded,
                        onPressed: _completionHistory.isEmpty
                            ? null
                            : _undoLastCompleted,
                        tooltip: 'تراجع عن الذكر الأخير',
                        color: _completionHistory.isEmpty
                            ? Colors.grey.withValues(alpha: 0.45)
                            : const Color(0xFFC09D63),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: Stack(
            children: [
              if (visibleAdhkars.isEmpty && progress == 1.0)
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 1500),
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'نَفَعَكِ اللَّهُ بِذِكْرِهِ'.preventOrphan(),
                              style: AppTypography.arabic(fontSize: 28)
                                  .copyWith(
                                    color: isNightMode
                                        ? const Color(0xFFF5F5DC)
                                        : const Color(0xFF8D6E63),
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 30),
                            IconButton(
                              icon: const Icon(
                                Icons.replay_rounded,
                                size: 50,
                                color: Color(0xFFC09D63),
                              ),
                              onPressed: _resetProgress,
                              tooltip: 'إعادة القراءة',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                )
              else
                ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    10 +
                        (6 * math.max(0.0, fontSizeMultiplier - 1.0))
                            .toDouble(),
                    12,
                    24,
                  ),
                  itemCount: visibleAdhkars.length,
                  itemBuilder: (context, index) {
                    final dhikr = visibleAdhkars[index];
                    return _DhikrCard(
                      key: ValueKey(dhikr.id),
                      dhikr: dhikr,
                      dhikrList: visibleAdhkars,
                      dhikrIndex: index,
                      category: widget.category,
                      onCompleted: () => _handleCompleted(dhikr.id),
                      fontSizeMultiplier: fontSizeMultiplier,
                      isNightMode: isNightMode,
                    );
                  },
                ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                    height: 4,
                    width: MediaQuery.of(context).size.width * progress,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6C98A),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE6C98A).withValues(alpha: 0.5),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
    required Color color,
  }) {
    return IconButton(
      icon: Icon(icon, size: 20, color: color),
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
      padding: EdgeInsets.zero,
    );
  }
}

class _DhikrCard extends StatefulWidget {
  final Dhikr dhikr;
  final List<Dhikr> dhikrList;
  final int dhikrIndex;
  final DhikrCategory category;
  final VoidCallback onCompleted;
  final double fontSizeMultiplier;
  final bool isNightMode;

  const _DhikrCard({
    super.key,
    required this.dhikr,
    required this.dhikrList,
    required this.dhikrIndex,
    required this.category,
    required this.onCompleted,
    required this.fontSizeMultiplier,
    required this.isNightMode,
  });

  @override
  State<_DhikrCard> createState() => _DhikrCardState();
}

enum LanguageMode { arabic, english, french, phonetic }

class _DhikrCardState extends State<_DhikrCard> {
  late int currentCount;
  bool isCompleted = false;
  LanguageMode languageMode = LanguageMode.arabic;

  @override
  void initState() {
    super.initState();
    currentCount = widget.dhikr.repetitions;
    isCompleted = currentCount == 0;
  }

  void _decrementCount() {
    if (currentCount > 0) {
      setState(() {
        currentCount--;
      });
      // Haptic removed

      if (currentCount == 0) {
        setState(() {
          isCompleted = true;
        });
        // Haptic removed
        widget.onCompleted(); // Notifier le parent
      }
    }
  }

  void _toggleLanguage() {
    setState(() {
      if (languageMode == LanguageMode.arabic) {
        // Sauter la phonétique si elle est vide
        if (widget.dhikr.phoneticText.isEmpty) {
          languageMode = LanguageMode.french;
        } else {
          languageMode = LanguageMode.phonetic;
        }
      } else if (languageMode == LanguageMode.phonetic) {
        languageMode = LanguageMode.french;
      } else if (languageMode == LanguageMode.french) {
        languageMode = LanguageMode.english;
      } else {
        languageMode = LanguageMode.arabic;
      }
    });
    // Haptic removed
  }

  String _getDisplayText() {
    switch (languageMode) {
      case LanguageMode.english:
        return widget.dhikr.englishText;
      case LanguageMode.french:
        return widget.dhikr.frenchText;
      case LanguageMode.phonetic:
        return widget.dhikr.phoneticText.isEmpty 
            ? "Transcription en cours..." 
            : widget.dhikr.phoneticText;
      case LanguageMode.arabic:
        return widget.dhikr.arabicText.preventOrphan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isNightMode
        ? const Color(0xFFF5F5DC) // Blanc écru
        : const Color(0xFF5D4037);

    final accentColor = const Color(0xFFE6C98A);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: widget.isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.62)
            : const Color(0xFFFCF7F4).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.isNightMode
              ? const Color(0xFFE6C98A).withValues(alpha: 0.62)
              : const Color(0xFFC9A66B).withValues(alpha: 0.78),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.isNightMode
                ? Colors.black.withValues(alpha: 0.22)
                : const Color(0xFFC09D63).withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: widget.isNightMode
                ? const Color(0xFFE6C98A).withValues(alpha: 0.22)
                : const Color(0xFFE6C98A).withValues(alpha: 0.45),
            width: 0.75,
          ),
        ),
        child: InkWell(
          onTap: isCompleted ? null : _decrementCount,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              14 * widget.fontSizeMultiplier,
              14 * widget.fontSizeMultiplier,
              14 * widget.fontSizeMultiplier,
              12 * widget.fontSizeMultiplier,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  _getDisplayText(),
                  textAlign: TextAlign.center,
                  style: (languageMode == LanguageMode.arabic
                          ? AppTypography.arabic(
                              fontSize: 21 * widget.fontSizeMultiplier,
                            )
                          : languageMode == LanguageMode.phonetic
                              ? AppTypography.phonetic(
                                  fontSize: 17 * widget.fontSizeMultiplier,
                                  fontWeight: FontWeight.w500,
                                )
                              : AppTypography.uiBody(
                                  fontSize: 15.5 * widget.fontSizeMultiplier,
                                ))
                          .copyWith(
                            color: isCompleted
                                ? (widget.isNightMode
                                      ? Colors.white38
                                      : Colors.grey)
                                : textColor,
                            height: languageMode == LanguageMode.arabic
                                ? 1.48
                                : 1.32,
                          ),
                ),
                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.push(
                          context,
                          BookPageRoute(
                            page: DhikrDetailScreen(
                              dhikr: widget.dhikr,
                              dhikrList: widget.dhikrList,
                              initialIndex: widget.dhikrIndex,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.72),
                            width: 0.9,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'فضل الذكر',
                              style: AppTypography.arabic(fontSize: 11.5).copyWith(
                                color: widget.isNightMode
                                    ? accentColor
                                    : const Color(0xFF7D5F57),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(
                              Icons.auto_stories_outlined,
                              size: 15,
                              color: widget.isNightMode
                                  ? accentColor
                                  : const Color(0xFFA0793C),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    isCompleted
                        ? Text(
                            'تم بحمد الله',
                            style: AppTypography.header(fontSize: 12).copyWith(
                              color: widget.isNightMode
                                  ? accentColor
                                  : const Color(0xFF8D6E63),
                            ),
                          )
                        : SizedBox(
                            width: 36,
                            height: 36,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/counter_badge.png',
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.contain,
                                  color: widget.isNightMode ? accentColor : null,
                                ),
                                Text(
                                  '$currentCount',
                                  style: AppTypography.header(fontSize: 13.5)
                                      .copyWith(
                                        color: widget.isNightMode
                                            ? Colors.black87
                                            : const Color(0xFF8D6E63),
                                      ),
                                ),
                              ],
                            ),
                          ),
                    const SizedBox(width: 10),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _toggleLanguage,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.72),
                            width: 0.9,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'ترجمة',
                              style: AppTypography.arabic(fontSize: 11.5).copyWith(
                                color: widget.isNightMode
                                    ? accentColor
                                    : const Color(0xFF7D5F57),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(
                              Icons.translate_rounded,
                              size: 15,
                              color: widget.isNightMode
                                  ? accentColor
                                  : const Color(0xFFA0793C),
                            ),
                          ],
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
