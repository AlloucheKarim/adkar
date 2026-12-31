import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../../shared/scaffold_with_background.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../services/content_sync_service.dart';

/// شاشة حالة المزامنة والتحقق من سلامة النص القرآني.
class QuranSyncStatusScreen extends ConsumerStatefulWidget {
  const QuranSyncStatusScreen({super.key});

  @override
  ConsumerState<QuranSyncStatusScreen> createState() =>
      _QuranSyncStatusScreenState();
}

class _QuranSyncStatusScreenState extends ConsumerState<QuranSyncStatusScreen> {
  bool _running = false;
  QuranIntegrityReport? _integrityReport;

  Future<void> _runSync({bool forceBootstrap = false}) async {
    if (_running) return;
    setState(() => _running = true);
    try {
      final settings = ref.read(quranReadingSettingsProvider);
      final spec = SyncResourceSpec(
        includeQuranCore: true,
        translationIds: settings.selectedTranslationId != null
            ? [settings.selectedTranslationId!]
            : const [],
        wordByWordTranslationIds: settings.selectedWordByWordId != null
            ? [settings.selectedWordByWordId!]
            : const [806],
        tafsirIds: settings.selectedTafsirId != null
            ? [settings.selectedTafsirId!]
            : const [],
      );
      await ref
          .read(contentSyncServiceProvider)
          .sync(spec, forceBootstrap: forceBootstrap);
      if (!mounted) return;
      ref.invalidate(quranChaptersProvider);
      ref.invalidate(quranSyncStatesProvider);
      ref.invalidate(quranCachedStatsProvider);
    } catch (e) {
      if (!mounted) return;
      ref.invalidate(quranSyncStatesProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'تعذّرت المزامنة. راجعي سجل المزامنة بالأسفل لمزيد من التفاصيل.',
          ),
          backgroundColor: Colors.redAccent.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _checkIntegrity() async {
    final report =
        await ref.read(quranRepositoryProvider).verifyLocalIntegrity();
    if (!mounted) return;
    setState(() => _integrityReport = report);
  }

  @override
  Widget build(BuildContext context) {
    final apiConfigured = ref.watch(quranApiClientProvider).isConfigured;
    final statesAsync = ref.watch(quranSyncStatesProvider);
    final statsAsync = ref.watch(quranCachedStatsProvider);
    final syncEvent = ref.watch(syncProgressStreamProvider).value;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return ScaffoldWithBackground(
          body: SafeArea(
            child: Column(
              children: [
                QuranVintageHeader(
                  palette: palette,
                  title: 'الْمُزَامَنَةُ وَالتَّحَقُّقُ',
                  fontSize: 24,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    children: [
                      QuranDoubleGoldCard(
                        palette: palette,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                QuranGoldMedallion(
                                  palette: palette,
                                  icon: apiConfigured
                                      ? Icons.cloud_done_rounded
                                      : Icons.cloud_off_rounded,
                                  size: 42,
                                  iconSize: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'حالة خادم Quran Foundation',
                                        style: AppTypography.uiBody(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        apiConfigured
                                            ? 'مُعد ومتصل بأمان دون تخزين أي مفاتيح داخل التطبيق.'
                                            : 'غير مُعد: يُرجى تمرير رابط الخادم عند التشغيل.',
                                        style: AppTypography.uiBody(
                                          fontSize: 12.5,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            statsAsync.when(
                              data: (s) => Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.roseWash,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: palette.goldBorder
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Text(
                                  'المحتوى المحلي: ${s.chapters} سورة • ${s.verses} آية',
                                  style: AppTypography.uiBody(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: palette.deepGold,
                                  ),
                                ),
                              ),
                              loading: () => LinearProgressIndicator(
                                color: palette.deepGold,
                                backgroundColor: palette.cardBorder,
                              ),
                              error: (_, _) => const SizedBox.shrink(),
                            ),
                            if (syncEvent != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                syncEvent.isRunning
                                    ? (syncEvent.message ?? 'جارٍ المزامنة…')
                                    : (syncEvent.succeeded
                                        ? 'تمت المزامنة بنجاح.'
                                        : 'تعذرت المزامنة، تم الاحتفاظ بالبيانات المحلية.'),
                                style: AppTypography.uiBody(
                                  fontSize: 12,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _running || !apiConfigured
                                      ? null
                                      : () => _runSync(),
                                  icon: const Icon(Icons.sync_rounded, size: 18),
                                  label: Text(
                                    _running ? 'جارٍ المزامنة…' : 'مزامنة الآن',
                                    style: AppTypography.uiBody(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: (_running || !apiConfigured)
                                          ? palette.textSecondary.withValues(
                                              alpha: 0.6,
                                            )
                                          : Colors.white,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: palette.deepGold,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: palette
                                        .cardBorder
                                        .withValues(alpha: 0.6),
                                    disabledForegroundColor: palette
                                        .textSecondary
                                        .withValues(alpha: 0.6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _running || !apiConfigured
                                      ? null
                                      : () => _runSync(forceBootstrap: true),
                                  icon: const Icon(
                                    Icons.restart_alt_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    'إعادة كاملة',
                                    style: AppTypography.uiBody(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: (_running || !apiConfigured)
                                          ? palette.textSecondary.withValues(
                                              alpha: 0.5,
                                            )
                                          : palette.deepGold,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: palette.deepGold,
                                    disabledForegroundColor: palette
                                        .textSecondary
                                        .withValues(alpha: 0.5),
                                    side: BorderSide(
                                      color: (_running || !apiConfigured)
                                          ? palette.cardBorder
                                          : palette.goldBorder,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _checkIntegrity,
                                  icon: const Icon(
                                    Icons.verified_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    'التحقق من السلامة',
                                    style: AppTypography.uiBody(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: palette.deepGold,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: palette.deepGold,
                                    side: BorderSide(
                                      color: palette.goldBorder,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_integrityReport != null) ...[
                        const SizedBox(height: 12),
                        QuranDoubleGoldCard(
                          palette: palette,
                          backgroundColor: palette.softSurface,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _integrityReport!.isValid
                                        ? Icons.verified_rounded
                                        : Icons.warning_amber_rounded,
                                    size: 20,
                                    color: _integrityReport!.isValid
                                        ? palette.sageText
                                        : Colors.redAccent,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _integrityReport!.isValid
                                        ? 'سلامة البيانات مؤكدة'
                                        : 'تم رصد ملاحظات',
                                    style: AppTypography.uiBody(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'تم فحص ${_integrityReport!.chapterCount} سورة و ${_integrityReport!.verseCount} آية.',
                                style: AppTypography.uiBody(
                                  fontSize: 12.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                              for (final issue in _integrityReport!.issues)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '• $issue',
                                    style: AppTypography.uiBody(
                                      fontSize: 12,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'سجل مزامنة الموارد',
                          style: AppTypography.uiBody(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      statesAsync.when(
                        loading: () => LinearProgressIndicator(
                          color: palette.deepGold,
                          backgroundColor: palette.cardBorder,
                        ),
                        error: (_, _) => const SizedBox.shrink(),
                        data: (states) {
                          if (states.isEmpty) {
                            return QuranDoubleGoldCard(
                              palette: palette,
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'لم تتم أي عملية مزامنة بعد.',
                                textAlign: TextAlign.center,
                                style: AppTypography.uiBody(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: states.map((s) {
                              final statusAr = switch (s.status) {
                                'ok' => 'مكتمل',
                                'syncing' => 'جارٍ المزامنة',
                                'error' => 'خطأ',
                                _ => s.status,
                              };
                              final isOk = s.status == 'ok';
                              return QuranDoubleGoldCard(
                                palette: palette,
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    QuranGoldMedallion(
                                      palette: palette,
                                      icon: isOk
                                          ? Icons.check_rounded
                                          : Icons.sync_problem_rounded,
                                      size: 36,
                                      iconSize: 18,
                                      color: isOk
                                          ? palette.sageText
                                          : palette.deepGold,
                                      backgroundColor: isOk
                                          ? palette.sagePastel
                                          : palette.roseWash,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: Text(
                                              s.resourceFilter,
                                              style: AppTypography.phonetic(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: palette.deepGold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'الحالة: $statusAr • آخر مزامنة: ${s.lastSuccessfulSync?.toLocal().toString().split('.').first ?? 'لم تتم بعد'}',
                                            style: AppTypography.uiBody(
                                              fontSize: 12,
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                          if (!isOk &&
                                              s.lastError != null &&
                                              s.lastError!.trim().isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Directionality(
                                              textDirection: TextDirection.ltr,
                                              child: Text(
                                                s.lastError!.trim(),
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.phonetic(
                                                  fontSize: 10.5,
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(growable: false),
                          );
                        },
                      ),
                    ],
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
