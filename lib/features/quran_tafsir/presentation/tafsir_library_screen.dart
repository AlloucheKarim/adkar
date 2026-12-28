import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../../shared/scaffold_with_background.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../data/quranenc_tafsir_service.dart';

/// شاشة `التفاسير والمكتبة` بأسلوب أنيق وناعم متناسق مع هوية التطبيق،
/// مع إضافة **المختصر في التفسير بالفرنسية** (`QuranEnc`).
class TafsirLibraryScreen extends ConsumerStatefulWidget {
  const TafsirLibraryScreen({super.key});

  @override
  ConsumerState<TafsirLibraryScreen> createState() =>
      _TafsirLibraryScreenState();
}

class _TafsirLibraryScreenState extends ConsumerState<TafsirLibraryScreen> {
  bool _matchesLang(QuranResourceInfo item, String code) {
    final lang = (item.languageName ?? '').toLowerCase();
    return switch (code) {
      'english' => lang.contains('english') || lang == 'en',
      'french' =>
        lang.contains('french') || lang.contains('français') || lang == 'fr',
      'russian' => lang.contains('russian') || lang == 'ru',
      'arabic' => lang.contains('arabic') || lang == 'ar',
      _ => true,
    };
  }

  String _langLabelAr(String? raw) {
    final lang = (raw ?? '').toLowerCase();
    if (lang.contains('english') || lang == 'en') return 'الإنجليزية';
    if (lang.contains('french') || lang.contains('français') || lang == 'fr') {
      return 'الفرنسية';
    }
    if (lang.contains('russian') || lang == 'ru') return 'الروسية';
    if (lang.contains('arabic') || lang == 'ar') return 'العربية';
    if (lang.contains('urdu') || lang == 'ur') return 'الأردية';
    if (lang.contains('kurdish') || lang == 'ku') return 'الكردية';
    if (lang.contains('bengali') || lang == 'bn') return 'البنغالية';
    if (lang.contains('turkish') || lang == 'tr') return 'التركية';
    if (lang.contains('indonesian') || lang == 'id') return 'الإندونيسية';
    return raw ?? '';
  }

  Color _langTint(String? raw, bool isNight) {
    final lang = (raw ?? '').toLowerCase();
    if (lang.contains('arabic')) {
      return isNight ? const Color(0xFF6B5332) : const Color(0xFFF6E7CA);
    }
    if (lang.contains('french')) {
      return isNight ? const Color(0xFF6B3E4E) : const Color(0xFFF6D9E3);
    }
    if (lang.contains('english')) {
      return isNight ? const Color(0xFF395062) : const Color(0xFFD9E8F2);
    }
    if (lang.contains('russian')) {
      return isNight ? const Color(0xFF475748) : const Color(0xFFDCEBE0);
    }
    return isNight ? const Color(0xFF4E3B4A) : const Color(0xFFEDE2EE);
  }

  List<QuranResourceInfo> _withFrenchTafsir(List<QuranResourceInfo> remote) {
    final hasFrench = remote.any((e) => _matchesLang(e, 'french'));
    final combined = <QuranResourceInfo>[
      if (!hasFrench) QuranEncTafsirService.frenchMokhtasarResource,
      ...remote,
    ];
    // ترتيب لطيف: العربية ثم الفرنسية ثم الإنجليزية ثم الروسية ثم بقية اللغات
    int rank(QuranResourceInfo r) {
      if (_matchesLang(r, 'arabic')) return 0;
      if (_matchesLang(r, 'french')) return 1;
      if (_matchesLang(r, 'english')) return 2;
      if (_matchesLang(r, 'russian')) return 3;
      return 4;
    }

    combined.sort((a, b) => rank(a).compareTo(rank(b)));
    return combined;
  }

  @override
  Widget build(BuildContext context) {
    final tafsirsAsync = ref.watch(quranTafsirResourcesProvider);
    final selectedId = ref.watch(quranReadingSettingsProvider).selectedTafsirId;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNight = ThemeService().isNightMode;
        final palette = QuranThemePalette(isNight);

        return ScaffoldWithBackground(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: palette.textPrimary),
            title: Text(
              'التفاسير والمكتبة',
              style: AppTypography.thuluth(
                fontSize: 26,
                color: palette.textPrimary,
              ),
            ),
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
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 8),

