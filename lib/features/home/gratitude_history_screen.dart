import 'package:flutter/material.dart';

import '../../core/app_image_helper.dart';
import '../../core/design_system.dart';
import '../../core/gratitude_service.dart';
import '../../core/theme_service.dart';
import '../../shared/scaffold_with_background.dart';

class GratitudeHistoryScreen extends StatefulWidget {
  const GratitudeHistoryScreen({super.key});

  @override
  State<GratitudeHistoryScreen> createState() => _GratitudeHistoryScreenState();
}

class _GratitudeHistoryScreenState extends State<GratitudeHistoryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  Widget _staggered(int index, Widget child) {
    final start = (index * 0.08).clamp(0.0, 0.50);
    final end = (start + 0.45).clamp(0.0, 1.0);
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

  void _confirmDelete(BuildContext context, String dateStr) {
    final isNightMode = ThemeService().isNightMode;
    final primaryColor =
        isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF5D4037);
    final secondaryColor = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.90)
        : const Color(0xFF8D6E63);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: isNightMode
                ? const Color(0xFF33201E)
                : const Color(0xFFFFFCF8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(
                color: const Color(0xFFE6C98A).withValues(alpha: 0.55),
                width: 1.0,
              ),
            ),
            title: Text(
              'حَذْفُ الْخَاطِرَةِ',
              textAlign: TextAlign.center,
              style: AppTypography.header(
                fontSize: 20,
                color: primaryColor,
              ),
            ),
            content: Text(
              'هَلْ أَنْتِ مُتَأَكِّدَةٌ مِنْ حَذْفِ خَاطِرَةِ ${GratitudeService.formatArabicDate(dateStr)}؟',
              textAlign: TextAlign.center,
              style: AppTypography.arabic(
                fontSize: 16,
                color: secondaryColor,
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'إِلْغَاءٌ',
                  style: AppTypography.uiBody(
                    color: primaryColor.withValues(alpha: 0.70),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  await GratitudeService().deleteEntry(dateStr);
                  if (!context.mounted) return;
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
                            color: const Color(0xFFE6C98A)
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        content: Text(
                          'تَمَّ حَذْفُ الْخَاطِرَةِ بِنَجَاحٍ',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: AppTypography.uiBody(
                            fontSize: 14,
                            color: const Color(0xFFFFFBF3),
                          ),
                        ),
                      ),
                    );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isNightMode
                      ? const Color(0xFF8A4A52)
                      : const Color(0xFF9E5A62),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'حَذْفٌ',
                  style: AppTypography.uiBody(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFullImage(BuildContext context, String imagePath) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.80),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(18),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFE6C98A).withValues(alpha: 0.55),
                    width: 1.2,
                  ),
                ),
                child: AppImageHelper.buildWidget(
                  imagePath,
                  fit: BoxFit.contain,
                  borderRadius: BorderRadius.circular(19),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Material(
                color: Colors.black.withValues(alpha: 0.55),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
            ? const Color(0xFFE6C98A).withValues(alpha: 0.88)
            : const Color(0xFF8D6E63);
        final goldOuter = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.52)
            : const Color(0xFFC9A66B).withValues(alpha: 0.62);
        final goldInner = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.16)
            : const Color(0xFFE6C98A).withValues(alpha: 0.34);

        final reversedEntries = GratitudeService().entries.reversed.toList();
        final totalPhotos = reversedEntries.fold<int>(
          0,
          (sum, e) => sum + e.imagePaths.length,
        );

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              'سِجِلُّ الِامْتِنَانِ',
              style: AppTypography.thuluth(fontSize: 27).copyWith(
                color: primaryColor,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/divider.png',
                      width: 210,
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: reversedEntries.isEmpty
                          ? _EmptyHistoryState(
                              isNightMode: isNightMode,
                              primaryColor: primaryColor,
                              secondaryColor: secondaryColor,
                              goldOuter: goldOuter,
                              goldInner: goldInner,
                              onWriteNow: () => Navigator.pop(context),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                              itemCount: reversedEntries.length + 1,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  return _staggered(
                                    0,
                                    _HistorySummaryCard(
                                      daysCount: reversedEntries.length,
                                      photosCount: totalPhotos,
                                      isNightMode: isNightMode,
                                      primaryColor: primaryColor,
                                      secondaryColor: secondaryColor,
                                      goldOuter: goldOuter,
                                      goldInner: goldInner,
                                    ),
                                  );
                                }
                                final entry = reversedEntries[index - 1];
                                return _staggered(
                                  index,
                                  _HistoryEntryCard(
                                    entry: entry,
                                    isNightMode: isNightMode,
                                    primaryColor: primaryColor,
                                    secondaryColor: secondaryColor,
                                    goldOuter: goldOuter,
                                    goldInner: goldInner,
                                    onDelete: () =>
                                        _confirmDelete(context, entry.date),
                                    onImageTap: (path) =>
                                        _showFullImage(context, path),
                                  ),
                                );
                              },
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

