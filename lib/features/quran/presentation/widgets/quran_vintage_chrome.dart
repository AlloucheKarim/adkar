import 'package:flutter/material.dart';

import '../../../../core/design_system.dart';
import 'quran_theme_palette.dart';

/// En-tête vintage signature pour les écrans secondaires du Coran :
/// bouton retour circulaire doré (`→` en LTR), titre en `Thuluth`, et `divider.png`.
class QuranVintageHeader extends StatelessWidget {
  final QuranThemePalette palette;
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final double fontSize;
  final double dividerBottomPadding;

  const QuranVintageHeader({
    super.key,
    required this.palette,
    required this.title,
    this.trailing,
    this.onBack,
    this.fontSize = 26,
    this.dividerBottomPadding = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              QuranCircleIconButton(
                palette: palette,
                icon: Icons.arrow_forward_rounded,
                forceLtrIcon: true,
                tooltip: 'رجوع',
                onTap: onBack ?? () => Navigator.maybePop(context),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: AppTypography.thuluth(
                        fontSize: fontSize,
                        color: palette.textPrimary,
                      ).copyWith(height: 1.4),
                    ),
                  ),
                ),
              ),
              trailing ?? const SizedBox(width: 40),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: 2, bottom: dividerBottomPadding),
          child: Opacity(
            opacity: palette.isNightMode ? 0.72 : 0.82,
            child: Image.asset(
              'assets/images/divider.png',
              width: 150,
              height: 16,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }
}

/// Bouton circulaire perle-rosée / or champagne (retour, actualisation, fermeture).
class QuranCircleIconButton extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool forceLtrIcon;
  final Color? iconColor;
  final double size;

  const QuranCircleIconButton({
    super.key,
    required this.palette,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.forceLtrIcon = false,
    this.iconColor,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(
      icon,
      size: 19,
      color: iconColor ?? palette.deepGold,
    );
    final button = Material(
      color: palette.cardBackground.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: palette.goldBorder.withValues(alpha: 0.72),
            ),
            boxShadow: palette.softShadow,
          ),
          child: forceLtrIcon
              ? Directionality(
                  textDirection: TextDirection.ltr,
                  child: iconWidget,
                )
              : iconWidget,
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Carte signature à double cadre doré (perle le jour, velours cacao-rose la nuit).
class QuranDoubleGoldCard extends StatelessWidget {
  final QuranThemePalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool highlighted;
  final double borderRadius;
  final Color? backgroundColor;

  const QuranDoubleGoldCard({
    super.key,
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.onTap,
    this.highlighted = false,
    this.borderRadius = 20,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final innerRadius = (borderRadius - 3).clamp(6.0, 40.0);
    final outerColor = highlighted
        ? palette.deepGold
        : palette.goldBorder.withValues(alpha: palette.isNightMode ? 0.55 : 0.72);
    final innerColor = highlighted
        ? palette.accentGold.withValues(alpha: 0.55)
        : palette.cardBorder.withValues(alpha: 0.65);

    Widget content = Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: backgroundColor ??
            (highlighted
                ? palette.roseWash
                : palette.cardBackground.withValues(alpha: 0.94)),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: outerColor,
          width: highlighted ? 1.4 : 1.0,
        ),
        boxShadow: palette.softShadow,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(innerRadius),
          border: Border.all(color: innerColor, width: 0.75),
        ),
        child: child,
      ),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: content,
        ),
      );
    }

    if (margin != null) {
      return Padding(padding: margin!, child: content);
    }
    return content;
  }
}

/// Médaillon rond/arrondi doré pour les icônes de cartes secondaires.
class QuranGoldMedallion extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final double size;
  final double iconSize;
  final Color? color;
  final Color? backgroundColor;

  const QuranGoldMedallion({
    super.key,
    required this.palette,
    required this.icon,
    this.size = 44,
    this.iconSize = 21,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ??
            palette.accentGold.withValues(alpha: palette.isNightMode ? 0.16 : 0.22),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(
          color: palette.goldBorder.withValues(alpha: 0.72),
        ),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: color ?? palette.deepGold,
      ),
    );
  }
}

/// État vide harmonisé dans une carte double cadre doré.
class QuranEmptyStateCard extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  const QuranEmptyStateCard({
    super.key,
    required this.palette,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: QuranDoubleGoldCard(
          palette: palette,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              QuranGoldMedallion(
                palette: palette,
                icon: icon,
                size: 56,
                iconSize: 26,
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.uiBody(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: AppTypography.uiBody(
                    fontSize: 13,
                    color: palette.textSecondary,
                  ).copyWith(height: 1.5),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: 16),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
