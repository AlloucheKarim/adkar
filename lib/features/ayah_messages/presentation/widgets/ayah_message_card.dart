import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/transitions.dart';
import '../../../../shared/share_card_sheet.dart';
import '../../../../shared/silk_ribbon_diary_chrome.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/presentation/providers/quran_providers.dart';
import '../../../quran/presentation/screens/quran_reader_screen.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../../quran_sync/presentation/sync_status_screen.dart';
import '../../../quran_tafsir/presentation/tafsir_sheet.dart';
import '../../data/repositories/ayah_messages_repository.dart';
import '../../domain/models/ayah_message.dart';
import '../providers/ayah_messages_providers.dart';
import 'ayah_reflection_sheet.dart';

/// البطاقة الكاملة لـ «آية ورسالة» بتصميم رسالة عتيقة مزهّرة (نهاري وليلي).
/// تُستخدم في «رسالة اليوم» وعند فتح أي رسالة من المواضيع أو المفضلة أو التاريخ.
class AyahMessageDetailBody extends ConsumerWidget {
  final AyahMessage message;
  final QuranThemePalette palette;
  final int? cycleDayNumber;
  final int? totalCycleMessages;
  final VoidCallback? onRandom;
  final VoidCallback? onReturnToToday;
  final bool showSimpleMeaning;
  final bool showReflectionQuestion;

  const AyahMessageDetailBody({
    super.key,
    required this.message,
    required this.palette,
    this.cycleDayNumber,
    this.totalCycleMessages,
    this.onRandom,
    this.onReturnToToday,
    this.showSimpleMeaning = true,
    this.showReflectionQuestion = true,
  });

