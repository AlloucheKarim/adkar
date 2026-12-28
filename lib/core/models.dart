enum DhikrCategory {
  morning,
  evening,
  sleep,
  afterPrayer,
  feelings,
  wakingUp,
  leavingHome,
  enteringHome,
  morningShort,
  eveningShort,
}

class Dhikr {
  final String id;
  final DhikrCategory category;
  final String? emotionTag; // New field for emotional support
  final String arabicText;
  final String englishText; // Added translation
  final String frenchText;  // Added translation
  final String phoneticText; // Added academic transliteration
  final String virtue; // Replaces whyToRecite and benefit
  final String sourceText;
  final String sourceRef;
  final String? practiceTip; // «كَيْفَ تَعِيشِينَهُ؟» (جملة عملية مختصرة)
  final bool practiceIsSunnah; // true = «مِنَ السُّنَّةِ», false = «تَوْجِيهٌ لِقَلْبِكِ»
  final int repetitions; // عدد مرات التكرار
  final bool isEssential; // For "Mokhtassara" mode

  const Dhikr({
    required this.id,
    required this.category,
    this.emotionTag,
    required this.arabicText,
    required this.englishText,
    required this.frenchText,
    required this.phoneticText,
    required this.virtue,
    required this.sourceText,
    required this.sourceRef,
    this.practiceTip,
    this.practiceIsSunnah = false,
    this.repetitions = 1,
    this.isEssential = false,
  });
}

