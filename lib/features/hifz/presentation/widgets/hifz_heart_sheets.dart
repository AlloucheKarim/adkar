import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:share_plus/share_plus.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../../../quran_search/domain/arabic_search_normalizer.dart';
import '../../data/quran_hafs_metadata.dart';
import '../../domain/hifz_heart_models.dart';
import 'hifz_heart_painter.dart';

String formatHeartDate(DateTime? dt) {
  if (dt == null) return 'غير محدّد';
  try {
    return DateFormat('d MMMM yyyy', 'ar').format(dt);
  } catch (_) {
    return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}';
  }
}

/// نافذة تلوين سورة غير محفوظة أو تعديل سورة محفوظة.
class HeartSurahActionSheet extends StatefulWidget {
  final int surahNumber;
  final HeartSurahRecord? record;
  final String defaultColorHex;
  final HeartColorMode colorMode;
  final Future<void> Function(String colorHex) onMarkMemorized;
  final Future<void> Function(String colorHex) onChangeColor;
  final Future<void> Function(DateTime date) onChangeDate;
  final Future<void> Function() onUnmark;

  const HeartSurahActionSheet({
    super.key,
    required this.surahNumber,
    required this.record,
    required this.defaultColorHex,
    required this.colorMode,
    required this.onMarkMemorized,
    required this.onChangeColor,
    required this.onChangeDate,
    required this.onUnmark,
  });

  static Future<void> show(
    BuildContext context, {
    required int surahNumber,
    required HeartSurahRecord? record,
    required String defaultColorHex,
    required HeartColorMode colorMode,
    required Future<void> Function(String colorHex) onMarkMemorized,
    required Future<void> Function(String colorHex) onChangeColor,
    required Future<void> Function(DateTime date) onChangeDate,
    required Future<void> Function() onUnmark,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HeartSurahActionSheet(
        surahNumber: surahNumber,
        record: record,
        defaultColorHex: defaultColorHex,
        colorMode: colorMode,
        onMarkMemorized: onMarkMemorized,
        onChangeColor: onChangeColor,
        onChangeDate: onChangeDate,
        onUnmark: onUnmark,
      ),
    );
  }

  @override
  State<HeartSurahActionSheet> createState() => _HeartSurahActionSheetState();
}

class _HeartSurahActionSheetState extends State<HeartSurahActionSheet> {
  late String _selectedHex =
      widget.record?.isMemorized == true
          ? widget.record!.colorHex
          : widget.defaultColorHex;
  bool _showColorPicker = false;

