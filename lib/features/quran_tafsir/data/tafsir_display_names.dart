import '../../quran/domain/entities/quran_entities.dart';
import 'quranenc_tafsir_service.dart';

/// ترجمة أسماء كتب التفسير والمؤلفين واللغات إلى العربية لعرض نظيف ومتناسق
/// بدلاً من الأسماء الإنجليزية الخام القادمة من واجهة Quran Foundation.
abstract final class TafsirDisplayNames {
  static String languageAr(String? raw) {
    final l = (raw ?? '').toLowerCase();
    if (l.contains('english') || l == 'en') return 'الإنجليزية';
    if (l.contains('french') || l.contains('français') || l == 'fr') {
      return 'الفرنسية';
    }
    if (l.contains('russian') || l == 'ru') return 'الروسية';
    if (l.contains('arabic') || l == 'ar') return 'العربية';
    if (l.contains('urdu') || l == 'ur') return 'الأردية';
    if (l.contains('kurdish') || l == 'ku') return 'الكردية';
    if (l.contains('bengali') || l == 'bn') return 'البنغالية';
    if (l.contains('persian') || l.contains('farsi') || l == 'fa') {
      return 'الفارسية';
    }
    if (l.contains('turkish') || l == 'tr') return 'التركية';
    if (l.contains('indonesian') || l == 'id') return 'الإندونيسية';
    if (l.contains('swahili') || l == 'sw') return 'السواحلية';
    if (l.contains('malay') || l == 'ms') return 'الملايوية';
    if (l.contains('uzbek') || l == 'uz') return 'الأوزبكية';
    if (l.contains('albanian') || l == 'sq') return 'الألبانية';
    if (l.contains('bosnian') || l == 'bs') return 'البوسنية';
    if (l.contains('german') || l == 'de') return 'الألمانية';
    if (l.contains('spanish') || l == 'es') return 'الإسبانية';
    return (raw ?? '').trim();
  }

  static String bookName(QuranResourceInfo? info, {bool short = false}) {
    if (info == null) return '';
    if (info.resourceId == QuranEncTafsirService.frenchMokhtasarId) {
      return short ? 'المختصر' : 'المختصر في التفسير';
    }
    final n = info.name.toLowerCase();

    if (n.contains('wasit') || n.contains('waseet') || n.contains('tantawi')) {
      return short ? 'الوسيط' : 'التفسير الوسيط';
    }
    if (n.contains('muyassar') || n.contains('muyasar')) {
      return short ? 'الميسر' : 'التفسير الميسر';
    }
    if (n.contains('sa\'di') || n.contains('sadi') || n.contains('saadi') || n.contains('saddi')) {
      return short ? 'السعدي' : 'تفسير السعدي';
    }
    if (n.contains('kathir')) {
      return short ? 'ابن كثير' : 'تفسير ابن كثير';
    }
    if (n.contains('tabari')) {
      return short ? 'الطبري' : 'تفسير الطبري';
    }
    if (n.contains('qurtubi')) {
      return short ? 'القرطبي' : 'تفسير القرطبي';
    }
    if (n.contains('baghawi') || n.contains('baghawy')) {
      return short ? 'البغوي' : 'تفسير البغوي';
    }
    if (n.contains('jalalayn')) {
      return short ? 'الجلالين' : 'تفسير الجلالين';
    }
    if (n.contains('tanweer') || n.contains('tahrir') || n.contains('ashur')) {
      return short ? 'التحرير والتنوير' : 'التحرير والتنوير';
    }
    if (n.contains('mukhtasar') || n.contains('mokhtasar')) {
      return short ? 'المختصر' : 'المختصر في التفسير';
    }
    if (n.contains('maarif') || n.contains('ma\'arif')) {
      return short ? 'معارف القرآن' : 'معارف القرآن';
    }
    if (n.contains('tazkirul')) {
      return short ? 'تذكير القرآن' : 'تذكير القرآن';
    }
    if (n.contains('bayan')) {
      return short ? 'بيان القرآن' : 'بيان القرآن';
    }
    if (n.contains('fathul majid') || n.contains('fath al-majid')) {
      return short ? 'فتح المجيد' : 'فتح المجيد';
    }
    if (n.contains('zilal')) {
      return short ? 'في ظلال القرآن' : 'في ظلال القرآن';
    }
    if (n.contains('rebar')) {
      return short ? 'ريبار' : 'تفسير ريبار';
    }
    if (n.contains('abu bakr') || n.contains('zakaria')) {
      return short ? 'أبو بكر زكريا' : 'تفسير أبي بكر زكريا';
    }
    if (n.contains('ahsanul') || n.contains('ahsan al')) {
      return short ? 'أحسن البيان' : 'أحسن البيان';
    }
    if (n.contains('sadiq')) {
      return short ? 'صديق' : 'تفسير صديق';
    }
    if (n.contains('fathul') || n.contains('fath al')) {
      return short ? 'فتح القرآن' : 'تفسير فتح القرآن';
    }
    if (n.contains('tafheem') || n.contains('tafhim')) {
      return short ? 'تفهيم القرآن' : 'تفهيم القرآن';
    }
    if (n.contains('kashf')) {
      return short ? 'كشف الأسرار' : 'كشف الأسرار';
    }
    if (n.contains('al-barqi') || n.contains('barqi')) {
      return short ? 'البرقي' : 'تفسير البرقي';
    }
    if (n.contains('kuliev')) {
      return short ? 'كولييف' : 'تفسير إلمير كولييف';
    }
    if (n.contains('barwani') || n.contains('muhsin')) {
      return short ? 'البرواني' : 'تفسير البرواني';
    }
    return info.name;
  }

  static String? authorName(QuranResourceInfo info) {
    if (info.resourceId == QuranEncTafsirService.frenchMokhtasarId) {
      return 'مركز تفسير للدراسات القرآنية';
    }
    final raw = (info.authorName ?? '').trim();
    if (raw.isEmpty) return null;
    final a = raw.toLowerCase();

    if (a.contains('qurtubi')) return 'الإمام القرطبي';
    if (a.contains('saddi') || a.contains('sa\'di') || a.contains('saadi')) {
      return 'الشيخ عبد الرحمن السعدي';
    }
    if (a.contains('waseet') || a.contains('wasit') || a.contains('tantawi')) {
      return 'محمد سيد طنطاوي';
    }
    if (a.contains('ashur')) return 'محمد الطاهر بن عاشور';
    if (a.contains('baghawy') || a.contains('baghawi')) return 'الإمام البغوي';
    if (a.contains('kathir')) return 'الحافظ ابن كثير';
    if (a.contains('tabari')) return 'الإمام الطبري';
    if (a.contains('jalalayn')) return 'المحلي والسيوطي';
    if (a.contains('shafi')) return 'المفتي محمد شفيع';
    if (a.contains('vahiduddin') || a.contains('wahiduddin')) {
      return 'وحيد الدين خان';
    }
    if (a.contains('zakaria')) return 'د. أبو بكر محمد زكريا';
    if (a.contains('usmani')) return 'محمد تقي عثماني';
    if (a.contains('israr')) return 'د. إسرار أحمد';
    if (a.contains('muyassar') || raw == 'الميسر') {
      return 'مجمع الملك فهد';
    }
    if (a.contains('fahd') || a.contains('complex')) return 'مجمع الملك فهد';
    if (a.contains('mawdu') || a.contains('mawdudi')) {
      return 'أبو الأعلى المودودي';
    }
    // إذا كان الاسم بالعربية أصلاً نبقيه كما هو
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(raw)) return raw;
    return raw;
  }
}
