import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../../data/quran_hafs_metadata.dart';
import '../../domain/hifz_models.dart';
import '../../services/hifz_schedule_generator.dart';
import '../providers/hifz_providers.dart';

/// معالج إنشاء برنامج حفظ جديد في 4 خطوات واضحة ومتدرّجة.
class HifzWizardScreen extends ConsumerStatefulWidget {
  final HifzPlan? existingPlanToEdit;

  const HifzWizardScreen({super.key, this.existingPlanToEdit});

  @override
  ConsumerState<HifzWizardScreen> createState() => _HifzWizardScreenState();
}

class _HifzWizardScreenState extends ConsumerState<HifzWizardScreen> {
  int _step = 0; // 0..3
  late HifzTarget _target;
  late HifzSchedule _schedule;
  late final TextEditingController _nameController;
  late final TextEditingController _intentionController;

  bool get _isEditing => widget.existingPlanToEdit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingPlanToEdit;
    _target = existing?.target ?? const HifzTarget();
    _schedule = existing?.schedule ??
        HifzSchedule(startDateIso: todayIso());
    _nameController = TextEditingController(text: existing?.name ?? '');
    _intentionController =
        TextEditingController(text: existing?.intention ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _intentionController.dispose();
    super.dispose();
  }

  HifzGeneratedPlanPreview get _livePreview {
    return HifzScheduleGenerator.generate(
      planId: 'preview',
      target: _target,
      schedule: _schedule,
    );
  }

