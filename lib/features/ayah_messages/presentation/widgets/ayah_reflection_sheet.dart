import 'package:flutter/material.dart';

import '../../../../core/design_system.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../domain/models/ayah_message.dart';

/// نافذة إضافة أو تعديل تدبّر شخصي خاص ومحلي على جهاز المستخدمة فقط.
class AyahReflectionSheet extends StatefulWidget {
  final AyahMessage message;
  final String? chapterNameArabic;
  final PersonalReflection? existing;
  final QuranThemePalette palette;
  final Future<void> Function(String content) onSave;

  const AyahReflectionSheet({
    super.key,
    required this.message,
    this.chapterNameArabic,
    this.existing,
    required this.palette,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required AyahMessage message,
    String? chapterNameArabic,
    PersonalReflection? existing,
    required QuranThemePalette palette,
    required Future<void> Function(String content) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AyahReflectionSheet(
        message: message,
        chapterNameArabic: chapterNameArabic,
        existing: existing,
        palette: palette,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AyahReflectionSheet> createState() => _AyahReflectionSheetState();
}

class _AyahReflectionSheetState extends State<AyahReflectionSheet> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existing?.content ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'اكتبي خاطرة أو تدبّرًا قبل الحفظ.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(text);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'تعذّر الحفظ الآن، حاولي مرة أخرى.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEdit = widget.existing != null;
    final refLabel = widget.chapterNameArabic != null &&
            widget.chapterNameArabic!.isNotEmpty
        ? 'سورة ${widget.chapterNameArabic} • آية ${widget.message.ayahNumber}'
        : 'آية ${widget.message.verseKey}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          decoration: BoxDecoration(
            color: palette.isNightMode
                ? const Color(0xFF2B1A19)
                : const Color(0xFFFFFCF8),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: palette.goldBorder.withValues(alpha: 0.65),
              width: 1.0,
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: palette.goldBorder.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    isEdit ? 'تعديل تدبّري' : 'تدبّر جديد',
                    textAlign: TextAlign.center,
                    style: AppTypography.thuluth(
                      fontSize: 25,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    refLabel,
                    textAlign: TextAlign.center,
                    style: AppTypography.uiBody(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: palette.deepGold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: palette.isNightMode
                          ? const Color(0xFF3A2424).withValues(alpha: 0.62)
                          : const Color(0xFFFDF2F4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: palette.goldBorder.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 16,
                          color: palette.deepGold,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'ملاحظاتكِ خاصة ومحفوظة محليًا على جهازكِ فقط، ولا تُشارك تلقائيًا.',
                            style: AppTypography.uiBody(
                              fontSize: 11.5,
                              color: palette.textSecondary,
                            ).copyWith(height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _controller,
                    minLines: 4,
                    maxLines: 8,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.arabic(fontSize: 17).copyWith(
                      color: palette.textPrimary,
                      height: 1.75,
                    ),
                    decoration: InputDecoration(
                      hintText: 'اكتبي ما لامس قلبكِ من هذه الآية…',
                      hintStyle: AppTypography.arabic(fontSize: 15.5).copyWith(
                        color: palette.textSecondary.withValues(alpha: 0.7),
                      ),
                      filled: true,
                      fillColor: palette.cardBackground,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: palette.goldBorder.withValues(alpha: 0.55),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: palette.goldBorder.withValues(alpha: 0.45),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: palette.deepGold,
                          width: 1.3,
                        ),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        color: const Color(0xFFC25E6D),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                              _saving ? null : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(
                              color: palette.goldBorder.withValues(alpha: 0.6),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            'إلغاء',
                            style: AppTypography.uiBody(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _saving ? null : _submit,
                          icon: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFFFFCF5),
                                  ),
                                )
                              : const Icon(Icons.check_rounded, size: 18),
                          label: Text(
                            isEdit ? 'حفظ التعديل' : 'حفظ في تدبّراتي',
                            style: AppTypography.uiBody(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFFFFCF5),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: palette.isNightMode
                                ? const Color(0xFFC8A05E)
                                : const Color(0xFFB58A48),
                            foregroundColor: const Color(0xFFFFFCF5),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
