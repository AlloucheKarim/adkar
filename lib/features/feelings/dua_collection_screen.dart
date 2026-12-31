import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design_system.dart';
import '../../core/theme_service.dart';
import '../../shared/scaffold_with_background.dart';
import '../../shared/share_card_sheet.dart';
import '../quran/presentation/widgets/mushaf_verse_rosette.dart';
import 'data/heart_duas_data.dart';

enum DuaCollectionMode { ruqyah, istikhara, kitabSunnah, bestDuaMethod }

/// شاشة عرض أنيقة وهادئة للرقية والشفاء، طلب الخيرة (الاستخارة)، وأدعية الكتاب والسنة.
class DuaCollectionScreen extends StatefulWidget {
  final DuaCollectionMode mode;

  const DuaCollectionScreen({super.key, required this.mode});

  @override
  State<DuaCollectionScreen> createState() => _DuaCollectionScreenState();
}

class _DuaCollectionScreenState extends State<DuaCollectionScreen> {
  String _filter = 'all'; // 'all' | 'quran' | 'sunnah'
  final Map<int, int> _progressCounts = {};

  String get _title => switch (widget.mode) {
        DuaCollectionMode.ruqyah => 'رُقْيَةٌ وَشِفَاءٌ',
        DuaCollectionMode.istikhara => 'طَلَبُ الْخِيرَةِ',
        DuaCollectionMode.kitabSunnah => 'أَدْعِيَةٌ مِنَ الْكِتَابِ وَالسُّنَّةِ',
        DuaCollectionMode.bestDuaMethod => 'أَحْسَنُ صِيغَةٍ فِي الدُّعَاءِ',
      };

  String get _subtitle => switch (widget.mode) {
        DuaCollectionMode.ruqyah => 'آياتٌ وأدعيةٌ صحيحةٌ للتحصينِ والشفاءِ بإذنِ اللهِ',
        DuaCollectionMode.istikhara => 'فوّضي أمركِ لله واطلبي الخيرَ منه سبحانه',
        DuaCollectionMode.kitabSunnah => 'جوامعُ الدعاءِ الموثّقةُ من القرآنِ والسنةِ',
        DuaCollectionMode.bestDuaMethod => 'ترتيبٌ مأثورٌ وآدابٌ رقيقةٌ تفتحُ أبوابَ الإجابةِ',
      };

  List<HeartDuaItem> get _filteredItems {
    if (widget.mode == DuaCollectionMode.ruqyah) {
      if (_filter == 'quran') {
        return HeartDuasData.ruqyahItems
            .where((e) => e.group == 'ruqyah_quran')
            .toList(growable: false);
      }
      if (_filter == 'sunnah') {
        return HeartDuasData.ruqyahItems
            .where((e) => e.group == 'ruqyah_sunnah')
            .toList(growable: false);
      }
      return HeartDuasData.ruqyahItems;
    }
    if (widget.mode == DuaCollectionMode.kitabSunnah) {
      if (_filter == 'quran') {
        return HeartDuasData.kitabSunnahDuas
            .where((e) => e.group == 'quran')
            .toList(growable: false);
      }
      if (_filter == 'sunnah') {
        return HeartDuasData.kitabSunnahDuas
            .where((e) => e.group == 'sunnah')
            .toList(growable: false);
      }
      return HeartDuasData.kitabSunnahDuas;
    }
    if (widget.mode == DuaCollectionMode.bestDuaMethod) {
      return HeartDuasData.bestDuaTemplates;
    }
    return const [HeartDuasData.istikharaDua];
  }