  bool _canProceedFromStep(int step) {
    if (step == 0) {
      return switch (_target.scope) {
        HifzTargetScope.selectedSurahs => _target.selectedSurahIds.isNotEmpty,
        HifzTargetScope.juzList => _target.selectedJuzIds.isNotEmpty,
        HifzTargetScope.hizbList => _target.selectedHizbIds.isNotEmpty,
        _ => true,
      };
    }
    if (step == 2) {
      return _schedule.hifzDaysPerWeek > 0;
    }
    return true;
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim().isEmpty
        ? _target.summaryAr
        : _nameController.text.trim();
    final intention = _intentionController.text.trim().isEmpty
        ? null
        : _intentionController.text.trim();

    if (_isEditing) {
      final today = todayIso();
      final resumeIso = _schedule.startDateIso.compareTo(today) < 0
          ? today
          : _schedule.startDateIso;
      await ref.read(hifzPlansProvider.notifier).reorganizePlan(
            planId: widget.existingPlanToEdit!.id,
            newTarget: _target,
            newSchedule: _schedule,
            resumeDateIso: resumeIso,
            newName: name,
            newIntention: intention,
          );
    } else {
      await ref.read(hifzPlansProvider.notifier).createPlan(
            name: name,
            intention: intention,
            target: _target,
            schedule: _schedule,
          );
    }
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _pickSurah({
    required QuranThemePalette palette,
    required ValueChanged<int> onPick,
    int? initialId,
  }) async {
    final controller = TextEditingController();
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final q = controller.text.trim();
          final items = QuranHafsMetadata.surahs.where((s) {
            if (q.isEmpty) return true;
            return s.nameAr.contains(q) || '${s.id}' == q;
          }).toList(growable: false);
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              height: MediaQuery.of(ctx).size.height * 0.72,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: palette.sheetBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
                border: Border.all(color: palette.goldBorder),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'اختاري السورة',
                        style: AppTypography.header(
                          fontSize: 20,
                          color: palette.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      QuranCircleIconButton(
                        palette: palette,
                        icon: Icons.close_rounded,
                        size: 34,
                        onTap: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller,
                    onChanged: (_) => setModalState(() {}),
                    decoration: InputDecoration(
                      hintText: 'ابحثي باسم السورة أو رقمها…',
                      prefixIcon:
                          Icon(Icons.search_rounded, color: palette.deepGold),
                      filled: true,
                      fillColor: palette.cardBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: palette.cardBorder),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (_, idx) {
                        final s = items[idx];
                        final selected = s.id == initialId;
                        return QuranDoubleGoldCard(
                          palette: palette,
                          highlighted: selected,
                          borderRadius: 14,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          onTap: () => Navigator.pop(ctx, s.id),
                          child: Row(
                            children: [
                              Text(
                                '${s.id}',
                                style: AppTypography.phonetic(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: palette.deepGold,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'سورة ${s.nameAr}',
                                  style: AppTypography.uiBody(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '${s.versesCount} آية',
                                style: AppTypography.uiBody(
                                  fontSize: 12,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    controller.dispose();
    if (picked != null) onPick(picked);
  }

  @override
  Widget build(BuildContext context) {
    final stepTitles = const [
      'ماذا تريدين أن تحفظي؟',
      'ما مقدار حفظكِ؟',
      'نظّمي أسبوعكِ',
      'خطتكِ جاهزة',
    ];

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: ScaffoldWithBackground(
            body: SafeArea(
              child: Column(
                children: [
                  QuranVintageHeader(
                    palette: palette,
                    title: _isEditing ? 'تَعْدِيلُ خُطَّةِ الْحِفْظِ' : 'بَرْنَامَجُ حِفْظٍ جَدِيدٌ',
                    fontSize: 23,
                    dividerBottomPadding: 6,
                  ),
                  // مؤشّر الخطوات الأربع
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                    child: Column(
                      children: [
                        Row(
                          children: List.generate(4, (i) {
                            final active = i <= _step;
                            return Expanded(
                              child: Container(
                                height: 5,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  color: active
                                      ? palette.deepGold
                                      : palette.cardBorder,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'الخطوة ${_step + 1} من 4 • ${stepTitles[_step]}',
                          style: AppTypography.uiBody(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: palette.deepGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      children: [
                        if (_step == 0) _buildStep1(palette),
                        if (_step == 1) _buildStep2(palette),
                        if (_step == 2) _buildStep3(palette),
                        if (_step == 3) _buildStep4(palette),
                      ],
                    ),
                  ),
                  // شريط التنقل السفلي (السابق / التالي / بسم الله)
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    decoration: BoxDecoration(
                      color: palette.barBackground,
                      border: Border(
                        top: BorderSide(
                          color: palette.goldBorder.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_step > 0)
                          OutlinedButton(
                            onPressed: () => setState(() => _step--),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: palette.goldBorder),
                              foregroundColor: palette.deepGold,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 17,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Text('السابق'),
                              ],
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        if (_step < 3)
                          ElevatedButton(
                            onPressed: _canProceedFromStep(_step)
                                ? () => setState(() => _step++)
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: palette.deepGold,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('التالي'),
                                SizedBox(width: 6),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    size: 17,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          const SizedBox(width: 10),
                          Flexible(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: ElevatedButton.icon(
                                onPressed: _submit,
                                icon: const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 17,
                                ),
                                label: Text(
                                  _isEditing
                                      ? 'حفظ التعديلات'
                                      : 'بسم الله، أبدأ رحلتي',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBody(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: palette.deepGold,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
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
        );
      },
    );
  }

  // -------------------- الخطوة 1: ماذا تريدين أن تحفظي؟ --------------------
  Widget _buildStep1(QuranThemePalette palette) {
    final startSurah = QuranHafsMetadata.surahById(_target.startChapterId);
    final endSurah = QuranHafsMetadata.surahById(_target.endChapterId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_isEditing) ...[
          QuranDoubleGoldCard(
            palette: palette,
            highlighted: true,
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 18,
                      color: palette.deepGold,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'بدء سريع (أو خصّصي خطتكِ بالأسفل)',
                        style: AppTypography.uiBody(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    (
                      '3 آيات يوميًا',
                      HifzFrequency.daily,
                      3,
                      HifzUnit.ayah,
                    ),
                    (
                      'نصف صفحة يوميًا',
                      HifzFrequency.daily,
                      1,
                      HifzUnit.halfPage,
                    ),
                    (
                      'ثمن حزب أسبوعيًا',
                      HifzFrequency.weekly,
                      1,
                      HifzUnit.thumun,
                    ),
                    (
                      'ربع حزب أسبوعيًا',
                      HifzFrequency.weekly,
                      1,
                      HifzUnit.rub,
                    ),
                  ].map((preset) {
                    final selected = _schedule.frequency == preset.$2 &&
                        _schedule.quantity == preset.$3 &&
                        _schedule.unit == preset.$4;
                    return ChoiceChip(
                      label: Text(
                        preset.$1,
                        style: AppTypography.uiBody(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : palette.textPrimary,
                        ),
                      ),
                      selected: selected,
                      selectedColor: palette.deepGold,
                      backgroundColor: palette.softSurface,
                      checkmarkColor: Colors.white,
                      side: BorderSide(
                        color:
                            selected ? palette.deepGold : palette.cardBorder,
                      ),
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(
                        () => _schedule = _schedule.copyWith(
                          frequency: preset.$2,
                          quantity: preset.$3,
                          unit: preset.$4,
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _canProceedFromStep(0) ? _submit : null,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                  label: Text(
                    'بسم الله، أبدأ بـ ${_target.summaryAr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.deepGold,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          'اختصارات سريعة',
          style: AppTypography.uiBody(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _PresetChip(
              palette: palette,
              label: 'جزء عمّ',
              onTap: () => setState(
                () => _target = _target.copyWith(
                  scope: HifzTargetScope.juzList,
                  selectedJuzIds: const [30],
                ),
              ),
            ),
            _PresetChip(
              palette: palette,
              label: 'جزء تبارك',
              onTap: () => setState(
                () => _target = _target.copyWith(
                  scope: HifzTargetScope.juzList,
                  selectedJuzIds: const [29],
                ),
              ),
            ),
            _PresetChip(
              palette: palette,
              label: 'سورة البقرة',
              onTap: () => setState(
                () => _target = _target.copyWith(
                  scope: HifzTargetScope.surahRange,
                  startChapterId: 2,
                  startVerse: 1,
                  endChapterId: 2,
                  endVerse: 286,
                ),
              ),
            ),
            _PresetChip(
              palette: palette,
              label: 'سورة الكهف',
              onTap: () => setState(
                () => _target = _target.copyWith(
                  scope: HifzTargetScope.surahRange,
                  startChapterId: 18,
                  startVerse: 1,
                  endChapterId: 18,
                  endVerse: 110,
                ),
              ),
            ),
            _PresetChip(
              palette: palette,
              label: 'قصار السور',
              onTap: () => setState(
                () => _target = _target.copyWith(
                  scope: HifzTargetScope.surahRange,
                  startChapterId: 93,
                  startVerse: 1,
                  endChapterId: 114,
                  endVerse: 6,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'نطاق الحفظ',
          style: AppTypography.uiBody(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: HifzTargetScope.values.map((sc) {
            final selected = _target.scope == sc;
            return ChoiceChip(
              label: Text(
                sc.labelAr,
                style: AppTypography.uiBody(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : palette.textPrimary,
                ),
              ),
              selected: selected,
              selectedColor: palette.deepGold,
              backgroundColor: palette.softSurface,
              checkmarkColor: Colors.white,
              side: BorderSide(
                color: selected ? palette.deepGold : palette.cardBorder,
              ),
              visualDensity: VisualDensity.compact,
              onSelected: (_) =>
                  setState(() => _target = _target.copyWith(scope: sc)),
            );
          }).toList(growable: false),
        ),
        const SizedBox(height: 14),
        if (_target.scope == HifzTargetScope.surahRange)
          QuranDoubleGoldCard(
            palette: palette,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _SurahAyahRow(
                  palette: palette,
                  label: 'من سورة',
                  surahName: startSurah.nameAr,
                  verse: _target.startVerse.clamp(1, startSurah.versesCount),
                  maxVerse: startSurah.versesCount,
                  onPickSurah: () => _pickSurah(
                    palette: palette,
                    initialId: startSurah.id,
                    onPick: (id) {
                      setState(
                        () => _target = _target.copyWith(
                          startChapterId: id,
                          startVerse: 1,
                        ),
                      );
                    },
                  ),
                  onVerseChanged: (v) =>
                      setState(() => _target = _target.copyWith(startVerse: v)),
                ),
                const SizedBox(height: 12),
                _SurahAyahRow(
                  palette: palette,
                  label: 'إلى سورة',
                  surahName: endSurah.nameAr,
                  verse: _target.endVerse.clamp(1, endSurah.versesCount),
                  maxVerse: endSurah.versesCount,
                  onPickSurah: () => _pickSurah(
                    palette: palette,
                    initialId: endSurah.id,
                    onPick: (id) {
                      final m = QuranHafsMetadata.surahById(id);
                      setState(
                        () => _target = _target.copyWith(
                          endChapterId: id,
                          endVerse: m.versesCount,
                        ),
                      );
                    },
                  ),
                  onVerseChanged: (v) =>
                      setState(() => _target = _target.copyWith(endVerse: v)),
                ),
              ],
            ),
          )
        else if (_target.scope == HifzTargetScope.selectedSurahs)
          QuranDoubleGoldCard(
            palette: palette,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _pickSurah(
                    palette: palette,
                    onPick: (id) {
                      if (_target.selectedSurahIds.contains(id)) return;
                      final next = [..._target.selectedSurahIds, id];
                      setState(
                        () => _target = _target.copyWith(
                          selectedSurahIds: next,
                          customSurahOrder: next,
                        ),
                      );
                    },
                  ),
                  icon: Icon(Icons.add_rounded, color: palette.deepGold),
                  label: Text(
                    'إضافة سورة (يمكن اختيار سور غير متتالية)',
                    style: AppTypography.uiBody(
                      fontSize: 13,
                      color: palette.deepGold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: palette.goldBorder),
                  ),
                ),
                const SizedBox(height: 10),
                if (_target.selectedSurahIds.isEmpty)
                  Text(
                    'لم تتم إضافة أي سورة بعد.',
                    textAlign: TextAlign.center,
                    style: AppTypography.uiBody(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _target.selectedSurahIds.map((id) {
                      return InputChip(
                        label: Text(QuranHafsMetadata.surahById(id).nameAr),
                        backgroundColor: palette.roseWash,
                        onDeleted: () {
                          final next = _target.selectedSurahIds
                              .where((x) => x != id)
                              .toList(growable: false);
                          setState(
                            () => _target = _target.copyWith(
                              selectedSurahIds: next,
                              customSurahOrder: next,
                            ),
                          );
                        },
                      );
                    }).toList(growable: false),
                  ),
              ],
            ),
          )
        else if (_target.scope == HifzTargetScope.juzList)
          QuranDoubleGoldCard(
            palette: palette,
            padding: const EdgeInsets.all(12),
            child: _NumberSelectionGrid(
              palette: palette,
              totalCount: 30,
              selectedIds: _target.selectedJuzIds,
              onToggle: (j) {
                final next = [..._target.selectedJuzIds];
                if (next.contains(j)) {
                  next.remove(j);
                } else {
                  next.add(j);
                }
                setState(
                  () => _target = _target.copyWith(selectedJuzIds: next),
                );
              },
            ),
          )
        else if (_target.scope == HifzTargetScope.hizbList)
          QuranDoubleGoldCard(
            palette: palette,
            padding: const EdgeInsets.all(12),
            child: _NumberSelectionGrid(
              palette: palette,
              totalCount: 60,
              selectedIds: _target.selectedHizbIds,
              onToggle: (h) {
                final next = [..._target.selectedHizbIds];
                if (next.contains(h)) {
                  next.remove(h);
                } else {
                  next.add(h);
                }
                setState(
                  () => _target = _target.copyWith(selectedHizbIds: next),
                );
              },
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'ترتيب واتجاه الحفظ',
          style: AppTypography.uiBody(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        for (final dir in HifzDirection.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: QuranDoubleGoldCard(
              palette: palette,
              highlighted: _target.direction == dir,
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () => setState(() => _target = _target.copyWith(direction: dir)),
              child: Row(
                children: [
                  Icon(
                    _target.direction == dir
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 19,
                    color: palette.deepGold,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dir.labelAr,
                      style: AppTypography.uiBody(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (_target.direction == HifzDirection.reverse)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'ملاحظة: عند الحفظ من آخر المصحف يُعكس ترتيب السور فقط مع بقاء آيات كل سورة مرتّبةً من أولها إلى آخرها.',
              style: AppTypography.uiBody(
                fontSize: 11.5,
                color: palette.deepGold,
              ).copyWith(height: 1.45),
            ),
          ),
        if (_target.direction == HifzDirection.custom &&
            _target.scope == HifzTargetScope.selectedSurahs &&
            _target.selectedSurahIds.length > 1) ...[
          const SizedBox(height: 10),
          QuranDoubleGoldCard(
            palette: palette,
            backgroundColor: palette.softSurface,
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'رتّبي السور حسب أولويتكِ (↑ / ↓)',
                  style: AppTypography.uiBody(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                for (var i = 0; i < _target.customSurahOrder.length; i++)
                  Builder(
                    builder: (_) {
                      final order = _target.customSurahOrder;
                      final sid = order[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text(
                              '${i + 1}.',
                              style: AppTypography.phonetic(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.deepGold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'سورة ${QuranHafsMetadata.surahById(sid).nameAr}',
                                style: AppTypography.uiBody(
                                  fontSize: 13,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.arrow_upward_rounded,
                                size: 18,
                                color: i == 0
                                    ? palette.cardBorder
                                    : palette.deepGold,
                              ),
                              onPressed: i == 0
                                  ? null
                                  : () {
                                      final next = [...order];
                                      final tmp = next[i - 1];
                                      next[i - 1] = next[i];
                                      next[i] = tmp;
                                      setState(
                                        () => _target = _target.copyWith(
                                          customSurahOrder: next,
                                        ),
                                      );
                                    },
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.arrow_downward_rounded,
                                size: 18,
                                color: i == order.length - 1
                                    ? palette.cardBorder
                                    : palette.deepGold,
                              ),
                              onPressed: i == order.length - 1
                                  ? null
                                  : () {
                                      final next = [...order];
                                      final tmp = next[i + 1];
                                      next[i + 1] = next[i];
                                      next[i] = tmp;
                                      setState(
                                        () => _target = _target.copyWith(
                                          customSurahOrder: next,
                                        ),
                                      );
                                    },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // -------------------- الخطوة 2: ما مقدار حفظكِ؟ --------------------
  Widget _buildStep2(QuranThemePalette palette) {
    final preview = _livePreview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'برامج جاهزة قابلة للتعديل',
          style: AppTypography.uiBody(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.55,
          children: [
            _PacePresetCard(
              palette: palette,
              title: 'بداية هادئة',
              subtitle: '3 آيات يوميًا',
              selected: _schedule.frequency == HifzFrequency.daily &&
                  _schedule.unit == HifzUnit.ayah &&
                  _schedule.quantity == 3,
              onTap: () => setState(
                () => _schedule = _schedule.copyWith(
                  frequency: HifzFrequency.daily,
                  unit: HifzUnit.ayah,
                  quantity: 3,
                ),
              ),
            ),
            _PacePresetCard(
              palette: palette,
              title: 'خطوات ثابتة',
              subtitle: 'ثمن حزب أسبوعيًا',
              selected: _schedule.frequency == HifzFrequency.weekly &&
                  _schedule.unit == HifzUnit.thumun &&
                  _schedule.quantity == 1,
              onTap: () => setState(
                () => _schedule = _schedule.copyWith(
                  frequency: HifzFrequency.weekly,
                  unit: HifzUnit.thumun,
                  quantity: 1,
                ),
              ),
            ),
            _PacePresetCard(
              palette: palette,
              title: 'همة عالية',
              subtitle: 'ربع حزب أسبوعيًا',
              selected: _schedule.frequency == HifzFrequency.weekly &&
                  _schedule.unit == HifzUnit.rub &&
                  _schedule.quantity == 1,
              onTap: () => setState(
                () => _schedule = _schedule.copyWith(
                  frequency: HifzFrequency.weekly,
                  unit: HifzUnit.rub,
                  quantity: 1,
                ),
              ),
            ),
            _PacePresetCard(
              palette: palette,
              title: 'عزيمة قوية',
              subtitle: 'نصف حزب أسبوعيًا',
              selected: _schedule.frequency == HifzFrequency.weekly &&
                  _schedule.unit == HifzUnit.halfHizb &&
                  _schedule.quantity == 1,
              onTap: () => setState(
                () => _schedule = _schedule.copyWith(
                  frequency: HifzFrequency.weekly,
                  unit: HifzUnit.halfHizb,
                  quantity: 1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        QuranDoubleGoldCard(
          palette: palette,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: HifzFrequency.values.map((f) {
                  final sel = _schedule.frequency == f;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Center(
                          child: Text(
                            f.labelAr,
                            style: AppTypography.uiBody(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: sel ? Colors.white : palette.textPrimary,
                            ),
                          ),
                        ),
                        selected: sel,
                        selectedColor: palette.deepGold,
                        backgroundColor: palette.softSurface,
                        onSelected: (_) => setState(
                          () => _schedule = _schedule.copyWith(frequency: f),
                        ),
                      ),
                    ),
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  QuranCircleIconButton(
                    palette: palette,
                    icon: Icons.remove_rounded,
                    size: 38,
                    onTap: _schedule.quantity <= 1
                        ? null
                        : () => setState(
                              () => _schedule = _schedule.copyWith(
                                quantity: _schedule.quantity - 1,
                              ),
                            ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      _schedule.unit.labelForCount(_schedule.quantity),
                      style: AppTypography.header(
                        fontSize: 22,
                        color: palette.deepGold,
                      ),
                    ),
                  ),
                  QuranCircleIconButton(
                    palette: palette,
                    icon: Icons.add_rounded,
                    size: 38,
                    onTap: () => setState(
                      () => _schedule = _schedule.copyWith(
                        quantity: _schedule.quantity + 1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: HifzUnit.values.map((u) {
                  final sel = _schedule.unit == u;
                  return ChoiceChip(
                    label: Text(
                      u.labelAr,
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : palette.textPrimary,
                      ),
                    ),
                    selected: sel,
                    selectedColor: palette.deepGold,
                    backgroundColor: palette.softSurface,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) =>
                        setState(() => _schedule = _schedule.copyWith(unit: u)),
                  );
                }).toList(growable: false),
              ),
            ],
          ),
        ),
        if (preview.calculation.layoutNoteAr != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: palette.roseWash,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.goldBorder.withValues(alpha: 0.6)),
            ),
            child: Text(
              preview.calculation.layoutNoteAr!,
              style: AppTypography.uiBody(
                fontSize: 11.5,
                color: palette.textPrimary,
              ).copyWith(height: 1.45),
            ),
          ),
        ],
        const SizedBox(height: 12),
        QuranDoubleGoldCard(
          palette: palette,
          highlighted: true,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'التقدير المباشر لخطتكِ',
                style: AppTypography.uiBody(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: palette.deepGold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'المدة التقديرية: ${preview.totalWeeksCount} أسبوعًا • ${preview.newHifzDaysCount} يوم حفظ',
                style: AppTypography.uiBody(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              if (preview.estimatedFinishDateIso != null)
                Text(
                  'تاريخ الإتمام المتوقع: ${formatShortArabicDate(preview.estimatedFinishDateIso!)}',
                  style: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary,
                  ),
                ),
              Text(
                'إجمالي الآيات: ${preview.calculation.totalUniqueAyahs} آية • الوتيرة: ${_schedule.paceSummaryAr}',
                style: AppTypography.uiBody(
                  fontSize: 12,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------- الخطوة 3: نظّمي أسبوعكِ --------------------
  Widget _buildStep3(QuranThemePalette palette) {
    const orderedWeekdays = [
      DateTime.saturday,
      DateTime.sunday,
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuranDoubleGoldCard(
          palette: palette,
          padding: const EdgeInsets.all(12),
          child: Column(
            children: orderedWeekdays.map((wd) {
              final role =
                  _schedule.weekdayRoles[wd] ?? HifzDayRole.newHifz;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 68,
                      child: Text(
                        arabicWeekdayName(wd),
                        style: AppTypography.uiBody(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: palette.softSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.cardBorder),
                        ),
                        child: DropdownButton<HifzDayRole>(
                          value: role,
                          isExpanded: true,
                          underline: const SizedBox.shrink(),
                          dropdownColor: palette.sheetBackground,
                          iconEnabledColor: palette.deepGold,
                          style: AppTypography.uiBody(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                          items: HifzDayRole.values
                              .map(
                                (r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(
                                    r.labelAr,
                                    style: AppTypography.uiBody(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (next) {
                            if (next == null) return;
                            final map = {..._schedule.weekdayRoles, wd: next};
                            setState(
                              () => _schedule =
                                  _schedule.copyWith(weekdayRoles: map),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(growable: false),
          ),
        ),
        if (_schedule.hifzDaysPerWeek == 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'اختاري يومًا واحدًا على الأقل للحفظ الجديد.',
              style: AppTypography.uiBody(
                fontSize: 12,
                color: Colors.redAccent,
              ),
            ),
          ),
        const SizedBox(height: 12),
        QuranDoubleGoldCard(
          palette: palette,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.event_rounded, color: palette.deepGold),
                title: Text(
                  'تاريخ البداية',
                  style: AppTypography.uiBody(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                trailing: Text(
                  formatShortArabicDate(_schedule.startDateIso),
                  style: AppTypography.uiBody(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: palette.deepGold,
                  ),
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: parseIsoDate(_schedule.startDateIso),
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    setState(
                      () => _schedule = _schedule.copyWith(
                        startDateIso: formatIsoDate(picked),
                      ),
                    );
                  }
                },
              ),
              Divider(
                height: 1,
                color: palette.cardBorder.withValues(alpha: 0.7),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تذكير لطيف يوميًا',
                            style: AppTypography.uiBody(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'الساعة ${_schedule.reminderHour.toString().padLeft(2, '0')}:${_schedule.reminderMinute.toString().padLeft(2, '0')}',
                            style: AppTypography.uiBody(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _schedule.reminderEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: palette.deepGold,
                      inactiveThumbColor: palette.isNightMode
                          ? palette.textSecondary
                          : Colors.white,
                      inactiveTrackColor: palette.isNightMode
                          ? const Color(0xFF4A2F33)
                          : palette.cardBorder,
                      trackOutlineColor: WidgetStatePropertyAll(
                        palette.goldBorder.withValues(alpha: 0.45),
                      ),
                      onChanged: (v) async {
                        if (v) {
                          final tod = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: _schedule.reminderHour,
                              minute: _schedule.reminderMinute,
                            ),
                          );
                          if (tod != null) {
                            setState(
                              () => _schedule = _schedule.copyWith(
                                reminderEnabled: true,
                                reminderHour: tod.hour,
                                reminderMinute: tod.minute,
                              ),
                            );
                          }
                        } else {
                          setState(
                            () => _schedule =
                                _schedule.copyWith(reminderEnabled: false),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameController,
                style: AppTypography.uiBody(
                  fontSize: 14,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'اسم الخطة',
                  labelStyle: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary,
                  ),
                  hintText: _target.summaryAr,
                  hintStyle: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary.withValues(alpha: 0.7),
                  ),
                  filled: true,
                  fillColor: palette.softSurface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.deepGold, width: 1.2),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _intentionController,
                maxLines: 2,
                style: AppTypography.uiBody(
                  fontSize: 14,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'نيّتي من الحفظ',
                  labelStyle: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary,
                  ),
                  hintText: 'مثال: تقرّبًا إلى الله ولينير القرآن قلبي وبيتي…',
                  hintStyle: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary.withValues(alpha: 0.7),
                  ),
                  filled: true,
                  fillColor: palette.softSurface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.deepGold, width: 1.2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------- الخطوة 4: خطتكِ جاهزة --------------------
  Widget _buildStep4(QuranThemePalette palette) {
    final preview = _livePreview;
    final displayName = _nameController.text.trim().isEmpty
        ? _target.summaryAr
        : _nameController.text.trim();
    final week1 = preview.sessions.take(7).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuranDoubleGoldCard(
          palette: palette,
          highlighted: true,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                displayName,
                textAlign: TextAlign.center,
                style: AppTypography.header(
                  fontSize: 21,
                  color: palette.textPrimary,
                ),
              ),
              if (_intentionController.text.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '« ${_intentionController.text.trim()} »',
                  textAlign: TextAlign.center,
                  style: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.deepGold,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _SummaryRow(palette: palette, label: 'المقدار الكلي', value: '${preview.calculation.totalUniqueAyahs} آية • ${_target.summaryAr}'),
              _SummaryRow(palette: palette, label: 'الوتيرة', value: _schedule.paceSummaryAr),
              _SummaryRow(palette: palette, label: 'عدد الجلسات', value: '${preview.sessions.length} جلسة'),
              _SummaryRow(palette: palette, label: 'أيام الحفظ الجديد', value: '${preview.newHifzDaysCount} يومًا'),
              _SummaryRow(palette: palette, label: 'أيام المراجعة المجدولة', value: '${preview.reviewDaysCount} يومًا'),
              _SummaryRow(palette: palette, label: 'المدة التقديرية', value: '${preview.totalWeeksCount} أسبوعًا'),
              if (preview.estimatedFinishDateIso != null)
                _SummaryRow(
                  palette: palette,
                  label: 'تاريخ الإتمام المتوقع',
                  value: formatShortArabicDate(preview.estimatedFinishDateIso!),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'معاينة الأسبوع الأول',
          style: AppTypography.uiBody(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        for (final s in week1)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: QuranDoubleGoldCard(
              palette: palette,
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: s.kind == HifzSessionKind.review
                          ? palette.sagePastel
                          : palette.roseWash,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      s.kind.labelAr,
                      style: AppTypography.uiBody(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: s.kind == HifzSessionKind.review
                            ? palette.sageText
                            : palette.deepGold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.titleAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBody(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${parseIsoDate(s.scheduledDateIso).day}/${parseIsoDate(s.scheduledDateIso).month}',
                    style: AppTypography.phonetic(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final VoidCallback onTap;

  const _PresetChip({
    required this.palette,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: AppTypography.uiBody(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: palette.deepGold,
        ),
      ),
      backgroundColor: palette.roseWash,
      side: BorderSide(color: palette.goldBorder.withValues(alpha: 0.7)),
      onPressed: onTap,
    );
  }
}

class _PacePresetCard extends StatelessWidget {
  final QuranThemePalette palette;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PacePresetCard({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return QuranDoubleGoldCard(
      palette: palette,
      highlighted: selected,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTypography.uiBody(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.uiBody(
              fontSize: 11.5,
              color: palette.deepGold,
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahAyahRow extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final String surahName;
  final int verse;
  final int maxVerse;
  final VoidCallback onPickSurah;
  final ValueChanged<int> onVerseChanged;

  const _SurahAyahRow({
    required this.palette,
    required this.label,
    required this.surahName,
    required this.verse,
    required this.maxVerse,
    required this.onPickSurah,
    required this.onVerseChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 62,
          child: Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 12.5,
              color: palette.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: OutlinedButton(
            onPressed: onPickSurah,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: palette.goldBorder),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'سورة $surahName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.uiBody(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'الآية',
          style: AppTypography.uiBody(
            fontSize: 11.5,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: palette.softSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.cardBorder),
          ),
          child: DropdownButton<int>(
            value: verse.clamp(1, maxVerse),
            underline: const SizedBox.shrink(),
            dropdownColor: palette.sheetBackground,
            iconEnabledColor: palette.deepGold,
            style: AppTypography.phonetic(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
            items: List.generate(
              maxVerse,
              (i) => DropdownMenuItem(
                value: i + 1,
                child: Text(
                  '${i + 1}',
                  style: AppTypography.phonetic(
                    fontSize: 13,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
            onChanged: (v) {
              if (v != null) onVerseChanged(v);
            },
          ),
        ),
      ],
    );
  }
}

class _NumberSelectionGrid extends StatelessWidget {
  final QuranThemePalette palette;
  final int totalCount;
  final List<int> selectedIds;
  final ValueChanged<int> onToggle;

  const _NumberSelectionGrid({
    required this.palette,
    required this.totalCount,
    required this.selectedIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final selectedSet = selectedIds.toSet();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1.25,
      ),
      itemCount: totalCount,
      itemBuilder: (_, idx) {
        final num = idx + 1;
        final sel = selectedSet.contains(num);
        return Material(
          color: sel ? palette.deepGold : palette.softSurface,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => onToggle(num),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: sel
                      ? palette.deepGold
                      : palette.cardBorder.withValues(alpha: 0.9),
                  width: sel ? 1.2 : 0.9,
                ),
              ),
              child: Text(
                '$num',
                style: AppTypography.phonetic(
                  fontSize: 12,
                  fontWeight: sel ? FontWeight.w700 : FontWeight.w600,
                  color: sel ? Colors.white : palette.textPrimary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final QuranThemePalette palette;
  final String label;
  final String value;

  const _SummaryRow({
    required this.palette,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: AppTypography.uiBody(
                fontSize: 12.5,
                color: palette.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: AppTypography.uiBody(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
