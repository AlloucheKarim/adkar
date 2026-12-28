import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../hifz/data/quran_hafs_metadata.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../../domain/mushaf_ribbon_bookmark.dart';
import '../providers/mushaf_ribbon_bookmarks_provider.dart';

/// شريط فاصل حريري أنيق بقصّة ذيل السنونو ولمعة ساتان وغرز ذهبية خفيفة.
class ColoredSilkRibbonBadge extends StatelessWidget {
  final Color color;
  final double width;
  final double height;
  final bool hasNotch;

  const ColoredSilkRibbonBadge({
    super.key,
    required this.color,
    this.width = 18,
    this.height = 30,
    this.hasNotch = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _ColoredSilkRibbonPainter(color: color, hasNotch: hasNotch),
    );
  }
}

class _ColoredSilkRibbonPainter extends CustomPainter {
  final Color color;
  final bool hasNotch;

  const _ColoredSilkRibbonPainter({
    required this.color,
    required this.hasNotch,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final dark = RibbonColorPreset.darker(color);
    final light = RibbonColorPreset.lighter(color);

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h);
    if (hasNotch) {
      path
        ..lineTo(w * 0.5, h - w * 0.38)
        ..lineTo(0, h);
    } else {
      path.lineTo(0, h);
    }
    path.close();

    // ظل ناعم تحت الشريط الحريري
    canvas.drawPath(
      path.shift(const Offset(0.8, 1.5)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );

    // تدرّج ساتان حريري
    final shader = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [dark, color, light, color, dark],
      stops: const [0.0, 0.24, 0.52, 0.78, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(path, Paint()..shader = shader);

    // خيط ذهبي متقطّع دقيق في منتصف الشريط
    final stitchPaint = Paint()
      ..color = const Color(0xFFF6E3B4).withValues(alpha: 0.58)
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round;
    var y = 3.0;
    final bottomLimit = hasNotch ? h - w * 0.5 : h - 3;
    while (y < bottomLimit) {
      canvas.drawLine(Offset(w * 0.5, y), Offset(w * 0.5, (y + 2.4).clamp(0, bottomLimit)), stitchPaint);
      y += 4.8;
    }

    // حدود حريرية ناعمة
    canvas.drawPath(
      path,
      Paint()
        ..color = dark.withValues(alpha: 0.45)
        ..strokeWidth = 0.7
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _ColoredSilkRibbonPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.hasNotch != hasNotch;
}

String formatRibbonLocation(MushafRibbonBookmark r) {
  if (!r.isPlaced) return 'غير موضوع بعد';
  final chId = (r.chapterId ?? 1).clamp(1, 114);
  final chName = QuranHafsMetadata.surahs[chId - 1].nameAr;
  final versePart = r.verseKey != null && r.verseKey!.contains(':')
      ? ' • آية ${r.verseKey!.split(':').last}'
      : '';
  return 'ص ${r.pageNumber} • سورة $chName$versePart';
}

/// نافذة إدارة شرائط الفواصل الحريرية الملونة داخل المصحف.
class MushafRibbonsSheet extends ConsumerStatefulWidget {
  final int currentPageNumber;
  final int currentChapterId;
  final String? currentVerseKey;
  final void Function(MushafRibbonBookmark ribbon) onJumpToRibbon;
  final VoidCallback? onOpenVerseBookmarks;

  const MushafRibbonsSheet({
    super.key,
    required this.currentPageNumber,
    required this.currentChapterId,
    this.currentVerseKey,
    required this.onJumpToRibbon,
    this.onOpenVerseBookmarks,
  });

  static Future<void> show(
    BuildContext context, {
    required int currentPageNumber,
    required int currentChapterId,
    String? currentVerseKey,
    required void Function(MushafRibbonBookmark ribbon) onJumpToRibbon,
    VoidCallback? onOpenVerseBookmarks,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MushafRibbonsSheet(
        currentPageNumber: currentPageNumber,
        currentChapterId: currentChapterId,
        currentVerseKey: currentVerseKey,
        onJumpToRibbon: onJumpToRibbon,
        onOpenVerseBookmarks: onOpenVerseBookmarks,
      ),
    );
  }

  @override
  ConsumerState<MushafRibbonsSheet> createState() => _MushafRibbonsSheetState();
}

class _MushafRibbonsSheetState extends ConsumerState<MushafRibbonsSheet> {
  Future<void> _openEditor({MushafRibbonBookmark? existing}) async {
    final palette = QuranThemePalette(ThemeService().isNightMode);
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    var selectedHex = existing?.colorHex ?? RibbonColorPreset.defaultHex;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: palette.sheetBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: palette.goldBorder),
            ),
            title: Row(
              children: [
                ColoredSilkRibbonBadge(
                  color: RibbonColorPreset.parseHex(selectedHex),
                  width: 16,
                  height: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    existing == null ? 'شريط فاصل جديد' : 'تعديل الشريط الفاصل',
                    style: AppTypography.header(
                      fontSize: 19,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: nameCtrl,
                    autofocus: existing == null,
                    style: AppTypography.uiBody(
                      fontSize: 14,
                      color: palette.textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'اسم الشريط (مثال: ورد الفجر، حفظ، تدبّر)',
                      labelStyle: AppTypography.uiBody(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                      filled: true,
                      fillColor: palette.softSurface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: palette.goldBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: palette.goldBorder.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'لون الحرير:',
                    style: AppTypography.uiBody(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 9,
                    runSpacing: 8,
                    children: RibbonColorPreset.presets.map((p) {
                      final active =
                          selectedHex.toUpperCase() == p.hex.toUpperCase();
                      return GestureDetector(
                        onTap: () => setModalState(() => selectedHex = p.hex),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: p.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: active
                                  ? const Color(0xFF9F7033)
                                  : palette.goldBorder.withValues(alpha: 0.5),
                              width: active ? 2.6 : 1.1,
                            ),
                          ),
                          child: active
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    style: AppTypography.uiBody(
                      fontSize: 13.5,
                      color: palette.textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'ملاحظة قصيرة (اختياري)',
                      labelStyle: AppTypography.uiBody(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                      filled: true,
                      fillColor: palette.softSurface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: palette.goldBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: palette.goldBorder.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              if (existing != null)
                TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx, false);
                    await ref
                        .read(mushafRibbonBookmarksProvider.notifier)
                        .deleteRibbon(existing.id);
                  },
                  child: Text(
                    'حذف',
                    style: AppTypography.uiBody(
                      fontSize: 13,
                      color: const Color(0xFFB56E7C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(
                  'إلغاء',
                  style: AppTypography.uiBody(color: palette.textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.deepGold,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(existing == null ? 'إضافة ووضع هنا' : 'حفظ'),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true) {
      final notifier = ref.read(mushafRibbonBookmarksProvider.notifier);
      if (existing == null) {
        await notifier.createRibbon(
          name: nameCtrl.text,
          colorHex: selectedHex,
          pageNumber: widget.currentPageNumber,
          chapterId: widget.currentChapterId,
          verseKey: widget.currentVerseKey,
          note: noteCtrl.text,
        );
      } else {
        await notifier.updateRibbon(
          ribbonId: existing.id,
          name: nameCtrl.text,
          colorHex: selectedHex,
          note: noteCtrl.text,
        );
      }
    }
    nameCtrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = QuranThemePalette(ThemeService().isNightMode);
    final ribbonState = ref.watch(mushafRibbonBookmarksProvider);
    final currentChName =
        QuranHafsMetadata.surahs[(widget.currentChapterId - 1).clamp(0, 113)]
            .nameAr;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: palette.goldBorder),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: palette.goldBorder.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'فواصل المصحف الحريرية',
                          style: AppTypography.header(
                            fontSize: 20,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          'الصفحة ${widget.currentPageNumber} • سورة $currentChName',
                          style: AppTypography.uiBody(
                            fontSize: 12,
                            color: palette.deepGold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  QuranCircleIconButton(
                    palette: palette,
                    icon: Icons.close_rounded,
                    size: 32,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: ribbonState.ribbons.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final r = ribbonState.ribbons[idx];
                    final isHere = r.pageNumber == widget.currentPageNumber;
                    return Container(
                      padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                      decoration: BoxDecoration(
                        color: isHere
                            ? r.color.withValues(alpha: 0.16)
                            : palette.softSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isHere
                              ? r.color
                              : palette.goldBorder.withValues(alpha: 0.55),
                          width: isHere ? 1.4 : 0.9,
                        ),
                      ),
                      child: Row(
                        children: [
                          ColoredSilkRibbonBadge(
                            color: r.color,
                            width: 18,
                            height: 34,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        r.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.uiBody(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (isHere) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: r.color.withValues(alpha: 0.25),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'هنا',
                                          style: AppTypography.uiBody(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: palette.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  formatRibbonLocation(r),
                                  style: AppTypography.uiBody(
                                    fontSize: 11.5,
                                    color: palette.textSecondary,
                                  ),
                                ),
                                if (r.note != null && r.note!.trim().isNotEmpty)
                                  Text(
                                    r.note!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.uiBody(
                                      fontSize: 11,
                                      color: palette.deepGold,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'تعديل',
                            icon: Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: palette.textSecondary,
                            ),
                            onPressed: () => _openEditor(existing: r),
                          ),
                          if (r.isPlaced && !isHere)
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onJumpToRibbon(r);
                              },
                              child: Text(
                                'انتقال',
                                style: AppTypography.uiBody(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: palette.deepGold,
                                ),
                              ),
                            ),
                          if (isHere)
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                              ),
                              onPressed: () => ref
                                  .read(mushafRibbonBookmarksProvider.notifier)
                                  .unplaceRibbon(r.id),
                              child: Text(
                                'إزالة',
                                style: AppTypography.uiBody(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFB56E7C),
                                ),
                              ),
                            )
                          else
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: r.color,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () async {
                                await ref
                                    .read(
                                        mushafRibbonBookmarksProvider.notifier)
                                    .placeRibbon(
                                      ribbonId: r.id,
                                      pageNumber: widget.currentPageNumber,
                                      chapterId: widget.currentChapterId,
                                      verseKey: widget.currentVerseKey,
                                    );
                                if (context.mounted) Navigator.pop(context);
                              },
                              child: Text(
                                r.isPlaced ? 'انقليه هنا' : 'ضعيه هنا',
                                style: AppTypography.uiBody(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _openEditor(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('شريط جديد هنا'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.deepGold,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  if (widget.onOpenVerseBookmarks != null) ...[
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onOpenVerseBookmarks!();
                      },
                      icon: Icon(
                        Icons.bookmarks_outlined,
                        size: 16,
                        color: palette.deepGold,
                      ),
                      label: Text(
                        'الآيات',
                        style: AppTypography.uiBody(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: palette.deepGold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: palette.goldBorder),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
