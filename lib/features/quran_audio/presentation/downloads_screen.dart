import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/storage/quran_audio_file_store.dart';
import '../../../core/theme_service.dart';
import '../../../shared/scaffold_with_background.dart';
import '../../quran/data/services/qcf_page_service.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../quran/presentation/widgets/quran_vintage_chrome.dart';

/// شاشة إدارة التنزيلات الصوتية وحزم خطوط المصحف (QCF) للعمل دون إنترنت.
class QuranDownloadsScreen extends ConsumerStatefulWidget {
  const QuranDownloadsScreen({super.key});

  @override
  ConsumerState<QuranDownloadsScreen> createState() =>
      _QuranDownloadsScreenState();
}

class _QuranDownloadsScreenState extends ConsumerState<QuranDownloadsScreen> {
  bool _downloadingFonts = false;
  bool _cancelRequested = false;
  int _selectedJuz = 30;
  String? _activePackLabel;
  int _donePages = 0;
  int _totalPages = 0;
  int _succeededPages = 0;
  String? _lastPackSummary;

  Future<void> _startFontPack({
    required String label,
    required int startPage,
    required int endPage,
  }) async {
    if (_downloadingFonts) return;
    final apiClient = ref.read(quranApiClientProvider);
    final useTajweed = ref.read(quranReadingSettingsProvider).showTajweed;

    setState(() {
      _downloadingFonts = true;
      _cancelRequested = false;
      _activePackLabel = label;
      _donePages = 0;
      _totalPages = endPage - startPage + 1;
      _succeededPages = 0;
      _lastPackSummary = null;
    });

    final result = await QcfPageService.instance.downloadPageRange(
      apiClient: apiClient,
      startPage: startPage,
      endPage: endPage,
      useTajweedFont: useTajweed,
      isCancelled: () => _cancelRequested,
      onProgress: (done, total, succeeded) {
        if (!mounted) return;
        setState(() {
          _donePages = done;
          _totalPages = total;
          _succeededPages = succeeded;
        });
      },
    );

    if (!mounted) return;
    setState(() {
      _downloadingFonts = false;
      _activePackLabel = null;
      _lastPackSummary = result.cancelled
          ? 'تم إيقاف التنزيل عند ${result.succeeded} / ${result.total} صفحة.'
          : 'اكتمل تنزيل ${result.succeeded} من أصل ${result.total} صفحة.';
    });
  }

