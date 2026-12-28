import 'package:flutter/material.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../../shared/scaffold_with_background.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../services/quran_radio_service.dart';

/// شاشة `إذاعات القرآن الكريم` (بث مباشر عبر MP3Quran API v3)
/// مع زر **إيقاف** فوري وشريط سفلي أنيق.
class QuranRadioScreen extends StatefulWidget {
  const QuranRadioScreen({super.key});

  @override
  State<QuranRadioScreen> createState() => _QuranRadioScreenState();
}

class _QuranRadioScreenState extends State<QuranRadioScreen> {
  final QuranRadioService _radioService = QuranRadioService();
  final TextEditingController _searchController = TextEditingController();
  List<QuranRadioStation> _stations = const [];
  String _query = '';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _radioService.dispose();
    super.dispose();
  }

  Future<void> _loadStations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _radioService.fetchRadios(language: 'ar');
      if (!mounted) return;
      setState(() {
        _stations = list;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'تعذّر تحميل قائمة الإذاعات. تحققي من اتصال الإنترنت.';
      });
    }
  }

  void _openSleepTimerSheet(QuranThemePalette palette) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
          decoration: BoxDecoration(
            color: palette.sheetBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: palette.goldBorder),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    QuranGoldMedallion(
                      palette: palette,
                      icon: Icons.bedtime_outlined,
                      size: 38,
                      iconSize: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'مؤقت النوم الصوتي',
                        style: AppTypography.header(
                          fontSize: 20,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    QuranCircleIconButton(
                      palette: palette,
                      icon: Icons.close_rounded,
                      size: 34,
                      tooltip: 'إغلاق',
                      onTap: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final opt in const [
                      (minutes: 0, label: 'إيقاف المؤقت'),
                      (minutes: 15, label: '15 دقيقة'),
                      (minutes: 30, label: '30 دقيقة'),
                      (minutes: 45, label: '45 دقيقة'),
                      (minutes: 60, label: '60 دقيقة'),
                    ])
                      ChoiceChip(
                        label: Text(
                          opt.label,
                          style: AppTypography.uiBody(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: (opt.minutes == 0 &&
                                    _radioService.sleepRemainingSec == null)
                                ? Colors.white
                                : palette.textPrimary,
                          ),
                        ),
                        selected: opt.minutes == 0 &&
                            _radioService.sleepRemainingSec == null,
                        selectedColor: palette.deepGold,
                        backgroundColor: palette.softSurface,
                        side: BorderSide(color: palette.cardBorder),
                        onSelected: (_) {
                          _radioService.setSleepTimer(
                            opt.minutes > 0 ? opt.minutes : null,
                          );
                          Navigator.pop(ctx);
                        },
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);
        final filtered = _query.isEmpty
            ? _stations
            : _stations
                .where((s) => s.name.contains(_query))
                .toList(growable: false);

        return ScaffoldWithBackground(
          body: SafeArea(
            child: StreamBuilder<QuranRadioPlaybackState>(
              stream: _radioService.stateStream,
              initialData: _radioService.currentState,
              builder: (context, snapshot) {
                final st = snapshot.data ?? const QuranRadioPlaybackState();

                return Column(
                  children: [
                    QuranVintageHeader(
                      palette: palette,
                      title: 'إِذَاعَاتُ الْقُرْآنِ الْكَرِيمِ',
                      fontSize: 23,
                      trailing: QuranCircleIconButton(
                        palette: palette,
                        icon: Icons.refresh_rounded,
                        tooltip: 'تحديث القائمة',
                        onTap: _loadStations,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: QuranDoubleGoldCard(
                        palette: palette,
                        borderRadius: 24,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _query = v.trim()),
                          style: AppTypography.uiBody(
                            color: palette.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'ابحثي عن إذاعة أو قارئ…',
                            hintStyle: AppTypography.uiBody(
                              fontSize: 13.5,
                              color: palette.textSecondary,
                            ),
                            border: InputBorder.none,
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: palette.deepGold,
                            ),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'مسح البحث',
                                    icon: Icon(
                                      Icons.close_rounded,
                                      size: 19,
                                      color: palette.textSecondary,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _query = '');
                                    },
                                  ),
                          ),
                        ),
                      ),
                    ),
                    if (st.error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 4,
                        ),
                        child: Text(
                          st.error!,
                          textAlign: TextAlign.center,
                          style: AppTypography.uiBody(
                            fontSize: 12,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    Expanded(
                      child: _isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: palette.deepGold,
                              ),
                            )
                          : _error != null
                              ? QuranEmptyStateCard(
                                  palette: palette,
                                  icon: Icons.wifi_off_rounded,
                                  title: 'تعذّر تحميل الإذاعات',
                                  subtitle: _error!,
                                  action: ElevatedButton.icon(
                                    onPressed: _loadStations,
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('إعادة المحاولة'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: palette.deepGold,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                  ),
                                )
                              : filtered.isEmpty
                                  ? QuranEmptyStateCard(
                                      palette: palette,
                                      icon: Icons.radio_rounded,
                                      title: 'لا توجد إذاعة مطابقة لبحثكِ',
                                    )
                                  : ListView.separated(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        4,
                                        16,
                                        20,
                                      ),
                                      itemCount: filtered.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 9),
                                      itemBuilder: (_, index) {
                                        final station = filtered[index];
                                        final isSelected =
                                            _radioService.activeStation?.id ==
                                                station.id;

                                        return QuranDoubleGoldCard(
                                          palette: palette,
                                          highlighted: isSelected,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                          onTap: () => _radioService
                                              .toggleStation(station),
                                          child: Row(
                                            children: [
                                              QuranGoldMedallion(
                                                palette: palette,
                                                icon: isSelected
                                                    ? Icons.graphic_eq_rounded
                                                    : Icons.radio_rounded,
                                                size: 40,
                                                iconSize: 20,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Text(
                                                  station.name,
                                                  style: AppTypography.uiBody(
                                                    fontSize: 14.5,
                                                    fontWeight: isSelected
                                                        ? FontWeight.w600
                                                        : FontWeight.w500,
                                                    color: palette.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              if (isSelected)
                                                ElevatedButton.icon(
                                                  onPressed: _radioService.stop,
                                                  icon: const Icon(
                                                    Icons.stop_rounded,
                                                    size: 17,
                                                  ),
                                                  label: const Text('إيقاف'),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.redAccent.shade200,
                                                    foregroundColor:
                                                        Colors.white,
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                      horizontal: 10,
                                                      vertical: 6,
                                                    ),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        14,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              else
                                                Icon(
                                                  Icons
                                                      .play_circle_fill_rounded,
                                                  color: palette.deepGold,
                                                  size: 34,
                                                ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                    ),
                    // شريط سفلي أنيق لإيقاف البث في أي لحظة
                    if (_radioService.activeStation != null)
                      Container(
                        margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                        decoration: BoxDecoration(
                          color: palette.barBackground,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: palette.goldBorder.withValues(alpha: 0.72),
                          ),
                          boxShadow: palette.softShadow,
                        ),
                        child: Row(
                          children: [
                            if (st.loading)
                              Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: palette.deepGold,
                                  ),
                                ),
                              )
                            else
                              QuranGoldMedallion(
                                palette: palette,
                                icon: Icons.graphic_eq_rounded,
                                size: 36,
                                iconSize: 18,
                              ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _radioService.activeStation!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.uiBody(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: palette.barForeground,
                                    ),
                                  ),
                                  Text(
                                    st.loading
                                        ? 'جارٍ الاتصال بالبث…'
                                        : (st.sleepTimerRemainingSec != null
                                            ? 'البث يعمل • مؤقت النوم ${QuranRadioService.formatSleepRemaining(st.sleepTimerRemainingSec!)}'
                                            : 'البث المباشر يعمل'),
                                    style: AppTypography.uiBody(
                                      fontSize: 11.5,
                                      color: palette.deepGold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'مؤقت النوم',
                              icon: Icon(
                                st.sleepTimerRemainingSec != null
                                    ? Icons.bedtime_rounded
                                    : Icons.bedtime_outlined,
                                color: palette.deepGold,
                                size: 22,
                              ),
                              onPressed: () => _openSleepTimerSheet(palette),
                            ),
                            ElevatedButton.icon(
                              onPressed: _radioService.stop,
                              icon: const Icon(Icons.stop_rounded, size: 17),
                              label: const Text('إيقاف البث'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent.shade200,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
