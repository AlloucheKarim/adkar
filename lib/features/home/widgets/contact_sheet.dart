import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../../core/utils.dart';
import 'home_widgets_utils.dart';

class ContactSheet extends StatelessWidget {
  const ContactSheet({super.key});

  static const String _contactEmail = 'contact.adhkarelmuslima@gmail.com';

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

  Future<void> _copyEmail(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final isNightMode = ThemeService().isNightMode;
    await Clipboard.setData(const ClipboardData(text: _contactEmail));
    _showFeedback(messenger, 'تم نسخ البريد الإلكتروني بنجاح', isNightMode);
  }

  Future<void> _openEmailApp(
    BuildContext context, {
    required String subject,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final isNightMode = ThemeService().isNightMode;
    final uri = Uri(
      scheme: 'mailto',
      path: _contactEmail,
      query: 'subject=${Uri.encodeComponent(subject)}',
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await Clipboard.setData(const ClipboardData(text: _contactEmail));
        _showFeedback(
          messenger,
          'تعذر فتح تطبيق البريد — تم نسخ العنوان',
          isNightMode,
        );
      }
    } catch (_) {
      await Clipboard.setData(const ClipboardData(text: _contactEmail));
      _showFeedback(
        messenger,
        'تعذر فتح تطبيق البريد — تم نسخ العنوان',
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
            'يسعدنا تواصلك معنا'.preventOrphan(),
            textAlign: TextAlign.center,
            style: AppTypography.arabic(fontSize: 19).copyWith(
              color: const Color(0xFFC09D63),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'اضغطي على البريد لفتحه مباشرة أو لنسخه',
            textAlign: TextAlign.center,
            style: AppTypography.uiBody(
              fontSize: 12.5,
              color: isNightMode ? Colors.white70 : const Color(0xFF8D6E63),
            ),
          ),
          const SizedBox(height: 20),
          LinkRow(
            link: _contactEmail,
            icon: Icons.email_outlined,
            isCentered: true,
            onTap: () => _openEmailApp(
              context,
              subject: 'تطبيق أذكار المسلمة - تواصل',
            ),
            onCopy: () => _copyEmail(context),
            isNightMode: isNightMode,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _QuickTopicChip(
                label: 'اقتراح فكرة',
                icon: Icons.lightbulb_outline_rounded,
                isNightMode: isNightMode,
                onTap: () => _openEmailApp(
                  context,
                  subject: 'تطبيق أذكار المسلمة - اقتراح فكرة',
                ),
              ),
              _QuickTopicChip(
                label: 'الإبلاغ عن مشكلة',
                icon: Icons.report_gmailerrorred_rounded,
                isNightMode: isNightMode,
                onTap: () => _openEmailApp(
                  context,
                  subject: 'تطبيق أذكار المسلمة - الإبلاغ عن مشكلة',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openEmailApp(
                context,
                subject: 'تطبيق أذكار المسلمة - رسالة',
              ),
              icon: const Icon(
                Icons.send_rounded,
                size: 18,
                color: Colors.white,
              ),
              label: Text(
                'إرسال رسالة الآن',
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

class _QuickTopicChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isNightMode;
  final VoidCallback onTap;

  const _QuickTopicChip({
    required this.label,
    required this.icon,
    required this.isNightMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isNightMode
        ? const Color(0xFFE6C98A)
        : const Color(0xFF8D6E63);
    return Material(
      color: isNightMode
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.white.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFE6C98A).withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: const Color(0xFFC09D63)),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppTypography.uiBody(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
