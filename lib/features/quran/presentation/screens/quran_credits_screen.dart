import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../widgets/quran_theme_palette.dart';

class _CreditSource {
  final String name;
  final String role;
  final String url;
  final IconData icon;

  const _CreditSource({
    required this.name,
    required this.role,
    required this.url,
    this.icon = Icons.menu_book_rounded,
  });
}

/// Écran `المصادر والمراجع` : attribution transparente uniquement des sources
/// réellement utilisées par Adhkar Elmuslima.
class QuranCreditsScreen extends StatelessWidget {
  const QuranCreditsScreen({super.key});

  static const List<_CreditSource> _activeSources = [
    _CreditSource(
      name: 'Quran Foundation (Quran.com API v4)',
      role:
          'المصدر الرسمي للنص العثماني، الترجمات، كلمة بكلمة، التفاسير، التلاوات والمزامنة.',
      url: 'https://quran.com',
      icon: Icons.verified_outlined,
    ),
    _CreditSource(
      name: 'خطوط QCF الرسمية (Quran Foundation)',
      role:
          'خطوط مصحف المدينة صفحة بصفحة (V2 و V4 للتجويد الملوّن) بـ 15 سطراً مطابقة للنسخة المطبوعة.',
      url: 'https://api-docs.quran.foundation',
      icon: Icons.font_download_outlined,
    ),
    _CreditSource(
      name: 'كل آية (EveryAyah)',
      role: 'التلاوات الصوتية الرسمية المقسمة آية بآية لعدد من القراء.',
      url: 'https://everyayah.com/',
      icon: Icons.graphic_eq_rounded,
    ),
    _CreditSource(
      name: 'المكتبة الصوتية للقرآن الكريم (MP3Quran)',
      role:
          'إذاعات القرآن الكريم المباشرة وتلاوة الشيخ محمود خليل الحصري (برواية ورش مع توقيت الآيات).',
      url: 'https://mp3quran.net',
      icon: Icons.radio_rounded,
    ),
    _CreditSource(
      name: 'مصحف ورش عن نافع (open-quran-view / KFGQPC Warsh 3.0)',
      role:
          'بيانات الـ 604 صفحات (6214 آية) وقواعد التجويد الملوّنة برواية ورش من طريق الأزرق (QUD phonemizer).',
      url: 'https://github.com/adelpro/open-quran-view',
      icon: Icons.auto_stories_rounded,
    ),
    _CreditSource(
      name: 'خط Noto Naskh Arabic (Google Fonts / OFL)',
      role: 'الخط العربي المعتمد لعرض صفحات مصحف ورش بوضوح عالٍ.',
      url: 'https://fonts.google.com/noto/specimen/Noto+Naskh+Arabic',
      icon: Icons.text_fields_rounded,
    ),
    _CreditSource(
      name: 'QuranHub API',
      role:
          'تلاوات ورش عن نافع آية بآية المتوافقة مع ترقيم 6214 آية لعدد من القراء (العيون الكوشي، بلعالية، الدغوش، الحصري، عبد الباسط، الجزائري).',
      url: 'https://api.quranhub.com',
      icon: Icons.headphones_rounded,
    ),
    _CreditSource(
      name: 'QuranEnc (المختصر في التفسير — الفرنسية)',
      role:
          'المصدر المفتوح المعتمد لعرض تفسير «المختصر في التفسير» باللغة الفرنسية.',
      url: 'https://quranenc.com',
      icon: Icons.translate_rounded,
    ),
    _CreditSource(
      name: 'Al Quran Cloud',
      role: 'مصدر الترجمة الروسية للآيات الكريمة (ترجمة إلمير كولييف).',
      url: 'https://alquran.cloud',
      icon: Icons.language_rounded,
    ),
    _CreditSource(
      name: 'AlAdhan API',
      role:
          'واجهة مواقيت الصلاة الأساسية (مع احتفاظ التطبيق بحساب محلي احتياطي دون إنترنت).',
      url: 'https://aladhan.com',
      icon: Icons.access_time_rounded,
    ),
  ];

  void _copyUrl(BuildContext context, _CreditSource source, bool isNight) {
    Clipboard.setData(ClipboardData(text: source.url));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          backgroundColor:
              isNight ? const Color(0xFF4A332D) : const Color(0xFF6B4C3B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color(0xFFE6C98A).withValues(alpha: 0.45),
            ),
          ),
          content: Text(
            'تَمَّ نَسْخُ الرَّابِطِ: ${source.name}',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.uiBody(
              fontSize: 13,
              color: const Color(0xFFFFFBF3),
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
        final isNight = ThemeService().isNightMode;
        final palette = QuranThemePalette(isNight);

        return ScaffoldWithBackground(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: palette.textPrimary),
            title: Text(
              'المصادر والمراجع',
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
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/divider.png',
                        width: 210,
                        height: 24,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.goldBorder),
                      ),
                      child: Text(
                        'شكراً لكل مشروع ومؤسسة علمية ساهمت في إتاحة كتاب الله وموارده بدقة وموثوقية.',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.uiBody(
                          fontSize: 14,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    _SectionHeader(
                      title: 'المصادر المعتمدة في التطبيق',
                      icon: Icons.verified_rounded,
                      palette: palette,
                    ),
                    const SizedBox(height: 10),
                    ..._activeSources.map(
                      (s) => _SourceCard(
                        source: s,
                        palette: palette,
                        highlighted: true,
                        onCopy: () => _copyUrl(context, s, isNight),
                      ),
                    ),
                    const SizedBox(height: 18),

                    Text(
                      '«اقْرَؤُوا القُرْآنَ؛ فَإِنَّهُ يَأْتِي يَوْمَ القِيَامَةِ شَفِيعًا لِأَصْحَابِهِ»',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.arabic(
                        fontSize: 16,
                        color: palette.deepGold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'رواه مسلم',
                      textAlign: TextAlign.center,
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        color: palette.textSecondary,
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
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final QuranThemePalette palette;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        children: [
          Icon(icon, size: 17, color: palette.deepGold),
          const SizedBox(width: 8),
          Text(
            title,
            style: AppTypography.header(
              fontSize: 17,
              color: palette.textPrimary,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  final _CreditSource source;
  final QuranThemePalette palette;
  final bool highlighted;
  final VoidCallback onCopy;

  const _SourceCard({
    required this.source,
    required this.palette,
    required this.highlighted,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted ? palette.goldBorder : palette.cardBorder,
          width: highlighted ? 1.1 : 0.9,
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(source.icon, size: 18, color: palette.deepGold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    source.name,
                    style: AppTypography.uiBody(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'نسخ الرابط',
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: palette.deepGold,
                  ),
                  onPressed: onCopy,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              source.role,
              style: AppTypography.uiBody(
                fontSize: 12.5,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                source.url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.phonetic(
                  fontSize: 11,
                  color: palette.deepGold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