  Future<void> _playSingleAyah(
    BuildContext context,
    WidgetRef ref,
    String? chapterName,
  ) async {
    final audioService = ref.read(quranAudioServiceProvider);
    final currentState = audioService.state;
    if (currentState.isPlaying && currentState.verseKey == message.verseKey) {
      await audioService.stop();
      return;
    }

    try {
      final reciters = await ref.read(quranAyahRecitersProvider.future);
      final selectedId = ref.read(quranReadingSettingsProvider).selectedReciterId;
      QuranReciter? reciter;
      for (final r in reciters) {
        if (r.id == selectedId && r.scope == RecitationScope.ayah) {
          reciter = r;
          break;
        }
      }
      reciter ??= reciters.isNotEmpty ? reciters.first : null;
      if (reciter == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا يوجد قارئ «آية بآية» متاح حاليًا للاستماع.'),
            ),
          );
        }
        return;
      }

      await ref.read(ayahMessagesRepositoryProvider).playSingleAyah(
            audioService: audioService,
            reciter: reciter,
            message: message,
            chapterName: chapterName,
          );
    } on SingleAyahAudioUnavailableException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.messageAr)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذّر تشغيل صوت الآية. تحققي من الاتصال بالإنترنت.'),
          ),
        );
      }
    }
  }

  Future<void> _openMushaf(BuildContext context, WidgetRef ref) async {
    final chapter =
        await ref.read(quranRepositoryProvider).getChapterById(message.surahNumber);
    if (!context.mounted) return;
    if (chapter == null) {
      Navigator.push(
        context,
        BookPageRoute(page: const QuranSyncStatusScreen()),
      );
      return;
    }
    Navigator.push(
      context,
      BookPageRoute(
        page: QuranReaderScreen(
          chapter: chapter,
          initialVerseKey: message.verseKey,
        ),
      ),
    );
  }

  void _openTafsir(
    BuildContext context,
    QuranVerse verse,
    String chapterNameArabic,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuranTafsirSheet(
        verse: verse,
        chapterNameArabic: chapterNameArabic,
      ),
    );
  }

  void _shareMessage(
    BuildContext context,
    QuranVerse? verse,
    String? chapterNameArabic,
  ) {
    final source = chapterNameArabic != null && chapterNameArabic.isNotEmpty
        ? 'سورة $chapterNameArabic • آية ${message.ayahNumber}'
        : 'آية ${message.verseKey}';
    // لا تُضمّن الملاحظات الشخصية أبدًا في المشاركة التلقائية.
    ShareCardSheet.show(
      context,
      text: verse?.textUthmani ?? message.heartMessage,
      secondaryArabicText: verse != null ? message.heartMessage : message.dua,
      sourceLabel: source,
      badgeLabel: 'آيَةٌ وَرِسَالَةٌ',
      isQuranVerse: verse != null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verseAsync = ref.watch(ayahMessageVerseProvider(message.verseKey));
    final chaptersAsync = ref.watch(quranChaptersProvider);
    final prefsAsync = ref.watch(ayahMessagesPrefsProvider);
    final todayKey = ref.watch(ayahTodayDateKeyProvider);
    final actionAsync =
        ref.watch(ayahActionStatusProvider((message.id, todayKey)));
    final reflectionsAsync =
        ref.watch(ayahReflectionsByMessageProvider(message.id));
    final audioState = ref.watch(quranAudioStateProvider).value;

    final chapter = chaptersAsync.maybeWhen(
      data: (list) {
        for (final c in list) {
          if (c.id == message.surahNumber) return c;
        }
        return null;
      },
      orElse: () => null,
    );
    final chapterName = chapter?.nameArabic;
    final isFav = prefsAsync.value?.isFavorite(message.id) ?? false;
    final currentAction =
        actionAsync.value ?? AyahMessageActionStatus.notStarted;
    final notesCount = reflectionsAsync.value?.length ?? 0;
    final isThisPlaying = audioState != null &&
        audioState.isPlaying &&
        audioState.verseKey == message.verseKey;
    final isThisLoading = audioState != null &&
        audioState.isLoading &&
        audioState.verseKey == message.verseKey;

    final verse = verseAsync.value;
    final refPill = chapterName != null && chapterName.isNotEmpty
        ? 'سورة $chapterName • آية ${message.ayahNumber}'
        : 'آية ${message.verseKey}';

    final roseAccent = palette.isNightMode
        ? const Color(0xFFF0C6D3)
        : const Color(0xFF9C5B6E);
    final silk = SilkRibbonPalette(palette.isNightMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // === النصف العلوي المخملي + شريط الحرير الوردي المتدلي ===
        Stack(
          children: [
            Container(
              width: double.infinity,
              color: silk.upperSurface,
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // شريط وصفي همسي خفيف (بعيد عن شريط الحرير في أقصى اليسار)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 22),
                    child: Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Icon(
                                Icons.local_florist_outlined,
                                size: 13.5,
                                color: palette.deepGold.withValues(alpha: 0.9),
                              ),
                              Text(
                                message.categoryLabelAr,
                                style: AppTypography.uiBody(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textSecondary,
                                ),
                              ),
                              if (cycleDayNumber != null &&
                                  totalCycleMessages != null) ...[
                                Text(
                                  '•',
                                  style: TextStyle(
                                    color: palette.deepGold.withValues(alpha: 0.55),
                                    fontSize: 12,
                                  ),
                                ),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '$cycleDayNumber / $totalCycleMessages',
                                    style: AppTypography.uiBody(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: palette.deepGold.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ),
                              ],
                              if (kDebugMode && !message.isApproved)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: roseAccent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'قيد المراجعة',
                                    style: AppTypography.uiBody(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: roseAccent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onReturnToToday != null)
                          TextButton.icon(
                            onPressed: onReturnToToday,
                            icon: Icon(
                              Icons.today_rounded,
                              size: 15,
                              color: palette.deepGold,
                            ),
                            label: Text(
                              'لليوم',
                              style: AppTypography.uiBody(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.deepGold,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        if (onRandom != null)
                          IconButton(
                            tooltip: 'رسالة عشوائية',
                            visualDensity: VisualDensity.compact,
                            constraints:
                                const BoxConstraints(minWidth: 32, minHeight: 32),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.shuffle_rounded,
                              size: 17,
                              color: palette.deepGold.withValues(alpha: 0.85),
                            ),
                            onPressed: onRandom,
                          ),
                        IconButton(
                          tooltip: isFav ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
                          visualDensity: VisualDensity.compact,
                          constraints:
                              const BoxConstraints(minWidth: 32, minHeight: 32),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color:
                                isFav ? const Color(0xFFD16D89) : palette.deepGold,
                          ),
                          onPressed: () => ref
                              .read(ayahMessagesPrefsProvider.notifier)
                              .toggleFavorite(message.id),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 1. الآية الكريمة تطفو وسط هالة ذهبية ناعمة
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        radius: 0.9,
                        colors: [
                          palette.deepGold.withValues(
                            alpha: palette.isNightMode ? 0.16 : 0.18,
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        if (verseAsync.isLoading)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: palette.deepGold,
                              ),
                            ),
                          )
                        else if (verse != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '﴿ ${verse.textUthmani} ﴾',
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: AppTypography.scheherazade(
                                fontSize:
                                    verse.textUthmani.length > 180 ? 22.5 : 26,
                                color: palette.textPrimary,
                              ).copyWith(height: 2.05),
                            ),
                          )
                        else
                          Column(
                            children: [
                              Icon(
                                Icons.cloud_download_outlined,
                                size: 28,
                                color: palette.deepGold.withValues(alpha: 0.85),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'نص الآية غير محفوظ محليًا بعد (رواية حفص).',
                                textAlign: TextAlign.center,
                                style: AppTypography.arabic(fontSize: 15.5)
                                    .copyWith(color: palette.textPrimary),
                              ),
                              const SizedBox(height: 6),
                              TextButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  BookPageRoute(
                                    page: const QuranSyncStatusScreen(),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.sync_rounded,
                                  size: 16,
                                  color: palette.deepGold,
                                ),
                                label: Text(
                                  'مزامنة القرآن للعرض بدون إنترنت',
                                  style: AppTypography.uiBody(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: palette.deepGold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 12),
                        Text(
                          refPill,
                          textAlign: TextAlign.center,
                          style: AppTypography.uiBody(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: palette.deepGold.withValues(alpha: 0.92),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _VerseActionBtn(
                                icon: isThisLoading
                                    ? Icons.hourglass_top_rounded
                                    : (isThisPlaying
                                        ? Icons.stop_rounded
                                        : Icons.headphones_outlined),
                                label: isThisPlaying ? 'إيقاف' : 'استماع',
                                palette: palette,
                                active: isThisPlaying,
                                onTap: () => _playSingleAyah(
                                  context,
                                  ref,
                                  chapterName,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _VerseActionBtn(
                                icon: Icons.auto_stories_outlined,
                                label: 'المصحف',
                                palette: palette,
                                onTap: () => _openMushaf(context, ref),
                              ),
                            ),
                            Expanded(
                              child: _VerseActionBtn(
                                icon: Icons.menu_book_outlined,
                                label: 'التفسير',
                                palette: palette,
                                onTap: verse == null
                                    ? null
                                    : () => _openTafsir(
                                          context,
                                          verse,
                                          chapterName ?? '',
                                        ),
                              ),
                            ),
                            Expanded(
                              child: _VerseActionBtn(
                                icon: Icons.share_outlined,
                                label: 'مشاركة',
                                palette: palette,
                                onTap: () => _shareMessage(
                                  context,
                                  verse,
                                  chapterName,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // شريط الحرير المتدلّي بانسيابية والتفاف طبيعي على اليسار
            Positioned(
              top: -2,
              left: 0,
              child: SilkRibbonBookmark(
                palette: silk,
                ribbonHeight: 148,
                width: 44,
              ),
            ),
          ],
        ),

        // === الموجة المخيطة بالغُرز الذهبية ===
        SilkStitchedWaveDivider(palette: silk, height: 46),

        // === النصف السفلي الدافئ (موف مخملي ليلاً / وردي عتيق نهاراً) بلا أي صناديق ===
        Container(
          width: double.infinity,
          color: silk.lowerSurface,
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 2. رسالة إلى قلبكِ
              _SectionBadgeHeader(
                icon: Icons.favorite_outline_rounded,
                title: 'رسالة إلى قلبكِ',
                accent: palette.deepGold,
                textColor: palette.deepGold,
              ),
              const SizedBox(height: 10),
              Text(
                message.heartMessage,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTypography.arabic(fontSize: 20.5).copyWith(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.85,
                ),
              ),

        // 3. فهم مبسّط — نص مفتوح هادئ بدون صندوق
        if (showSimpleMeaning) ...[
          SilkInnerDottedRule(color: palette.deepGold),
          _OpenEditorialSection(
            palette: palette,
            icon: Icons.lightbulb_outline_rounded,
            title: 'فهم مبسّط',
            footnote: 'صياغة تقريبية • للتفسير الموثّق افتحي زر «التفسير» أعلاه',
            body: message.simpleMeaning,
          ),
        ],

        // 4. سؤال تأمّل — همسة تأمّلية مفتوحة
        if (showReflectionQuestion) ...[
          SilkInnerDottedRule(color: palette.deepGold),
          _OpenEditorialSection(
            palette: palette,
            icon: Icons.psychology_alt_outlined,
            title: 'سؤال تأمّل',
            body: message.reflectionQuestion,
            bodySize: 18,
            accentColor: roseAccent,
          ),
        ],

        // 5. أطبّقها اليوم — مفتوحة بدون صندوق ثقيل
        SilkInnerDottedRule(color: palette.deepGold),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionBadgeHeader(
                icon: Icons.spa_outlined,
                title: 'أطبّقها اليوم',
                accent: palette.deepGold,
                textColor: palette.deepGold,
              ),
              const SizedBox(height: 9),
              Text(
                message.dailyAction,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTypography.arabic(fontSize: 16.5).copyWith(
                  color: palette.textPrimary,
                  height: 1.75,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 7,
                runSpacing: 7,
                children: AyahMessageActionStatus.values.map((status) {
                  final selected = currentAction == status;
                  final activeBg = switch (status) {
                    AyahMessageActionStatus.completed =>
                      const Color(0xFF6B9E78).withValues(alpha: 0.22),
                    AyahMessageActionStatus.committed =>
                      palette.deepGold.withValues(alpha: 0.18),
                    AyahMessageActionStatus.postponed =>
                      const Color(0xFFC992A2).withValues(alpha: 0.20),
                    AyahMessageActionStatus.notStarted =>
                      palette.textSecondary.withValues(alpha: 0.12),
                  };
                  final activeBorder = switch (status) {
                    AyahMessageActionStatus.completed =>
                      const Color(0xFF6B9E78),
                    AyahMessageActionStatus.committed => palette.deepGold,
                    AyahMessageActionStatus.postponed =>
                      const Color(0xFFC992A2),
                    AyahMessageActionStatus.notStarted => palette.goldBorder,
                  };
                  return Material(
                    color: selected ? activeBg : Colors.transparent,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: selected
                            ? activeBorder.withValues(alpha: 0.85)
                            : palette.goldBorder.withValues(alpha: 0.28),
                        width: selected ? 1.0 : 0.75,
                      ),
                    ),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => ref
                          .read(ayahDailyActionsProvider.notifier)
                          .setStatus(
                            messageId: message.id,
                            status: status,
                            dateKey: todayKey,
                          ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5.5,
                        ),
                        child: Text(
                          status.labelAr,
                          style: AppTypography.uiBody(
                            fontSize: 11.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? palette.textPrimary
                                : palette.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(growable: false),
              ),
            ],
          ),
        ),

        // 6. دعاء شخصي مفتوح على الخلفية
        SilkInnerDottedRule(color: palette.deepGold),
        _OpenEditorialSection(
          palette: palette,
          icon: Icons.volunteer_activism_outlined,
          title: 'دعاء',
          badge: message.duaType == 'personal' ? 'دعاء شخصي' : null,
          body: message.dua,
          bodySize: 17.5,
        ),

        // 7. رابط همسي لطيف لإضافة تدبّر خاص في دفتر «تدبّراتي»
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: () => AyahReflectionSheet.show(
              context,
              message: message,
              chapterNameArabic: chapterName,
              palette: palette,
              onSave: (content) async {
                await ref
                    .read(ayahReflectionsProvider.notifier)
                    .createReflection(message: message, content: content);
              },
            ),
            icon: Icon(
              Icons.edit_note_rounded,
              size: 19,
              color: palette.deepGold,
            ),
            label: Text(
              notesCount > 0
                  ? 'أضيفي تدبّرًا خاصًّا ($notesCount محفوظ)'
                  : 'أضيفي تدبّرًا خاصًّا في دفتري',
              style: AppTypography.uiBody(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.deepGold,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
          ),
        ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VerseActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final QuranThemePalette palette;
  final VoidCallback? onTap;
  final bool active;

  const _VerseActionBtn({
    required this.icon,
    required this.label,
    required this.palette,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = !enabled
        ? palette.textSecondary.withValues(alpha: 0.38)
        : (active ? const Color(0xFFD16D89) : palette.deepGold);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: fg),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.uiBody(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: enabled
                    ? (active ? const Color(0xFFD16D89) : palette.textPrimary)
                    : palette.textSecondary.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionBadgeHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? badge;
  final Color accent;
  final Color textColor;

  const _SectionBadgeHeader({
    required this.icon,
    required this.title,
    this.badge,
    required this.accent,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 4,
      children: [
        Icon(icon, size: 17, color: accent),
        Text(
          title,
          style: AppTypography.arabic(fontSize: 16).copyWith(
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1.5),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              badge!,
              style: AppTypography.uiBody(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ),
      ],
    );
  }
}

class _OpenEditorialSection extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String title;
  final String? badge;
  final String? footnote;
  final String body;
  final double bodySize;
  final Color? accentColor;

  const _OpenEditorialSection({
    required this.palette,
    required this.icon,
    required this.title,
    this.badge,
    this.footnote,
    required this.body,
    this.bodySize = 16.5,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? palette.deepGold;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Column(
        children: [
          _SectionBadgeHeader(
            icon: icon,
            title: title,
            badge: badge,
            accent: accent,
            textColor: accent,
          ),
          const SizedBox(height: 9),
          Text(
            body,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.arabic(fontSize: bodySize).copyWith(
              color: palette.textPrimary.withValues(alpha: 0.94),
              height: 1.8,
            ),
          ),
          if (footnote != null) ...[
            const SizedBox(height: 7),
            Text(
              footnote!,
              textAlign: TextAlign.center,
              style: AppTypography.uiBody(
                fontSize: 10.6,
                color: palette.textSecondary.withValues(alpha: 0.78),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
