import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Cadre vintage fleuri **sans aucune déformation** (zéro `BoxFit.fill`).
///
/// - En **mode jour** : utilise les roses pastel d'origine de
///   `assets/images/header_frame_a.png` (boutons rose poudré & feuillage sauge).
/// - En **mode nuit** : utilise les roses cuivrées d'origine de
///   `assets/images/doua_frame-night.png`.
/// - La bordure dorée double et le fond velours translucide sont dessinés en vectoriel
///   (nets sur mobile, tablette et Chrome), et `mirrorHorizontal` alterne les coins fleuris
///   sur les cartes voisines de la grille.
class VintageFloralCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool isNightMode;
  final double height;
  final bool mirrorHorizontal;
  final bool showTopCorner;
  final bool showBottomCorner;
  final bool featured;
  final double roseScale;
  final EdgeInsetsGeometry? contentPadding;

  const VintageFloralCard({
    super.key,
    required this.child,
    this.onTap,
    required this.isNightMode,
    this.height = 104,
    this.mirrorHorizontal = false,
    this.showTopCorner = true,
    this.showBottomCorner = true,
    this.featured = false,
    this.roseScale = 0.19,
    this.contentPadding,
  });

  // Métadonnées exactes des 2 images sources
  static const double _nightW = 1406.0;
  static const double _nightH = 922.0;
  static const double _nightInsetX = 45.0;
  static const double _nightInsetY = 64.0;
  static const double _nightCropW = 370.0;
  static const double _nightCropH = 260.0;

  // Sprite détouré transparent des roses pastel jour (`310 × 250`)
  static const double _dayInsetX = 30.0;
  static const double _dayInsetY = 53.0;
  static const double _dayCropW = 310.0;
  static const double _dayCropH = 250.0;

  @override
  Widget build(BuildContext context) {
    final effectiveScale = isNightMode ? roseScale : roseScale * 1.12;
    final insetX = (isNightMode ? _nightInsetX : _dayInsetX) * effectiveScale;
    final insetY = (isNightMode ? _nightInsetY : _dayInsetY) * effectiveScale;
    final cornerW = (isNightMode ? _nightCropW : _dayCropW) * effectiveScale;
    final cornerH = (isNightMode ? _nightCropH : _dayCropH) * effectiveScale;

    final velvetFill = isNightMode
        ? const Color(0xFF2B1A19).withValues(alpha: featured ? 0.56 : 0.46)
        : const Color(0xFFFCF7F4).withValues(alpha: featured ? 0.78 : 0.70);

    final outerBorder = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: featured ? 0.78 : 0.62)
        : const Color(0xFFC9A66B).withValues(alpha: featured ? 0.85 : 0.72);

    final innerBorder = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.24)
        : const Color(0xFFE6C98A).withValues(alpha: 0.42);

    final glowColor = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: featured ? 0.10 : 0.05)
        : const Color(0xFFC09D63).withValues(alpha: featured ? 0.14 : 0.08);

    Widget cornerSprite() {
      if (!isNightMode) {
        return Image.asset(
          'assets/images/day_rose_corner.png',
          width: cornerW,
          height: cornerH,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        );
      }
      return SizedBox(
        width: cornerW,
        height: cornerH,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: _nightW * effectiveScale,
            maxWidth: _nightW * effectiveScale,
            minHeight: _nightH * effectiveScale,
            maxHeight: _nightH * effectiveScale,
            child: Image.asset(
              'assets/images/doua_frame-night.png',
              width: _nightW * effectiveScale,
              height: _nightH * effectiveScale,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Fond velours + double bordure vectorielle nette
          Positioned.fill(
            left: insetX,
            right: insetX,
            top: insetY,
            bottom: insetY,
            child: Container(
              decoration: BoxDecoration(
                color: velvetFill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: outerBorder,
                  width: featured ? 1.4 : 1.15,
                ),
                boxShadow: [
                  BoxShadow(
                    color: glowColor,
                    blurRadius: featured ? 18 : 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: innerBorder, width: 0.7),
                ),
              ),
            ),
          ),
          // Bouquet haut (gauche par défaut, droit si mirrorHorizontal)
          if (showTopCorner)
            if (!mirrorHorizontal)
              Positioned(
                left: 0,
                top: 0,
                child: IgnorePointer(child: cornerSprite()),
              )
            else
              Positioned(
                right: 0,
                top: 0,
                child: IgnorePointer(
                  child: Transform.flip(flipX: true, child: cornerSprite()),
                ),
              ),
          // Bouquet bas opposé (ratio 1:1 préservé)
          if (showBottomCorner)
            if (!mirrorHorizontal)
              Positioned(
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: Transform.rotate(angle: math.pi, child: cornerSprite()),
                ),
              )
            else
              Positioned(
                left: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: Transform.flip(flipY: true, child: cornerSprite()),
                ),
              ),
          // Contenu cliquable droit (jamais inversé)
          Positioned.fill(
            left: insetX,
            right: insetX,
            top: insetY,
            bottom: insetY,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(18),
                splashColor: const Color(0xFFE6C98A).withValues(alpha: 0.18),
                highlightColor: const Color(0xFFE6C98A).withValues(alpha: 0.10),
                child: Padding(
                  padding: contentPadding ??
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
