import 'package:flutter/material.dart';

import '../../../../core/storage/quran_preferences_store.dart';

/// Palette signature **Adhkar Elmuslima ✨** (féminine, douce, rose poudré / perle / or champagne).
/// S'adapte harmonieusement au mode jour et au mode nuit de l'application.
class QuranThemePalette {
  final bool isNightMode;

  const QuranThemePalette(this.isNightMode);

  Color get textPrimary =>
      isNightMode ? const Color(0xFFF9F1E7) : const Color(0xFF5A3B3D);

  Color get textSecondary => isNightMode
      ? const Color(0xFFE9C9B8).withValues(alpha: 0.85)
      : const Color(0xFF916E71);

  /// Or champagne doux
  Color get accentGold => const Color(0xFFE8CA92);

  /// Or rosé profond
  Color get deepGold =>
      isNightMode ? const Color(0xFFDAB47B) : const Color(0xFFB88C57);

  /// Rose poudré signature
  Color get blushRose =>
      isNightMode ? const Color(0xFFC4869A) : const Color(0xFFF1C6D6);

  /// Rose tendre très léger (fond de pastilles et bandeaux)
  Color get roseWash => isNightMode
      ? const Color(0xFF57353A).withValues(alpha: 0.62)
      : const Color(0xFFFCEEF3);

  /// Vert sauge pastel (badge مدنية discret)
  Color get sagePastel =>
      isNightMode ? const Color(0xFF47574B) : const Color(0xFFE7F0E9);

  Color get sageText =>
      isNightMode ? const Color(0xFFC8E0CE) : const Color(0xFF4D6E55);

  Color get cardBackground => isNightMode
      ? const Color(0xFF442A2D).withValues(alpha: 0.72)
      : Colors.white.withValues(alpha: 0.84);

  Color get softSurface => isNightMode
      ? const Color(0xFF392326).withValues(alpha: 0.86)
      : const Color(0xFFFDF0F4).withValues(alpha: 0.92);

  Color get cardBorder => isNightMode
      ? const Color(0xFFE8CA92).withValues(alpha: 0.28)
      : const Color(0xFFEFC6D5).withValues(alpha: 0.75);

  Color get goldBorder => isNightMode
      ? const Color(0xFFE8CA92).withValues(alpha: 0.35)
      : const Color(0xFFE6C98A).withValues(alpha: 0.65);

  Color get sheetBackground =>
      isNightMode ? const Color(0xFF331F22) : const Color(0xFFFFF8F5);

  /// Dock flottant doux (perle rosée le jour, velours cacao-rose la nuit).
  Color get barBackground => isNightMode
      ? const Color(0xFF2D1B1E).withValues(alpha: 0.94)
      : const Color(0xFFFFF9F6).withValues(alpha: 0.95);

  Color get barForeground =>
      isNightMode ? const Color(0xFFF9F1E7) : const Color(0xFF5A3B3D);

  Color get barActivePill =>
      isNightMode ? const Color(0xFF5E3940) : const Color(0xFFF6D9E4);

  /// Dégradé doux signature (cartes héro & en-tête du menu).
  LinearGradient get heroGradient => isNightMode
      ? const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF4E2F34),
            Color(0xFF3B2427),
            Color(0xFF2E1B1E),
          ],
        )
      : const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFFBE6EE),
            Color(0xFFFFF6EE),
            Color(0xFFFAF0E1),
          ],
        );

  /// Ombre douce féminine.
  List<BoxShadow> get softShadow => isNightMode
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0xFFC98FA2).withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.85),
            blurRadius: 8,
            offset: const Offset(-2, -2),
          ),
        ];

  /// Thème effectif de la page Mushaf :
  /// - Si l'utilisatrice a choisi une couleur explicitement dans `العرض`, on la respecte
  ///   **même en mode sombre** (ex. page crème/sépia/blanche ou fond fleuri).
  /// - Sinon, suit automatiquement le mode jour/nuit de l'application.
  MushafPageTheme effectivePageTheme(QuranReadingSettings settings) {
    if (settings.pageThemeIsExplicit) {
      return settings.pageTheme;
    }
    return isNightMode ? MushafPageTheme.night : settings.pageTheme;
  }

  /// Indique si le rendu du texte / tajwid de la page doit utiliser des couleurs claires.
  bool isDarkMushafPage(MushafPageTheme theme) {
    if (theme == MushafPageTheme.floral) return isNightMode;
    return theme == MushafPageTheme.night;
  }

  /// Couleur de fond d'une page Mushaf selon le thème effectif sélectionné.
  Color mushafPageBackground(MushafPageTheme theme) {
    return switch (theme) {
      // كريمي دافئ (ورق مصحف المدينة) مميّز بوضوح عن «أبيض هادئ»
      MushafPageTheme.cream => const Color(0xFFFBF3E4),
      MushafPageTheme.sepia => const Color(0xFFF2E2CA),
      MushafPageTheme.softWhite => const Color(0xFFFDFAFA),
      // عنّابي-إسبريسو دافئ متناسق مع لوحة الإعدادات بدل الأسود القاسي
      MushafPageTheme.night => const Color(0xFF312023),
      // شفافية أخف لتظهر الزهور الرقيقة وتميّز هذا الثيم عن «ليلي»
      MushafPageTheme.floral => isNightMode
          ? const Color(0xFF342125).withValues(alpha: 0.30)
          : const Color(0xFFFDF8F1).withValues(alpha: 0.42),
    };
  }

  /// Couleur du texte arabe sur la page Mushaf (toujours lisible selon la couleur de page).
  Color mushafTextColor(MushafPageTheme theme) {
    if (isDarkMushafPage(theme)) {
      return const Color(0xFFFAF3E6);
    }
    return const Color(0xFF120E0C);
  }
}