                    // شريط التفسير المفعّل حالياً (إن وُجد)
                    tafsirsAsync.maybeWhen(
                      data: (remote) {
                        final all = _withFrenchTafsir(remote);
                        QuranResourceInfo? current;
                        for (final item in all) {
                          if (item.resourceId == selectedId) {
                            current = item;
                            break;
                          }
                        }
                        if (current == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: palette.softSurface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: palette.goldBorder,
                                width: 1.0,
                              ),
                            ),
                            child: Directionality(
                              textDirection: TextDirection.rtl,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: palette.deepGold,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'التفسير المفعّل: ${current.name}',
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.uiBody(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _langTint(
                                        current.languageName,
                                        isNight,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      _langLabelAr(current.languageName),
                                      style: AppTypography.uiBody(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      orElse: () => const SizedBox.shrink(),
                    ),

                    // قائمة التفاسير مباشرة بدون شريط فلترة
                    Expanded(
                      child: tafsirsAsync.when(
                        loading: () => _buildList(
                          context,
                          palette: palette,
                          isNight: isNight,
                          selectedId: selectedId,
                          items: const [
                            QuranEncTafsirService.frenchMokhtasarResource,
                          ],
                          showLoadingBanner: true,
                        ),
                        error: (_, _) => _buildList(
                          context,
                          palette: palette,
                          isNight: isNight,
                          selectedId: selectedId,
                          items: const [
                            QuranEncTafsirService.frenchMokhtasarResource,
                          ],
                          showOfflineNote: true,
                        ),
                        data: (remote) => _buildList(
                          context,
                          palette: palette,
                          isNight: isNight,
                          selectedId: selectedId,
                          items: _withFrenchTafsir(remote),
                        ),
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

  Widget _buildList(
    BuildContext context, {
    required QuranThemePalette palette,
    required bool isNight,
    required int? selectedId,
    required List<QuranResourceInfo> items,
    bool showLoadingBanner = false,
    bool showOfflineNote = false,
  }) {
    final filtered = items;

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'لا توجد تفاسير متاحة حالياً لهذه اللغة.',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.uiBody(
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 26),
      itemCount:
          filtered.length + ((showLoadingBanner || showOfflineNote) ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 11),
      itemBuilder: (context, index) {
        if ((showLoadingBanner || showOfflineNote) &&
            index == filtered.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: showLoadingBanner
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: palette.deepGold,
                      ),
                    )
                  : Text(
                      'بقية التفاسير متاحة عند الاتصال بالخادم.',
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
            ),
          );
        }

        final tf = filtered[index];
        final isSelected = tf.resourceId == selectedId;
        final isFrench = tf.resourceId == QuranEncTafsirService.frenchMokhtasarId;
        final langAr = _langLabelAr(tf.languageName);
        final tint = _langTint(tf.languageName, isNight);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () async {
              await ref
                  .read(quranReadingSettingsProvider.notifier)
                  .selectTafsir(tf.resourceId);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                    backgroundColor: isNight
                        ? const Color(0xFF4A332D)
                        : const Color(0xFF6B4C3B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: const Color(0xFFE6C98A).withValues(alpha: 0.45),
                      ),
                    ),
                    content: Text(
                      'تم اختيار التفسير: ${tf.name}',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.uiBody(
                        fontSize: 13,
                        color: const Color(0xFFFFFBF3),
                      ),
                    ),
                  ),
                );
            },
            child: Container(
              decoration: BoxDecoration(
                color: palette.cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? palette.deepGold : palette.cardBorder,
                  width: isSelected ? 1.5 : 1.0,
                ),
                boxShadow: isNight ? null : palette.softShadow,
              ),
              child: Container(
                margin: const EdgeInsets.all(3),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: palette.accentGold.withValues(
                      alpha: isSelected ? 0.45 : 0.16,
                    ),
                    width: 0.7,
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    children: [
                      // أيقونة دائرية بلون هادئ حسب اللغة
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tint,
                          border: Border.all(
                            color: palette.goldBorder.withValues(alpha: 0.55),
                            width: 0.9,
                          ),
                        ),
                        child: Icon(
                          isFrench
                              ? Icons.menu_book_rounded
                              : Icons.library_books_rounded,
                          size: 20,
                          color: isNight
                              ? const Color(0xFFE6C98A)
                              : const Color(0xFF5D4037),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tf.name,
                              style: AppTypography.uiBody(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ).copyWith(height: 1.3),
                            ),
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tint,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    langAr,
                                    style: AppTypography.uiBody(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textPrimary,
                                    ).copyWith(height: 1.2),
                                  ),
                                ),
                                if (tf.authorName != null &&
                                    tf.authorName!.isNotEmpty)
                                  Text(
                                    tf.authorName!,
                                    style: AppTypography.uiBody(
                                      fontSize: 11.5,
                                      color: palette.textSecondary,
                                    ).copyWith(height: 1.2),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 22,
                        color: isSelected
                            ? palette.deepGold
                            : palette.textSecondary.withValues(alpha: 0.45),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