  void _copyItem(HeartDuaItem item) {
    Clipboard.setData(ClipboardData(text: '${item.text}\n— ${item.source}'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ الدعاء'),
        duration: Duration(seconds: 2),
      ),
    );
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
        final items = _filteredItems;

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              _title,
              style: AppTypography.thuluth(
                fontSize: 25,
              ).copyWith(color: primaryColor),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/divider.png',
                      width: 210,
                      height: 26,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        _subtitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.arabic(fontSize: 14).copyWith(
                          color: secondaryColor,
                        ),
                      ),
                    ),
                    if (widget.mode == DuaCollectionMode.ruqyah ||
                        widget.mode == DuaCollectionMode.kitabSunnah) ...[
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _FilterPill(
                            label: 'الكل',
                            selected: _filter == 'all',
                            isNightMode: isNightMode,
                            onTap: () => setState(() => _filter = 'all'),
                          ),
                          const SizedBox(width: 8),
                          _FilterPill(
                            label: 'القرآن الكريم',
                            selected: _filter == 'quran',
                            isNightMode: isNightMode,
                            onTap: () => setState(() => _filter = 'quran'),
                          ),
                          const SizedBox(width: 8),
                          _FilterPill(
                            label: 'السنة النبوية',
                            selected: _filter == 'sunnah',
                            isNightMode: isNightMode,
                            onTap: () => setState(() => _filter = 'sunnah'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                        children: [
                          if (widget.mode == DuaCollectionMode.istikhara) ...[
                            _IstikharaStepsCard(isNightMode: isNightMode),
                            const SizedBox(height: 14),
                          ],
                          if (widget.mode ==
                              DuaCollectionMode.bestDuaMethod) ...[
                            _BestDuaMethodCard(isNightMode: isNightMode),
                            const SizedBox(height: 14),
                            _BestDuaMomentsCard(isNightMode: isNightMode),
                            const SizedBox(height: 18),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    size: 13,
                                    color: Color(0xFFE6C98A),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'صِيَغٌ مَأْثُورَةٌ لِلْبَدْءِ وَالْخَتْمِ',
                                    style: AppTypography.arabic(fontSize: 15)
                                        .copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.auto_awesome,
                                    size: 13,
                                    color: Color(0xFFE6C98A),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          ...List.generate(items.length, (i) {
                            final item = items[i];
                            final currentCount = _progressCounts[i] ?? 0;
                            final isDone = currentCount >= item.recommendedCount;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _DuaCard(
                                item: item,
                                isNightMode: isNightMode,
                                primaryColor: primaryColor,
                                secondaryColor: secondaryColor,
                                currentCount: currentCount,
                                isDone: isDone,
                                showCounter:
                                    widget.mode == DuaCollectionMode.ruqyah &&
                                        item.recommendedCount > 1,
                                onCountTap: () {
                                  setState(() {
                                    _progressCounts[i] =
                                        isDone ? 0 : currentCount + 1;
                                  });
                                },
                                onCopy: () => _copyItem(item),
                                onShare: () => ShareCardSheet.show(
                                  context,
                                  text: item.text,
                                  sourceLabel: item.source,
                                  badgeLabel: switch (widget.mode) {
                                    DuaCollectionMode.ruqyah =>
                                      'رُقْيَةٌ وَشِفَاءٌ',
                                    DuaCollectionMode.istikhara =>
                                      'دُعَاءُ الِاسْتِخَارَةِ',
                                    DuaCollectionMode.kitabSunnah =>
                                      'دُعَاءٌ مَأْثُورٌ',
                                    DuaCollectionMode.bestDuaMethod =>
                                      'صِيغَةُ الدُّعَاءِ',
                                  },
                                ),
                              ),
                            );
                          }),
                          if (widget.mode == DuaCollectionMode.ruqyah) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isNightMode
                                    ? const Color(0xFF3A2424)
                                        .withValues(alpha: 0.56)
                                    : const Color(0xFFFDF2F4)
                                        .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFFE6C98A)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.spa_outlined,
                                    size: 18,
                                    color: isNightMode
                                        ? const Color(0xFFE6C98A)
                                        : const Color(0xFF9C5B6E),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      HeartDuasData.ruqyahWellnessNote,
                                      style: AppTypography.arabic(
                                        fontSize: 13.5,
                                      ).copyWith(
                                        color: primaryColor.withValues(
                                          alpha: 0.90,
                                        ),
                                        height: 1.65,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isNightMode;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.isNightMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: isNightMode
                      ? const [Color(0xFFE6C98A), Color(0xFFD4AC6D)]
                      : const [Color(0xFFF6D9E4), Color(0xFFF4E4C8)],
                )
              : null,
          color: selected
              ? null
              : (isNightMode
                  ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
                  : Colors.white.withValues(alpha: 0.80)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE6C98A).withValues(
              alpha: selected ? 0.95 : 0.45,
            ),
          ),
        ),
        child: Text(
          label,
          style: AppTypography.arabic(fontSize: 12.5).copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isNightMode
                    ? const Color(0xFF2B1A19)
                    : const Color(0xFF5D4037))
                : (isNightMode
                    ? const Color(0xFFF5F5DC)
                    : const Color(0xFF5D4037)),
          ),
        ),
      ),
    );
  }
}

class _IstikharaStepsCard extends StatelessWidget {
  final bool isNightMode;

  const _IstikharaStepsCard({required this.isNightMode});

