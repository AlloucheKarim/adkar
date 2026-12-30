import 'package:flutter/material.dart';

import '../../../core/theme_service.dart';

class ContactIconButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  const ContactIconButton({
    super.key,
    required this.icon,
    this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isDark = ThemeService().isNightMode;
        final iconColor = isDark
            ? const Color(0xFFE6C98A)
            : const Color(0xFF8D6E63);
        final borderColor = isDark
            ? const Color(0xFFE6C98A).withValues(alpha: 0.55)
            : const Color(0xFFE6C98A);
        final fillColor = isDark
            ? const Color(0xFF3E262A).withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.55);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: fillColor,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor, width: 1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: 6),
              Text(
                label!,
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 11,
                  color: iconColor.withValues(alpha: isDark ? 0.92 : 0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class LinkRow extends StatelessWidget {
  final String? label;
  final String link;
  final IconData icon;
  final VoidCallback onCopy;
  final VoidCallback? onTap;
  final bool isNightMode;
  final bool isCentered;

  const LinkRow({
    super.key,
    this.label,
    required this.link,
    required this.icon,
    required this.onCopy,
    this.onTap,
    required this.isNightMode,
    this.isCentered = false,
  });

  @override
  Widget build(BuildContext context) {
    final rowContent = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isNightMode
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE6C98A).withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisAlignment: isCentered
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFC09D63), size: 22),
          const SizedBox(width: 10),
          if (isCentered)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  link,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isNightMode ? Colors.white : Colors.grey[850],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label != null)
                    Text(
                      label!,
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 12,
                        color: Color(0xFFC09D63),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  Text(
                    link,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: isNightMode ? Colors.white70 : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(
              Icons.copy_rounded,
              size: 19,
              color: Color(0xFFC09D63),
            ),
            onPressed: onCopy,
            tooltip: 'نسخ',
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );

    if (onTap == null) return rowContent;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: rowContent,
      ),
    );
  }
}