class _HistorySummaryCard extends StatelessWidget {
  final int daysCount;
  final int photosCount;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final Color goldOuter;
  final Color goldInner;

  const _HistorySummaryCard({
    required this.daysCount,
    required this.photosCount,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.goldOuter,
    required this.goldInner,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
            : const Color(0xFFFFFCF7).withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: goldOuter, width: 1.15),
        boxShadow: isNightMode
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFFC9A66B).withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: goldInner, width: 0.7),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: isNightMode
                              ? const Color(0xFFE6C98A)
                              : const Color(0xFFB58E4E),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'بِالشُّكْرِ تَدُومُ النِّعَمُ',
                          style: AppTypography.header(
                            fontSize: 16.5,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'حَدِيقَةُ ذِكْرَيَاتِكِ وَلَحَظَاتِكِ السَّعِيدَةِ',
                      style: AppTypography.uiBody(
                        fontSize: 12.5,
                        color: secondaryColor.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _StatPill(
                value: '$daysCount',
                label: 'خَاطِرَةً',
                isNightMode: isNightMode,
                primaryColor: primaryColor,
                goldOuter: goldOuter,
              ),
              const SizedBox(width: 8),
              _StatPill(
                value: '$photosCount',
                label: 'صُوَرٍ',
                isNightMode: isNightMode,
                primaryColor: primaryColor,
                goldOuter: goldOuter,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String value;
  final String label;
  final bool isNightMode;
  final Color primaryColor;
  final Color goldOuter;

  const _StatPill({
    required this.value,
    required this.label,
    required this.isNightMode,
    required this.primaryColor,
    required this.goldOuter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.12)
            : const Color(0xFFF7ECDA).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: goldOuter.withValues(alpha: 0.45),
          width: 0.8,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.phonetic(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ).copyWith(height: 1.1),
          ),
          Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 10.5,
              color: isNightMode
                  ? const Color(0xFFE6C98A)
                  : const Color(0xFF8B652E),
            ).copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _HistoryEntryCard extends StatelessWidget {
  final GratitudeEntry entry;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final Color goldOuter;
  final Color goldInner;
  final VoidCallback onDelete;
  final ValueChanged<String> onImageTap;

  const _HistoryEntryCard({
    required this.entry,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.goldOuter,
    required this.goldInner,
    required this.onDelete,
    required this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = GratitudeService.isToday(entry.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.54)
            : const Color(0xFFFFFCF8).withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: goldOuter.withValues(alpha: isToday ? 0.82 : 0.55),
          width: isToday ? 1.25 : 1.0,
        ),
        boxShadow: isNightMode
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFFC9A66B).withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: goldInner, width: 0.7),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isNightMode
                          ? const Color(0xFFE6C98A).withValues(alpha: 0.14)
                          : const Color(0xFFF6EBDA).withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 12.5,
                          color: isNightMode
                              ? const Color(0xFFE6C98A)
                              : const Color(0xFFB58E4E),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          GratitudeService.formatArabicDate(entry.date),
                          style: AppTypography.uiBody(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isNightMode
                                ? const Color(0xFFE6C98A)
                                : const Color(0xFF7A5626),
                          ).copyWith(height: 1.2),
                        ),
                      ],
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isNightMode
                            ? const Color(0xFF4F6B54).withValues(alpha: 0.42)
                            : const Color(0xFFDDEADE).withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'الْيَوْمَ',
                        style: AppTypography.uiBody(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isNightMode
                              ? const Color(0xFFBBD9C0)
                              : const Color(0xFF4A7152),
                        ).copyWith(height: 1.2),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onDelete,
                      customBorder: const CircleBorder(),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: isNightMode
                              ? const Color(0xFFD49AA0).withValues(alpha: 0.85)
                              : const Color(0xFF9E5A62).withValues(alpha: 0.80),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (entry.content.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                entry.content,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: AppTypography.arabic(
                  fontSize: 17.5,
                  color: primaryColor,
                ).copyWith(height: 1.72),
              ),
            ],
            if (entry.imagePaths.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 108,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  itemCount: entry.imagePaths.length,
                  itemBuilder: (ctx, imgIdx) {
                    final imgPath = entry.imagePaths[imgIdx];
                    return GestureDetector(
                      onTap: () => onImageTap(imgPath),
                      child: Container(
                        margin: const EdgeInsets.only(left: 10),
                        padding: const EdgeInsets.fromLTRB(5, 5, 5, 13),
                        decoration: BoxDecoration(
                          color: isNightMode
                              ? const Color(0xFF422C28)
                              : const Color(0xFFFFFDF9),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: goldOuter.withValues(alpha: 0.55),
                            width: 0.9,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF5D4037).withValues(
                                alpha: isNightMode ? 0.22 : 0.10,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: AppImageHelper.buildWidget(
                          imgPath,
                          width: 84,
                          height: 84,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final Color goldOuter;
  final Color goldInner;
  final VoidCallback onWriteNow;

  const _EmptyHistoryState({
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.goldOuter,
    required this.goldInner,
    required this.onWriteNow,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isNightMode
                ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
                : const Color(0xFFFFFCF8).withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: goldOuter, width: 1.1),
          ),
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: goldInner, width: 0.75),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFE6C98A).withValues(
                          alpha: isNightMode ? 0.25 : 0.34,
                        ),
                        const Color(0xFFE6C98A).withValues(alpha: 0.04),
                      ],
                    ),
                    border: Border.all(
                      color: goldOuter.withValues(alpha: 0.55),
                      width: 0.9,
                    ),
                  ),
                  child: Icon(
                    Icons.auto_awesome_outlined,
                    size: 32,
                    color: isNightMode
                        ? const Color(0xFFE6C98A)
                        : const Color(0xFFB58E4E),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'لَا تُوجَدُ خَوَاطِرُ مُسَجَّلَةٌ بَعْدُ',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.header(
                    fontSize: 20,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'ابْدَأِي بِتَدْوِينِ نِعْمَةٍ بَسِيطَةٍ الْيَوْمَ،\nلِيَكْبُرَ هُنَا دَفْتَرُ ذِكْرَيَاتِكِ الْجَمِيلَةِ',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.uiBody(
                    fontSize: 14,
                    color: secondaryColor,
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: onWriteNow,
                  icon: const Icon(Icons.edit_note_rounded, size: 20),
                  label: Text(
                    'اكْتُبِي أَوَّلَ خَاطِرَةٍ',
                    style: AppTypography.header(
                      fontSize: 15.5,
                      color: const Color(0xFFFFFCF5),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isNightMode
                        ? const Color(0xFFC8A05E)
                        : const Color(0xFFB58A48),
                    foregroundColor: const Color(0xFFFFFCF5),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