  @override
  Widget build(BuildContext context) {
    final textColor = isNightMode
        ? const Color(0xFFF5F5DC)
        : const Color(0xFF5D4037);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isNightMode
            ? const LinearGradient(
                colors: [Color(0xFF422827), Color(0xFF2B1A19)],
              )
            : const LinearGradient(
                colors: [Color(0xFFFCECF2), Color(0xFFFFFCF7)],
              ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE6C98A).withValues(alpha: 0.65),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 14,
                color: Color(0xFFC09D63),
              ),
              const SizedBox(width: 8),
              Text(
                'كيف تصلّين الاستخارة؟',
                style: AppTypography.arabic(fontSize: 15).copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFC09D63),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(HeartDuasData.istikharaSteps.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE6C98A).withValues(alpha: 0.22),
                      border: Border.all(
                        color: const Color(0xFFE6C98A).withValues(alpha: 0.7),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: AppTypography.phonetic(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFC09D63),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      HeartDuasData.istikharaSteps[i],
                      style: AppTypography.arabic(fontSize: 13.5).copyWith(
                        color: textColor,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BestDuaMethodCard extends StatelessWidget {
  final bool isNightMode;

  const _BestDuaMethodCard({required this.isNightMode});

  @override
  Widget build(BuildContext context) {
    final textColor = isNightMode
        ? const Color(0xFFF5F5DC)
        : const Color(0xFF5D4037);
    final mutedColor = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.85)
        : const Color(0xFF8D6E63);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isNightMode
            ? const LinearGradient(
                colors: [Color(0xFF422827), Color(0xFF2B1A19)],
              )
            : const LinearGradient(
                colors: [Color(0xFFFCECF2), Color(0xFFFFFCF7)],
              ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE6C98A).withValues(alpha: 0.65),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 14,
                color: Color(0xFFC09D63),
              ),
              const SizedBox(width: 8),
              Text(
                'ترتيبُ الدعاءِ المستجابِ بإذنِ اللهِ',
                style: AppTypography.arabic(fontSize: 15).copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFC09D63),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(HeartDuasData.bestDuaMethodSteps.length, (i) {
            final step = HeartDuasData.bestDuaMethodSteps[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE6C98A).withValues(alpha: 0.22),
                      border: Border.all(
                        color: const Color(0xFFE6C98A).withValues(alpha: 0.72),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: AppTypography.phonetic(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFC09D63),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: AppTypography.arabic(fontSize: 14).copyWith(
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        Text(
                          step.body,
                          style: AppTypography.arabic(fontSize: 12.5).copyWith(
                            color: mutedColor,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BestDuaMomentsCard extends StatelessWidget {
  final bool isNightMode;

  const _BestDuaMomentsCard({required this.isNightMode});

  @override
  Widget build(BuildContext context) {
    final textColor = isNightMode
        ? const Color(0xFFF5F5DC)
        : const Color(0xFF5D4037);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
            : const Color(0xFFFFFCF8).withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE6C98A).withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: Color(0xFFC09D63),
              ),
              const SizedBox(width: 8),
              Text(
                'أوقاتٌ يُرجى فيها الإجابة',
                style: AppTypography.arabic(fontSize: 14.5).copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFC09D63),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: HeartDuasData.bestDuaMoments.map((moment) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isNightMode
                      ? const Color(0xFF472C2B).withValues(alpha: 0.65)
                      : const Color(0xFFFCEEF3),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFE6C98A).withValues(alpha: 0.48),
                  ),
                ),
                child: Text(
                  moment,
                  style: AppTypography.arabic(fontSize: 12.5).copyWith(
                    color: textColor,
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  final HeartDuaItem item;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final int currentCount;
  final bool isDone;
  final bool showCounter;
  final VoidCallback onCountTap;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  const _DuaCard({
    required this.item,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.currentCount,
    required this.isDone,
    required this.showCounter,
    required this.onCountTap,
    required this.onCopy,
    required this.onShare,
  });

  static String _toArabicDigits(int number) {
    const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = number.toString();
    for (var i = 0; i < western.length; i++) {
      result = result.replaceAll(western[i], arabic[i]);
    }
    return result;
  }

  Widget _buildDecoratedText({
    required HeartDuaItem item,
    required bool isQuran,
    required bool isNightMode,
    required Color primaryColor,
  }) {
    final baseStyle = isQuran
        ? AppTypography.scheherazade(
            fontSize: 22,
            color: primaryColor,
          ).copyWith(height: 1.95)
        : AppTypography.arabic(fontSize: 18).copyWith(
            color: primaryColor,
            height: 1.85,
          );

    if (!item.text.contains('۝')) {
      return Text(
        item.text,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: baseStyle,
      );
    }

    final parts = item.text.split('۝');
    final match = RegExp(r':\s*(\d+)(?:\s*-\s*(\d+))?').firstMatch(item.source);
    final startVerse =
        match != null ? int.tryParse(match.group(1)!) : null;
    final endVerse = match != null && match.group(2) != null
        ? int.tryParse(match.group(2)!)
        : null;
    final isFatiha = item.source.contains('الفاتحة');
    final startsWithSeparateBasmala = !isFatiha &&
        parts.first.trim().startsWith('بِسْمِ اللَّهِ الرَّحْمَ');

    final spans = <InlineSpan>[];
    var currentVerse = startVerse;

    for (var i = 0; i < parts.length; i++) {
      var seg = parts[i].trim();
      final isLast = i == parts.length - 1;
      // إزالة النقطة الزائدة في نهاية الآية قبل زخرفة الرقم فقط للعرض النظيف
      if (isLast && endVerse != null && seg.endsWith('.')) {
        seg = seg.substring(0, seg.length - 1).trim();
      }
      if (seg.isEmpty) continue;

      spans.add(TextSpan(text: seg));

      final isSeparateBasmalaSeg = i == 0 && startsWithSeparateBasmala;
      if (isSeparateBasmalaSeg) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                Icons.auto_awesome,
                size: 13,
                color: isNightMode
                    ? const Color(0xFFDAB47B)
                    : const Color(0xFFB98B52),
              ),
            ),
          ),
        );
        continue;
      }

      if (!isLast || endVerse != null) {
        if (currentVerse != null) {
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: MushafVerseRosetteMarker(
                  digitText: _toArabicDigits(currentVerse),
                  size: 21,
                  isDarkPage: isNightMode,
                ),
              ),
            ),
          );
          currentVerse++;
        } else {
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Icon(
                  Icons.auto_awesome,
                  size: 13,
                  color: isNightMode
                      ? const Color(0xFFDAB47B)
                      : const Color(0xFFB98B52),
                ),
              ),
            ),
          );
        }
      }
    }

    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isQuran = item.group == 'quran' || item.group == 'ruqyah_quran';

    return Container(
      decoration: BoxDecoration(
        color: isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.62)
            : const Color(0xFFFFFCF8).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE6C98A).withValues(
            alpha: isNightMode ? 0.48 : 0.68,
          ),
          width: 1.1,
        ),
        boxShadow: isNightMode ? null : AppColors.premiumShadow,
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE6C98A).withValues(alpha: 0.24),
            width: 0.7,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.title != null) ...[
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 13,
                    color: Color(0xFFC09D63),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.title!,
                      style: AppTypography.arabic(fontSize: 15).copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFC09D63),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isQuran
                          ? const Color(0xFFFCEEF3).withValues(
                              alpha: isNightMode ? 0.16 : 0.9,
                            )
                          : const Color(0xFFE7F0E9).withValues(
                              alpha: isNightMode ? 0.16 : 0.9,
                            ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.source,
                      style: AppTypography.arabic(fontSize: 10.5).copyWith(
                        color: secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            _buildDecoratedText(
              item: item,
              isQuran: isQuran,
              isNightMode: isNightMode,
              primaryColor: primaryColor,
            ),
            if (item.note != null && item.note!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.note!,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTypography.uiBody(
                  fontSize: 12,
                  color: secondaryColor.withValues(alpha: 0.92),
                ).copyWith(height: 1.5),
              ),
            ],
            const SizedBox(height: 10),
            Divider(
              height: 1,
              color: const Color(0xFFE6C98A).withValues(alpha: 0.25),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                if (showCounter)
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: onCountTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDone
                            ? const Color(0xFF6FA37A).withValues(alpha: 0.20)
                            : const Color(0xFFE6C98A).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDone
                              ? const Color(0xFF6FA37A)
                              : const Color(0xFFC09D63),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDone
                                ? Icons.check_rounded
                                : Icons.touch_app_outlined,
                            size: 15,
                            color: isDone
                                ? const Color(0xFF6FA37A)
                                : const Color(0xFFC09D63),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '$currentCount/${item.recommendedCount}',
                            style: AppTypography.phonetic(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDone
                                  ? const Color(0xFF6FA37A)
                                  : const Color(0xFFC09D63),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Text(
                    item.source,
                    style: AppTypography.arabic(fontSize: 11.5).copyWith(
                      color: secondaryColor,
                    ),
                  ),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'نسخ',
                  icon: const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: Color(0xFFC09D63),
                  ),
                  onPressed: onCopy,
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'مشاركة',
                  icon: const Icon(
                    Icons.share_outlined,
                    size: 18,
                    color: Color(0xFFC09D63),
                  ),
                  onPressed: onShare,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