  Future<void> _confirmUnmark(QuranThemePalette palette) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: palette.sheetBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: palette.goldBorder),
          ),
          title: Text(
            'إزالة علامة الحفظ',
            style: AppTypography.header(
              fontSize: 19,
              color: palette.textPrimary,
            ),
          ),
          content: Text(
            'هل تريدين إزالة علامة الحفظ عن هذه السورة؟',
            style: AppTypography.uiBody(
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
          actions: [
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
                backgroundColor: const Color(0xFFB56E7C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('إزالة'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.pop(context);
      await widget.onUnmark();
    }
  }

  Future<void> _pickDate() async {
    final initial = widget.record?.memorizedAt ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      Navigator.pop(context);
      await widget.onChangeDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = QuranThemePalette(ThemeService().isNightMode);
    final meta = QuranHafsMetadata.surahs[widget.surahNumber - 1];
    final isMem = widget.record?.isMemorized == true;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: palette.goldBorder),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: palette.goldBorder.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'سورة ${meta.nameAr}',
                  style: AppTypography.thuluth(
                    fontSize: 28,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isMem
                      ? 'تمّ حفظها بحمد الله'
                      : 'عدد الآيات : ${toArabicDigits(meta.versesCount)}',
                  style: AppTypography.uiBody(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isMem ? palette.sageText : palette.deepGold,
                  ),
                ),
                if (isMem && widget.record?.memorizedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'تاريخ الحفظ : ${formatHeartDate(widget.record!.memorizedAt)}',
                    style: AppTypography.uiBody(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (!isMem) ...[
                  Text(
                    'هل أتممتِ حفظ هذه السورة؟',
                    style: AppTypography.uiBody(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ColorSwatchesRow(
                    selectedHex: _selectedHex,
                    onSelect: (hex) => setState(() => _selectedHex = hex),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onMarkMemorized(_selectedHex);
                      },
                      icon: const Icon(Icons.favorite_rounded, size: 18),
                      label: const Text('نعم، حفظتها بحمد الله'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HeartPaletteColor.parseHex(_selectedHex)
                                    .computeLuminance() <
                                0.55
                            ? HeartPaletteColor.parseHex(_selectedHex)
                            : palette.deepGold,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'إلغاء',
                      style: AppTypography.uiBody(
                        fontSize: 13.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                ] else ...[
                  if (_showColorPicker) ...[
                    _ColorSwatchesRow(
                      selectedHex: _selectedHex,
                      onSelect: (hex) async {
                        setState(() => _selectedHex = hex);
                        Navigator.pop(context);
                        await widget.onChangeColor(hex);
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  _ActionTile(
                    palette: palette,
                    icon: Icons.palette_outlined,
                    label: 'تغيير اللون',
                    onTap: () =>
                        setState(() => _showColorPicker = !_showColorPicker),
                  ),
                  const SizedBox(height: 8),
                  _ActionTile(
                    palette: palette,
                    icon: Icons.calendar_today_outlined,
                    label: 'تعديل تاريخ الحفظ',
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 8),
                  _ActionTile(
                    palette: palette,
                    icon: Icons.remove_circle_outline_rounded,
                    label: 'إلغاء تحديد السورة',
                    accentColor: const Color(0xFFB56E7C),
                    onTap: () => _confirmUnmark(palette),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'إغلاق',
                      style: AppTypography.uiBody(
                        fontSize: 13.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorSwatchesRow extends StatelessWidget {
  final String selectedHex;
  final ValueChanged<String> onSelect;

  const _ColorSwatchesRow({
    required this.selectedHex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: HeartPaletteColor.presets.map((p) {
        final selected = selectedHex.toUpperCase() == p.hex.toUpperCase();
        return Semantics(
          label: p.labelAr,
          button: true,
          selected: selected,
          child: GestureDetector(
            onTap: () => onSelect(p.hex),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: p.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? const Color(0xFF9F7033)
                      : const Color(0xFFD7B574).withValues(alpha: 0.7),
                  width: selected ? 2.6 : 1.2,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: p.color.withValues(alpha: 0.65),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Color(0xFF59433B),
                    )
                  : null,
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? accentColor;

  const _ActionTile({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? palette.textPrimary;
    return Material(
      color: palette.softSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.goldBorder.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: accentColor ?? palette.deepGold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.uiBody(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              const Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 18,
                  color: Color(0xFFC09D63),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// نافذة البحث عن سورة للانتقال إليها وتكبير القلب عليها.
class HeartSearchSheet extends StatefulWidget {
  final HifzHeartState state;
  final ValueChanged<int> onPickSurah;

  const HeartSearchSheet({
    super.key,
    required this.state,
    required this.onPickSurah,
  });

  static Future<void> show(
    BuildContext context, {
    required HifzHeartState state,
    required ValueChanged<int> onPickSurah,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HeartSearchSheet(state: state, onPickSurah: onPickSurah),
    );
  }

  @override
  State<HeartSearchSheet> createState() => _HeartSearchSheetState();
}

class _HeartSearchSheetState extends State<HeartSearchSheet> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = QuranThemePalette(ThemeService().isNightMode);
    final qNorm = ArabicSearchNormalizer.normalize(_query.trim());
    final matches = QuranHafsMetadata.surahs.where((s) {
      if (qNorm.isEmpty) return true;
      final nNorm = ArabicSearchNormalizer.normalize(s.nameAr);
      return nNorm.contains(qNorm) || '${s.id}' == qNorm;
    }).toList(growable: false);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.78,
        ),
        padding: EdgeInsets.fromLTRB(
          18,
          12,
          18,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: palette.goldBorder),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'ابحثي عن سورة',
                      style: AppTypography.header(
                        fontSize: 19,
                        color: palette.textPrimary,
                      ),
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
              const SizedBox(height: 10),
              TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                style: AppTypography.uiBody(
                  fontSize: 14,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'اكتبي اسم السورة أو رقمها...',
                  hintStyle: AppTypography.uiBody(
                    fontSize: 13,
                    color: palette.textSecondary,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: palette.deepGold,
                  ),
                  filled: true,
                  fillColor: palette.softSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: palette.goldBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(
                      color: palette.goldBorder.withValues(alpha: 0.65),
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: matches.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    color: palette.cardBorder.withValues(alpha: 0.5),
                  ),
                  itemBuilder: (_, idx) {
                    final s = matches[idx];
                    final isMem = widget.state.isMemorized(s.id);
                    return ListTile(
                      dense: true,
                      onTap: () {
                        Navigator.pop(context);
                        widget.onPickSurah(s.id);
                      },
                      leading: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isMem
                              ? widget.state.displayColorFor(s.id)
                              : palette.softSurface,
                          border: Border.all(
                            color: palette.goldBorder.withValues(alpha: 0.8),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${s.id}',
                          style: AppTypography.phonetic(
                            fontSize: 10.5,
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(
                        'سورة ${s.nameAr}',
                        style: AppTypography.uiBody(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      trailing: isMem
                          ? Icon(
                              Icons.favorite_rounded,
                              size: 16,
                              color: palette.deepGold,
                            )
                          : Text(
                              '${toArabicDigits(s.versesCount)} آية',
                              style: AppTypography.uiBody(
                                fontSize: 11.5,
                                color: palette.textSecondary,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// نافذة تحديد وإزالة عدّة سور دفعةً واحدة (تلوين أو إزالة التلوين بكل حرية).
class HeartMultiSelectSheet extends StatefulWidget {
  final HifzHeartState initialState;
  final Future<void> Function(
    Set<int> selectedSurahs,
    String colorHex,
    bool recolorExisting,
  ) onConfirm;

  const HeartMultiSelectSheet({
    super.key,
    required this.initialState,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required HifzHeartState initialState,
    required Future<void> Function(
      Set<int> selectedSurahs,
      String colorHex,
      bool recolorExisting,
    ) onConfirm,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HeartMultiSelectSheet(
        initialState: initialState,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<HeartMultiSelectSheet> createState() => _HeartMultiSelectSheetState();
}

class _HeartMultiSelectSheetState extends State<HeartMultiSelectSheet> {
  final _searchCtrl = TextEditingController();
  late final Set<int> _initialMemorized = {
    for (final e in widget.initialState.records.entries)
      if (e.value.isMemorized) e.key,
  };
  late final Set<int> _selected = Set<int>.from(_initialMemorized);
  late String _selectedHex = widget.initialState.activeColorHex;
  bool _colorPickedManually = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _selectAll(List<SurahMetaInfo> visible) {
    if (visible.isEmpty) return;
    setState(() {
      _selected.addAll(visible.map((s) => s.id));
    });
  }

  void _deselectAll(List<SurahMetaInfo> visible) {
    if (_selected.isEmpty) return;
    setState(() {
      if (_query.trim().isEmpty) {
        _selected.clear();
      } else {
        _selected.removeAll(visible.map((s) => s.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = QuranThemePalette(ThemeService().isNightMode);
    final qNorm = ArabicSearchNormalizer.normalize(_query.trim());
    final filtered = QuranHafsMetadata.surahs.where((s) {
      if (qNorm.isEmpty) return true;
      return ArabicSearchNormalizer.normalize(s.nameAr).contains(qNorm) ||
          '${s.id}' == qNorm;
    }).toList(growable: false);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        padding: EdgeInsets.fromLTRB(
          18,
          12,
          18,
          18 + MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: palette.goldBorder),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'تحديد عدة سور',
                      style: AppTypography.header(
                        fontSize: 20,
                        color: palette.textPrimary,
                      ),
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
              const SizedBox(height: 8),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                style: AppTypography.uiBody(
                  fontSize: 13.5,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'ابحثي باسم السورة أو رقمها...',
                  hintStyle: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: palette.deepGold,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: palette.softSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: palette.goldBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: palette.goldBorder.withValues(alpha: 0.6),
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Builder(
                builder: (_) {
                  final canSelectAll = filtered.isNotEmpty &&
                      !filtered.every((s) => _selected.contains(s.id));
                  final canDeselectAll = _query.trim().isEmpty
                      ? _selected.isNotEmpty
                      : filtered.any((s) => _selected.contains(s.id));
                  return Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          TextButton.icon(
                            onPressed: canSelectAll
                                ? () => _selectAll(filtered)
                                : null,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              backgroundColor: palette.softSurface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: palette.goldBorder
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                            icon: Icon(
                              Icons.check_box_rounded,
                              size: 16,
                              color: canSelectAll
                                  ? palette.deepGold
                                  : palette.textSecondary
                                      .withValues(alpha: 0.55),
                            ),
                            label: Text(
                              'تحديد الكل',
                              style: AppTypography.uiBody(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: canSelectAll
                                    ? palette.deepGold
                                    : palette.textSecondary
                                        .withValues(alpha: 0.65),
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: canDeselectAll
                                ? () => _deselectAll(filtered)
                                : null,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              backgroundColor: palette.softSurface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: palette.goldBorder
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                            icon: Icon(
                              Icons.check_box_outline_blank_rounded,
                              size: 16,
                              color: canDeselectAll
                                  ? palette.textPrimary
                                  : palette.textSecondary
                                      .withValues(alpha: 0.55),
                            ),
                            label: Text(
                              'إلغاء تحديد الكل',
                              style: AppTypography.uiBody(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: canDeselectAll
                                    ? palette.textPrimary
                                    : palette.textSecondary
                                        .withValues(alpha: 0.65),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_selected.isNotEmpty)
                        Text(
                          'المحدّد: ${toArabicDigits(_selected.length)}',
                          style: AppTypography.uiBody(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              _ColorSwatchesRow(
                selectedHex: _selectedHex,
                onSelect: (hex) => setState(() {
                  _selectedHex = hex;
                  _colorPickedManually = true;
                }),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, idx) {
                    final s = filtered[idx];
                    final checked = _selected.contains(s.id);
                    final alreadyMem = widget.initialState.isMemorized(s.id);
                    return CheckboxListTile(
                      dense: true,
                      value: checked,
                      activeColor: palette.deepGold,
                      side: BorderSide(
                        color: palette.goldBorder.withValues(alpha: 0.9),
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        '${s.id}. سورة ${s.nameAr}',
                        style: AppTypography.uiBody(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      subtitle: alreadyMem
                          ? Text(
                              checked
                                  ? 'مُلوّنة حاليًا في قلبكِ'
                                  : 'سيُزال التلوين عند الحفظ',
                              style: AppTypography.uiBody(
                                fontSize: 11,
                                color: checked
                                    ? palette.sageText
                                    : const Color(0xFFB56E7C),
                              ),
                            )
                          : (checked
                              ? Text(
                                  'ستُلوَّن عند الحفظ',
                                  style: AppTypography.uiBody(
                                    fontSize: 11,
                                    color: palette.deepGold,
                                  ),
                                )
                              : null),
                      onChanged: (_) => setState(() {
                        if (checked) {
                          _selected.remove(s.id);
                        } else {
                          _selected.add(s.id);
                        }
                      }),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: palette.goldBorder),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'إلغاء',
                        style: AppTypography.uiBody(
                          color: palette.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: Builder(
                      builder: (_) {
                        final toAdd =
                            _selected.difference(_initialMemorized).length;
                        final toRemove =
                            _initialMemorized.difference(_selected).length;
                        final hasChanges = toAdd > 0 ||
                            toRemove > 0 ||
                            (_colorPickedManually && _selected.isNotEmpty);

                        final String label;
                        final IconData icon;
                        if (!hasChanges) {
                          label = 'عدّلي التحديد للحفظ';
                          icon = Icons.check_rounded;
                        } else if (toAdd > 0 && toRemove == 0) {
                          label = 'تلوين (${toArabicDigits(toAdd)}) سورة';
                          icon = Icons.palette_rounded;
                        } else if (toRemove > 0 && toAdd == 0) {
                          label = _selected.isEmpty
                              ? 'إزالة تلوين الكل (${toArabicDigits(toRemove)})'
                              : 'إزالة تلوين (${toArabicDigits(toRemove)}) سورة';
                          icon = Icons.format_color_reset_rounded;
                        } else if (toAdd == 0 && toRemove == 0) {
                          label = 'تحديث اللون';
                          icon = Icons.palette_rounded;
                        } else {
                          label =
                              'حفظ التغييرات (+$toAdd / -$toRemove)';
                          icon = Icons.check_rounded;
                        }

                        final isRemoveOnly = toRemove > 0 && toAdd == 0;
                        return ElevatedButton.icon(
                          onPressed: hasChanges
                              ? () {
                                  final chosen = Set<int>.from(_selected);
                                  final hex = _selectedHex;
                                  final recolor = _colorPickedManually;
                                  Navigator.pop(context);
                                  widget.onConfirm(chosen, hex, recolor);
                                }
                              : null,
                          icon: Icon(icon, size: 18),
                          label: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isRemoveOnly
                                ? const Color(0xFFB56E7C)
                                : palette.deepGold,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: palette.softSurface,
                            disabledForegroundColor:
                                palette.textSecondary.withValues(alpha: 0.8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        );
                      },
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
}

/// نافذة معاينة ومشاركة صورة القلب بصيغة ستوري 9:16 عالية الدقّة عبر `RepaintBoundary`.
class HeartShareSheet extends StatefulWidget {
  final HeartLayoutData layout;
  final HifzHeartState state;

  const HeartShareSheet({
    super.key,
    required this.layout,
    required this.state,
  });

  static Future<void> show(
    BuildContext context, {
    required HeartLayoutData layout,
    required HifzHeartState state,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HeartShareSheet(layout: layout, state: state),
    );
  }

  @override
  State<HeartShareSheet> createState() => _HeartShareSheetState();
}

class _HeartShareSheetState extends State<HeartShareSheet> {
  final GlobalKey _captureKey = GlobalKey();
  bool _exporting = false;

  Future<void> _exportAndShare() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 80));
      final boundary =
          _captureKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('RepaintBoundary missing');
      final ratio = kIsWeb ? 2.5 : 3.2;
      final ui.Image img = await boundary.toImage(pixelRatio: ratio);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('PNG encoding failed');
      final xFile = XFile.fromData(
        bytes.buffer.asUint8List(),
        mimeType: 'image/png',
        name: 'qalbi_bil_quran_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await Share.shareXFiles(
        [xFile],
        text:
            'قَلْبِي بِالْقُرْآنِ يَحْيَا — أتممتُ حفظ ${widget.state.memorizedCount} / 114 سورة بحمد الله ✨\nأذكار المسلمة',
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (kDebugMode) debugPrint('HeartShare export fallback: $e');
      if (!mounted) return;
      await Share.share(
        'قَلْبِي بِالْقُرْآنِ يَحْيَا — السور المحفوظة: ${widget.state.memorizedCount} / 114\nأذكار المسلمة',
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = QuranThemePalette(ThemeService().isNightMode);
    final fills = {
      for (var i = 1; i <= 114; i++) i: widget.state.displayColorFor(i),
    };

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: palette.goldBorder),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'مُشَارَكَةُ قَلْبِي (9:16)',
                  style: AppTypography.thuluth(
                    fontSize: 22,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                // بطاقة 9:16 نقية بدون أي أزرار أو أدوات تعديل
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 248,
                    child: AspectRatio(
                      aspectRatio: 9 / 16,
                      child: RepaintBoundary(
                        key: _captureKey,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFFFFFDF8),
                                Color(0xFFFBF3EA),
                                Color(0xFFFFF8F2),
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 18,
                          ),
                          child: Column(
                            children: [
                              Text(
                                'قَلْبِي بِالْقُرْآنِ يَحْيَا',
                                textAlign: TextAlign.center,
                                style: AppTypography.thuluth(
                                  fontSize: 21,
                                  color: const Color(0xFF59433B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                textAlign: TextAlign.center,
                                style: AppTypography.uthmanicHafs(
                                  fontSize: 13.5,
                                  color: const Color(0xFFB88B52),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'اللَّهُمَّ اجْعَلِ الْقُرْآنَ الْعَظِيمَ رَبِيعَ قَلْبِي،\nوَنُورَ صَدْرِي، وَجَلَاءَ حُزْنِي، وَذَهَابَ هَمِّي',
                                textAlign: TextAlign.center,
                                style: AppTypography.uiBody(
                                  fontSize: 8.4,
                                  color: const Color(0xFF6E574E),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: CustomPaint(
                                  painter: const HeartFloralBackdropPainter(),
                                  child: CustomPaint(
                                    painter: HifzHeartPainter(
                                      layout: widget.layout,
                                      fillColors: fills,
                                      glowStrength:
                                          widget.state.memorizedCount == 114
                                              ? 0.7
                                              : 0.0,
                                    ),
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFD7B574),
                                    width: 0.9,
                                  ),
                                ),
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '${widget.state.memorizedCount} / 114',
                                    style: AppTypography.phonetic(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF59433B),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'أذكار المسلمة',
                                style: AppTypography.uiBody(
                                  fontSize: 9.5,
                                  color: const Color(0xFFB88B52),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _exporting ? null : _exportAndShare,
                    icon: _exporting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.share_rounded, size: 18),
                    label: Text(
                      _exporting ? 'جارٍ التجهيز...' : 'مشاركة الصورة',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.deepGold,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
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

/// رسالة التهنئة الهادئة عند إتمام حفظ 114 سورة كاملةً.
Future<void> showHeartCompletionDialog(BuildContext context) {
  final palette = QuranThemePalette(ThemeService().isNightMode);
  return showDialog<void>(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: palette.sheetBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: palette.goldBorder, width: 1.5),
        ),
        contentPadding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFD7B574),
              size: 36,
            ),
            const SizedBox(height: 10),
            Text(
              'هَنِيئًا لَكِ يَا حَافِظَةَ الْقُرْآنِ',
              textAlign: TextAlign.center,
              style: AppTypography.thuluth(
                fontSize: 22,
                color: palette.deepGold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'أَزْهَرَ قَلْبُكِ بِكَلَامِ اللَّهِ',
              textAlign: TextAlign.center,
              style: AppTypography.uiBody(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'اللَّهُمَّ ثَبِّتِ الْقُرْآنَ فِي قَلْبِهَا،\nوَارْزُقْهَا الْعَمَلَ بِهِ',
              textAlign: TextAlign.center,
              style: AppTypography.scheherazade(
                fontSize: 17,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.deepGold,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('الحمد لله'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
