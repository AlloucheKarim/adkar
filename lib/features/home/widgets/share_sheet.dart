import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/design_system.dart';
import '../../../core/platform_utils.dart';
import '../../../core/theme_service.dart';
import '../../../core/utils.dart';
import 'home_widgets_utils.dart';

class ShareSheet extends StatelessWidget {
  const ShareSheet({super.key});

  static const String shareText =
      'وجدت تطبيقا للذكر والقرآن بروح أنثوية هادئة… فأحببت أن أشاركه معك';

  String get _fullShareMessage =>
      '$shareText\n\n'
      'Android:\n${PlatformUtils.androidStoreUrl}\n\n'
      'iPhone:\n${PlatformUtils.iosStoreUrl}';

  void _showFeedback(
    ScaffoldMessengerState messenger,
    String message,
    bool isNightMode,
  ) {
    final bgColor =
        isNightMode ? const Color(0xFF4E342E) : const Color(0xFFFAE8EE);
    final textColor =
        isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF6D4C41);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontFamily: 'NotoNaskhArabic',
            ),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: bgColor,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _copyToClipboard(
    BuildContext context,
    String text,
    String message,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final isNightMode = ThemeService().isNightMode;
    await Clipboard.setData(ClipboardData(text: text));
    _showFeedback(messenger, message, isNightMode);
  }

  Future<void> _handleShare(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final isNightMode = ThemeService().isNightMode;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? (box.localToGlobal(Offset.zero) & box.size)
        : null;
    final text = _fullShareMessage;

    Navigator.pop(context);

    try {
      final result = await Share.share(
        text,
        subject: 'تطبيق أذكار المسلمة',
        sharePositionOrigin: origin,
      );
      if (result.status == ShareResultStatus.unavailable) {
        await Clipboard.setData(ClipboardData(text: text));
        _showFeedback(
          messenger,
          'تم نسخ رسالة المشاركة وروابط التطبيق',
          isNightMode,
        );
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      _showFeedback(
        messenger,
        'تم نسخ رسالة المشاركة وروابط التطبيق',
        isNightMode,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNightMode = ThemeService().isNightMode;
    final bgColor =
        isNightMode ? const Color(0xFF4E342E) : const Color(0xFFFFF8E1);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(color: const Color(0xFFE6C98A), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFE6C98A).withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            'شاركي الخير ليعم الأجر'.preventOrphan(),
            textAlign: TextAlign.center,
            style: AppTypography.arabic(fontSize: 19).copyWith(
              color: const Color(0xFFC09D63),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'الدال على الخير كفاعله',
            textAlign: TextAlign.center,
            style: AppTypography.uiBody(
              fontSize: 12.5,
              color: isNightMode ? Colors.white70 : const Color(0xFF8D6E63),
            ),
          ),
          const SizedBox(height: 20),
          LinkRow(
            label: 'رابط التطبيق',
            link: PlatformUtils.currentStoreUrl,
            icon: Icons.link_rounded,
            onTap: () => _copyToClipboard(
              context,
              _fullShareMessage,
              'تم نسخ رسالة المشاركة وروابط التطبيق',
            ),
            onCopy: () => _copyToClipboard(
              context,
              PlatformUtils.currentStoreUrl,
              'تم نسخ رابط التطبيق بنجاح',
            ),
            isNightMode: isNightMode,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _handleShare(context),
              icon: const Icon(
                Icons.share_rounded,
                size: 19,
                color: Colors.white,
              ),
              label: Text(
                'مشاركة الآن',
                style: AppTypography.arabic(
                  fontSize: 16,
                  color: Colors.white,
                ).copyWith(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC09D63),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