  @override
  void dispose() {
    _cancelRequested = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final downloadsAsync = ref.watch(quranDownloadsProvider);
    final audioService = ref.read(quranAudioServiceProvider);
    final useTajweed = ref.watch(
      quranReadingSettingsProvider.select((s) => s.showTajweed),
    );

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
                  title: 'التَّنْزِيلَاتُ وَالْخُطُوطُ',
                  fontSize: 24,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    children: [
                      // قسم تنزيل خطوط المصحف QCF للعمل دون إنترنت
                      QuranDoubleGoldCard(
                        palette: palette,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                QuranGoldMedallion(
                                  palette: palette,
                                  icon: Icons.font_download_outlined,
                                  size: 40,
                                  iconSize: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'تَحْمِيلُ خُطُوطِ الْمُصْحَفِ (QCF)',
                                        style: AppTypography.uiBody(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        useTajweed
                                            ? 'النسخة المحددة: مصحف التجويد الملوّن'
                                            : 'النسخة المحددة: المصحف العثماني الكلاسيكي',
                                        style: AppTypography.uiBody(
                                          fontSize: 11.5,
                                          color: palette.deepGold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (kIsWeb) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.roseWash,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: palette.goldBorder
                                        .withValues(alpha: 0.55),
                                  ),
                                ),
                                child: Text(
                                  'في نسخة المتصفح تُحفَظ الخطوط مؤقتًا في الذاكرة فقط؛ وفي تطبيق الهاتف تُحفَظ دائمًا دون إنترنت.',
                                  style: AppTypography.uiBody(
                                    fontSize: 11.5,
                                    color: palette.textSecondary,
                                  ).copyWith(height: 1.45),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            if (_downloadingFonts) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'جارٍ تحميل $_activePackLabel ($_donePages/$_totalPages)…',
                                      style: AppTypography.uiBody(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        setState(() => _cancelRequested = true),
                                    child: Text(
                                      'إلغاء',
                                      style: AppTypography.uiBody(
                                        fontSize: 12,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: _totalPages <= 0
                                      ? null
                                      : (_donePages / _totalPages)
                                          .clamp(0.0, 1.0),
                                  minHeight: 8,
                                  backgroundColor: palette.cardBorder,
                                  valueColor: AlwaysStoppedAnimation(
                                    palette.deepGold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'تم تجهيز $_succeededPages صفحة بنجاح.',
                                style: AppTypography.uiBody(
                                  fontSize: 11.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ] else ...[
                              if (_lastPackSummary != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    _lastPackSummary!,
                                    style: AppTypography.uiBody(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: palette.deepGold,
                                    ),
                                  ),
                                ),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _startFontPack(
                                        label: 'الجزء 1',
                                        startPage: 1,
                                        endPage: 21,
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(
                                          color: palette.goldBorder,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: Text(
                                        'الجزء 1',
                                        style: AppTypography.uiBody(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _startFontPack(
                                        label: 'جزء عمّ (30)',
                                        startPage: 582,
                                        endPage: 604,
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(
                                          color: palette.goldBorder,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: Text(
                                        'جزء عمّ',
                                        style: AppTypography.uiBody(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _startFontPack(
                                        label: 'المصحف كاملًا',
                                        startPage: 1,
                                        endPage: 604,
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: palette.deepGold,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: Text(
                                        'المصحف كاملًا',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.uiBody(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Text(
                                    'تحميل جزء محدد:',
                                    style: AppTypography.uiBody(
                                      fontSize: 12.5,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.softSurface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: palette.cardBorder,
                                      ),
                                    ),
                                    child: DropdownButton<int>(
                                      value: _selectedJuz,
                                      underline: const SizedBox.shrink(),
                                      dropdownColor: palette.sheetBackground,
                                      items: List.generate(
                                        30,
                                        (i) => DropdownMenuItem(
                                          value: i + 1,
                                          child: Text('الجزء ${i + 1}'),
                                        ),
                                      ),
                                      onChanged: (v) {
                                        if (v != null) {
                                          setState(() => _selectedJuz = v);
                                        }
                                      },
                                    ),
                                  ),
                                  const Spacer(),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      final range =
                                          QcfPageService.pageRangeForJuz(
                                        _selectedJuz,
                                      );
                                      _startFontPack(
                                        label: 'الجزء $_selectedJuz',
                                        startPage: range.startPage,
                                        endPage: range.endPage,
                                      );
                                    },
                                    icon: Icon(
                                      Icons.download_rounded,
                                      size: 16,
                                      color: palette.deepGold,
                                    ),
                                    label: Text(
                                      'تنزيل',
                                      style: AppTypography.uiBody(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: palette.deepGold,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                        color: palette.goldBorder,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      // قسم التنزيلات الصوتية
                      FutureBuilder<int>(
                        future: audioService.getTotalDownloadedBytes(),
                        builder: (context, snapshot) {
                          final used = QuranAudioFileStore.formatBytes(
                            snapshot.data ?? 0,
                          );
                          return QuranDoubleGoldCard(
                            palette: palette,
                            backgroundColor: palette.softSurface,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                QuranGoldMedallion(
                                  palette: palette,
                                  icon: Icons.storage_rounded,
                                  size: 40,
                                  iconSize: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'المساحة الصوتية المستخدمة',
                                        style: AppTypography.uiBody(
                                          fontSize: 12.5,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        used,
                                        style: AppTypography.uiBody(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: palette.deepGold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      downloadsAsync.when(
                        loading: () => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: CircularProgressIndicator(
                              color: palette.deepGold,
                            ),
                          ),
                        ),
                        error: (_, _) => QuranEmptyStateCard(
                          palette: palette,
                          icon: Icons.error_outline_rounded,
                          title: 'تعذّر قراءة قائمة التنزيلات',
                          subtitle: 'حاولي إعادة فتح الصفحة بعد قليل.',
                        ),
                        data: (items) {
                          if (items.isEmpty) {
                            return QuranEmptyStateCard(
                              palette: palette,
                              icon: Icons.download_for_offline_outlined,
                              title: 'لا توجد تلاوات منزّلة بعد',
                              subtitle:
                                  'يمكنكِ تنزيل السور من لوحة التلاوة للاستماع إليها في أي وقت دون إنترنت.',
                            );
                          }
                          return Column(
                            children: [
                              for (final item in items) ...[
                                QuranDoubleGoldCard(
                                  palette: palette,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      QuranGoldMedallion(
                                        palette: palette,
                                        icon: item.status ==
                                                DownloadStatus.completed
                                            ? Icons.graphic_eq_rounded
                                            : Icons.downloading_rounded,
                                        size: 40,
                                        iconSize: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'سورة ${item.chapterId} • القارئ #${item.reciterId}',
                                              style: AppTypography.uiBody(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: palette.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${switch (item.status) {
                                                DownloadStatus.completed => 'مكتمل',
                                                DownloadStatus.downloading => 'جارٍ التنزيل…',
                                                DownloadStatus.failed => 'فشل التنزيل',
                                                DownloadStatus.paused => 'متوقف مؤقتاً',
                                                DownloadStatus.pending => 'في الانتظار',
                                              }} • ${QuranAudioFileStore.formatBytes(item.fileSize)}',
                                              style: AppTypography.uiBody(
                                                fontSize: 12,
                                                color: palette.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: palette.textSecondary,
                                        ),
                                        tooltip: 'حذف',
                                        onPressed: () async {
                                          await audioService
                                              .deleteDownload(item);
                                          ref.invalidate(
                                            quranDownloadsProvider,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ],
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
