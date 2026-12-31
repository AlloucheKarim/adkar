import 'models.dart';

class DhikrRepository {
  static const List<Dhikr> adhkars = [
    // --- أذكار الصباح ---
    Dhikr(
      id: 'morning_kursi',
      category: DhikrCategory.morning,
      arabicText:
          'أَعُوذُ بِاللَّهِ مِنَ الشَّيطَانِ الرَّجِيمِ\nاللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ وَلَا يَئُودُهُ حِفْظُهُمَا وَهو الْعَلِيُّ الْعَظِيمُ',
      englishText:
          'Allah! There is no god but He, the Living, the Self-subsisting, Eternal. No slumber can seize Him nor sleep. His are all things in the heavens and on earth. Who is there can intercede in His presence except as He permitteth? He knoweth what (appeareth to His creatures as) before or after or behind them, nor shall they compass aught of His knowledge except as He willeth. His Throne doth extend over the heavens and the earth, and He feeleth no fatigue in guarding and preserving them for He is the Most High, the Supreme (in glory)',
      frenchText:
          'Allah ! Point de divinité à part Lui, le Vivant, Celui qui subsiste par Lui-même "Al-Qayyûm". Ni somnolence ni sommeil ne Le saisissent. À Lui appartient tout ce qui est dans les cieux et sur la terre. Qui peut intercéder auprès de Lui sans Sa permission ? Il connaît leur passé et leur futur. Et, de Sa science, ils n’embrassent que ce qu’Il veut. Son Trône "Kursî" déborde les cieux et la terre, dont la garde ne Lui coûte aucune peine. Et Il est le Très Haut, l’Immense',
      phoneticText: 'Allāhu lā ilāha illā huwa al-ḥayyu al-qayyūm, lā ta’khudhuhu sinatun wa-lā nawm, lahu mā fī as-samāwāti wa-mā fī al-arḍ, man dhā alladhī yashfa‘u ‘indahu illā bi-idhnih, ya‘lamu mā bayna aydīhim wa-mā khalfahum, wa-lā yuḥīṭūna bi-shay’in min ‘ilmihi illā bi-mā shā’, wasi‘a kursiyyuhu as-samāwāti wa-l-arḍ, wa-lā ya’ūduhu ḥifẓuhumā wa-huwa al-‘aliyyu al-‘aẓīm',
      virtue:
          'تَفْتَحِينَ بِهَا يَوْمَكِ عَلَى اسْتِحْضَارِ أَنَّ اللَّهَ الْحَيَّ الْقَيُّومَ هُوَ الْحَافِظُ الَّذِي لَا يَغْفُلُ، فَيَهْدَأُ قَلْبُكِ وَتَمْضِينَ بِطُمَأْنِينَةٍ وَثِقَةٍ تَحْتَ رِعَايَتِهِ.',
      sourceText:
          'عَنْ أُبَيِّ بْنِ كَعْبٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ قَالَ فِي آيَةِ الْكُرْسِيِّ: «مَنْ قَالَهَا حِينَ يُصْبِحُ أُجِيرَ مِنَ الْجِنِّ حَتَّى يُمْسِيَ، وَمَنْ قَالَهَا حِينَ يُمْسِي أُجِيرَ مِنَ الْجِنِّ حَتَّى يُصْبِحَ».',
      sourceRef: 'رَوَاهُ النَّسَائِيُّ وَالْحَاكِمُ',
      practiceTip:
          'اقْرَئِيهَا مَرَّةً فِي أَوَّلِ الصَّبَاحِ بَعْدَ الْفَجْرِ بِتَمَهُّلٍ وَيَقِينٍ فِي حِفْظِ اللَّهِ لَكِ حَتَّى الْمَسَاءِ.',
      practiceIsSunnah: true,
      repetitions: 1,
      isEssential: true,
    ),
    Dhikr(
      id: 'morning_ikhlas',
      category: DhikrCategory.morning,
      arabicText:
          'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ\nقُلْ هُوَ اللَّهُ أَحَدٌ، اللَّهُ الصَّمَدُ، لَمْ يَلِدْ وَلَمْ يُولَدْ، وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      englishText:
          'Say: He is Allah, the One and Only. Allah, the Eternal, Absolute; He begetteth not, nor is He begotten; And there is none like unto Him',
      frenchText:
          'Dis : "Il est Allah, Unique. Allah, Le Seul à être imploré pour ce que nous désirons. Il n’a jamais engendré, n’a pas été engendré non plus. Et nul n’est égal à Lui"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul huwa Allāhu aḥad, Allāhu aṣ-ṣamad, lam yalid wa-lam yūlad, wa-lam yakun lahu kufuwan aḥad',
      virtue:
          'تُجَدِّدُ فِي قَلْبِكِ التَّوْحِيدَ الْخَالِصَ كُلَّ صَبَاحٍ، فَلَا يَتَعَلَّقُ قَلْبُكِ بِأَحَدٍ سِوَى اللَّهِ، وَتَكْفِيكِ بِرَحْمَتِهِ مَا تَخَافِينَ مِنَ الدُّنْيَا.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ خُبَيْبٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ لِي رَسُولُ اللَّهِ ﷺ: «قُلْ: {قُلْ هُوَ اللَّهُ أَحَدٌ} وَالْمُعَوِّذَتَيْنِ حِينَ تُمْسِي وَحِينَ تُصْبِحُ ثَلَاثَ مَرَّاتٍ تَكْفِيكَ مِنْ كُلِّ شَيْءٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'اقْرَئِيهَا ثَلَاثًا مَعَ الْفَلَقِ وَالنَّاسِ فِي الصَّبَاحِ وَأَنْتِ تَسْتَحْضِرِينَ كِفَايَةَ اللَّهِ وَوَحْدَانِيَّتَهُ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'morning_falaq',
      category: DhikrCategory.morning,
      arabicText:
          'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ الْفَلَقِ، مِن شَرِّ مَا خَلَقَ، وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ، وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ، وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      englishText:
          'Say: I seek refuge with the Lord of the Dawn. From the mischief of created things; From the mischief of Darkness as it overspreads; From the mischief of those who blow on knots; And from the mischief of the envious one as he practises envy',
      frenchText:
          'Dis : "Je cherche protection auprès du Seigneur de l’aube naissante, contre le mal des êtres qu’Il a créés, contre le mal de l’obscurité quand elle s’approfondit, contre le mal de celles qui soufflent [les sorcières] sur les nœuds, et contre le mal de l’envieux quand il envie"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul a‘ūdhu bi-rabbi al-falaq, min sharri mā khalaq, wa-min sharri ghāsiqin idhā waqab, wa-min sharri an-naffāthāti fī al-‘uqad, wa-min sharri ḥāsidin idhā ḥasad',
      virtue:
          'تَبُثُّ فِي نَفْسِكِ شُعُورًا بِالْأَمَانِ حِينَ تَلُوذِينَ بِرَبِّ الْفَلَقِ مِنْ كُلِّ شَرٍّ خَفِيٍّ أَوْ حَسَدٍ، فَلَا يَسْتَبِدُّ بِكِ الْقَلَقُ طِوَالَ يَوْمِكِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ خُبَيْبٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ لِي رَسُولُ اللَّهِ ﷺ: «قُلْ: {قُلْ هُوَ اللَّهُ أَحَدٌ} وَالْمُعَوِّذَتَيْنِ حِينَ تُمْسِي وَحِينَ تُصْبِحُ ثَلَاثَ مَرَّاتٍ تَكْفِيكَ مِنْ كُلِّ شَيْءٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'اقْرَئِيهَا ثَلَاثَ مَرَّاتٍ كُلَّ صَبَاحٍ بِنِيَّةِ التَّحَصُّنِ بِرَبِّ الْفَلَقِ مِنْ كُلِّ شَرٍّ وَحَسَدٍ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'morning_nas',
      category: DhikrCategory.morning,
      arabicText:
          'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ النَّاسِ، مَلِكِ النَّاسِ، إِلَهِ النَّاسِ، مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ، الَّذِي يُوسْوَسُ فِي صُدُورِ النَّاسِ، مِنَ الْجِنَّةِ وَالنَّاسِ',
      englishText:
          'Say: I seek refuge with the Lord of Mankind, the King of Mankind, the God of Mankind, from the mischief of the Whisperer (of Evil), who withdraws (after his whisper). Who whispers into the hearts of Mankind. Among Jinns and among Men',
      frenchText:
          'Dis : "Je cherche protection auprès du Seigneur des hommes, Le Souverain des hommes, Dieu des hommes, contre le mal du mauvais conseiller, furtif, qui souffle le mal dans les poitrines des hommes, qu’il [le conseiller] soit un djinn, ou un être humain"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul a‘ūdhu bi-rabbi an-nās, maliki an-nās, ilāhi an-nās, min sharri al-waswāsi al-khannās, alladhī yuwaswisu fī ṣudūri an-nās, mina al-jinnati wa-an-nās',
      virtue:
          'تُحَصِّنُ صَدْرَكِ مِنَ الْوَسَاوِسِ وَالْأَفْكَارِ الَّتِي تُعَكِّرُ صَفَاءَكِ، وَتُعِيدُ لِقَلْبِكِ هُدُوءَهُ بِلُجُوئِكِ إِلَى رَبِّ النَّاسِ وَإِلَهِهِمْ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ خُبَيْبٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ لِي رَسُولُ اللَّهِ ﷺ: «قُلْ: {قُلْ هُوَ اللَّهُ أَحَدٌ} وَالْمُعَوِّذَتَيْنِ حِينَ تُمْسِي وَحِينَ تُصْبِحُ ثَلَاثَ مَرَّاتٍ تَكْفِيكَ مِنْ كُلِّ شَيْءٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'تَمَهَّلِي عِنْدَ قِرَاءَتِهَا ثَلَاثًا كُلَّ صَبَاحٍ، وَسَلِّمِي خَوَاطِرَكِ وَمَخَاوِفَكِ إِلَى رَبِّ النَّاسِ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'morning_1',
      category: DhikrCategory.morning,
      arabicText:
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ، وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ',
      englishText:
          'We have reached the morning and at this very time unto Allah belongs all sovereignty, and all praise is for Allah. None has the right to be worshipped except Allah, alone, without partner, to Him belongs all sovereignty and praise and He is over all things omnipotent. My Lord, I ask You for the good of this day and the good of what follows it and I seek refuge in You from the evil of this day and the evil of what follows it. My Lord, I seek refuge in You from laziness and senility. My Lord, I seek refuge in You from torment in the Fire and torment in the grave',
      frenchText:
          "Nous sommes au matin et la royauté appartient à Allah. Louange à Allah. Il n’y a de divinité qu’Allah, l’Unique sans associé. À Lui la royauté et la louange, et Il est Capable de toute chose. Seigneur ! Je Te demande le bien de ce jour et le bien de ce qui le suit ; et je me réfugie auprès de Toi contre le mal de ce jour et le mal de ce qui le suit. Seigneur ! Je me réfugie auprès de Toi contre la paresse et les maux de la vieillesse. Seigneur ! Je me réfugie auprès de Toi contre le châtiment du Feu et le châtiment de la tombe",
      phoneticText: 'Aṣbaḥnā wa-aṣbaḥa al-mulku lillāh, wa-l-ḥamdu lillāh, lā ilāha illā Allāh waḥdahu lā sharīka lah, lahu al-mulku wa-lahu al-ḥamdu, wa-huwa ‘alā kulli shay’in qadīr. Rabbi as’aluka khayra mā fī hādhā al-yawmi wa-khayra mā ba‘dahu, wa-a‘ūdhu bika min sharri mā fī hādhā al-yawmi wa-sharri mā ba‘dahu, rabbi a‘ūdhu bika mina al-kasali wa-sū’i al-kibar, rabbi a‘ūdhu bika min ‘adhābin fī an-nāri wa-‘adhābin fī al-qabr',
      virtue:
          'تُسَلِّمِينَ بِهَا يَوْمَكِ قَبْلَ أَنْ يَبْدَأَ، فَتَبْدَئِينَ صَبَاحَكِ بِحَمْدٍ وَهِمَّةٍ، مُسْتَعِيذَةً مِنَ الْكَسَلِ وَضِيقِ الصَّدْرِ، وَمُوقِنَةً أَنَّ الْخَيْرَ كُلَّهُ بِيَدِهِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ مَسْعُودٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ نَبِيُّ اللَّهِ ﷺ إِذَا أَصْبَحَ قَالَ: «أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ... رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ...».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِيهَا عِنْدَ اسْتِقْبَالِ النَّهَارِ، وَاسْتَحْضِرِي فِي قَلْبِكِ هَدَفًا وَاحِدًا طَيِّبًا تَسْأَلِينَ اللَّهَ خَيْرَهُ الْيَوْمَ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'morning_2',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
      englishText:
          'O Allah, by Your leave we have reached the morning and by Your leave we have reached the evening, by Your leave we live and die and unto You is our resurrection',
      frenchText:
          'Ô Allah ! C’est par Toi que nous sommes au matin et c’est par Toi que nous sommes au soir. C’est par Toi que nous vivons et c’est par Toi que nous mourons, et c’est vers Toi que se fera la résurrection',
      phoneticText: 'Allāhumma bika aṣbaḥnā, wa-bika amsaynā, wa-bika naḥyā, wa-bika namūtu, wa-ilayka an-nushūr',
      virtue: 'تُذَكِّرُكِ مَعَ كُلِّ إِشْرَاقَةِ شَمْسٍ أَنَّ حَيَاتَكِ وَأَنْفَاسَكِ وَتَدْبِيرَ أَمْرِكِ كُلَّهُ بِاللَّهِ، فَتَخِفُّ عَنْكِ مَشَقَّةُ التَّحَكُّمِ فِي كُلِّ تَفَاصِيلِ يَوْمِكِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ النَّبِيُّ ﷺ يُعَلِّمُ أَصْحَابَهُ يَقُولُ: «إِذَا أَصْبَحَ أَحَدُكُمْ فَلْيَقُلْ: اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ',
      practiceTip:
          'خُذِي نَفَسًا هَادِئًا مَعَ إِشْرَاقَةِ الصَّبَاحِ وَقُولِيهَا وَأَنْتِ تُجَدِّدِينَ التَّسْلِيمَ لِتَدْبِيرِ اللَّهِ فِي يَوْمِكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'morning_sayyid',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ أَنْتَ رَبِّي لاَ إِلَهَ إِلاَّ أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لاَ يَغْفِرُ الذُّنُوبَ إِلاَّ أَنْتَ',
      englishText:
          'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant, and I abide by Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favor upon me and I acknowledge my sin, so forgive me, for none forgives sins except You',
      frenchText:
          'Ô Allah ! Tu es mon Seigneur, il n’y a de divinité que Toi. C’est Toi qui m’as créé et je suis Ton serviteur. Je suis Ton engagement et Ta promesse autant que je le puis. Je me réfugie auprès de Toi contre le mal de ce que j’ai fait. Je reconnais Tes bienfaits envers moi et je reconnais mon péché. Pardonne-moi donc, car nul ne pardonne les péchés si ce n’est Toi',
      phoneticText: 'Allāhumma anta rabbī lā ilāha illā ant, khalaqtanī wa-anā ‘abduk, wa-anā ‘alā ‘ahdika wa-wa‘dika mā astaṭa‘t, a‘ūdhu bika min sharri mā ṣana‘t, abū’u laka bi-ni‘matika ‘alayy, wa-abū’u bi-dhanbī fa-ghfir lī fa-innahu lā yaghfiru adh-dhunūba illā ant',
      virtue:
          'تَجْمَعُ لَكِ بَيْنَ الِاعْتِرَافِ بِالنِّعْمَةِ وَالتَّوْبَةِ الصَّادِقَةِ مِنَ التَّقْصِيرِ، فَتَمْسَحُ عَنْ قَلْبِكِ ثِقَلَ الذَّنْبِ وَتَمْلَؤُهُ رَجَاءً وَمَحَبَّةً لِلَّهِ.',
      sourceText:
          'عَنْ شَدَّادِ بْنِ أَوْسٍ رَضِيَ اللَّهُ عَنْهُ عَنِ النَّبِيِّ ﷺ: «سَيِّدُ الِاسْتِغْفَارِ أَنْ تَقُولَ: اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ... فَمَنْ قَالَهَا مِنَ النَّهَارِ مُوقِنًا بِهَا، فَمَاتَ مِنْ يَوْمِهِ قَبْلَ أَنْ يُمْسِيَ، فَهُوَ مِنْ أَهْلِ الْجَنَّةِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'قُولِيهَا مَرَّةً فِي الصَّبَاحِ بِقَلْبٍ مُوقِنٍ؛ تَذَكَّرِي نِعْمَةً تَشْكُرِينَ اللَّهَ عَلَيْهَا وَتَقْصِيرًا تَتُوبِينَ مِنْهُ.',
      practiceIsSunnah: true,
      repetitions: 1,
      isEssential: true,
    ),
    Dhikr(
      id: 'morning_testimony',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ',
      englishText:
          "O Allah, I have entered the morning and I call upon You, the bearers of Your Throne, Your angels and all of Your creation to witness that surely You are Allah, there is none worthy of worship but You alone, You have no partners, and that Muhammad is Your slave and Your Messenger",
      frenchText:
          "Ô Allah ! Me voici au matin, je Te prends à témoin, et je prends à témoin les porteurs de Ton Trône, Tes anges et toute Ta création, pour témoigner que Tu es Allah, nulle divinité ne mérite d'être adorée à part Toi, l'Unique sans associé, et que Muhammad est Ton serviteur et Ton Messager",
      phoneticText: 'Allāhumma innī aṣbaḥtu ush-hiduka, wa-ush-hidu ḥamalata ‘arshika, wa-malā’ikataka, wa-jamī‘a khalqik, annaka anta Allāhu lā ilāha illā anta waḥdaka lā sharīka lak, wa-anna Muḥammadan ‘abduka wa-rasūluk',
      virtue:
          'لَحْظَةُ صِدْقٍ مَهِيبَةٌ تُجَدِّدِينَ فِيهَا شَهَادَتَكِ بِالْوَحْدَانِيَّةِ وَرِسَالَةِ النَّبِيِّ ﷺ كُلَّ صَبَاحٍ، فَيَثْبُتُ قَلْبُكِ وَتَشْعُرِينَ بِالِانْتِمَاءِ وَالشَّرَفِ بِدِينِكِ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ حِينَ يُصْبِحُ أَوْ يُمْسِي: اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ وَأُشْهِدُ حَمَلَةَ عَرْشِكَ... أَعْتَقَهُ اللَّهُ مِنَ النَّارِ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ',
      practiceTip:
          'رَدِّدِيهَا أَرْبَعَ مَرَّاتٍ فِي الصَّبَاحِ بِحُضُورِ قَلْبٍ وَكَأَنَّكِ تُجَدِّدِينَ مِيثَاقَكِ مَعَ اللَّهِ أَوَّلَ النَّهَارِ.',
      practiceIsSunnah: true,
      repetitions: 4,
    ),
    Dhikr(
      id: 'morning_shukr',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
      englishText:
          'O Allah, whatever blessing has been received by me or by any of Your creatures in the morning is from You alone, without partner. To You belongs all praise and to You belongs all thanks',
      frenchText:
          'Ô Allah ! Tout bienfait qui m’arrive à moi ou à l’une de Tes créatures en ce matin provient de Toi seul, sans associé. À Toi la louange et à Toi le remerciement',
      phoneticText: 'Allāhumma mā aṣbaḥa bī min ni‘matin aw bi-aḥadin min khalqika fa-minka waḥdaka lā sharīka lak, fa-laka al-ḥamdu wa-laka ash-shukr',
      virtue: 'تُدَرِّبُ عَيْنَيْكِ عَلَى رُؤْيَةِ النِّعَمِ الصَّغِيرَةِ قَبْلَ الْكَبِيرَةِ، فِي نَفْسِكِ وَفِي مَنْ حَوْلَكِ، فَيُصْبِحُ الشُّكْرُ عَادَةً تُلَيِّنُ قَلْبَكِ وَتُبَارِكُ يَوْمَكِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ غَنَّامٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ حِينَ يُصْبِحُ: اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ، فَقَدْ أَدَّى شُكْرَ يَوْمِهِ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ',
      practiceTip:
          'قَبْلَ أَنْ تَنْطِقِي بِهَا، سَمِّي فِي سِرِّكِ نِعْمَتَيْنِ تَنْعَمِينَ بِهِمَا هَذَا الصَّبَاحَ ثُمَّ اشْكُرِي اللَّهَ عَلَيْهِمَا.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'morning_hasbi',
      category: DhikrCategory.morning,
      arabicText:
          'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      frenchText:
          'Allah me suffit. Il n’y a de divinité que Lui. C’est en Lui que je place ma confiance et Il est le Seigneur du Trône Immense',
      phoneticText: 'Ḥasbiya Allāhu lā ilāha illā huwa ‘alayhi tawakkaltu wa-huwa rabbu al-arshi al-‘aẓīm',
      englishText:
          'Allah is sufficient for me. None has the right to be worshipped except Him. In Him I put my trust and He is the Lord of the Mighty Throne',
      virtue:
          'تُسْقِطُ عَنْ كَاهِلِكِ هَمَّ مَا يُقْلِقُكِ وَمَا لَا تَمْلِكِينَهُ؛ فَحِينَ تُرَدِّدِينَ أَنَّ اللَّهَ وَحْدَهُ يَكْفِيكِ، تَتَسِعُ رُوحُكِ وَيَسْكُنُ خَوْفُكِ.',
      sourceText:
          'أَثَرٌ عَنْ أَبِي الدَّرْدَاءِ رَضِيَ اللَّهُ عَنْهُ: «مَنْ قَالَ إِذَا أَصْبَحَ وَإِذَا أَمْسَى: حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ، سَبْعَ مَرَّاتٍ، كَفَاهُ اللَّهُ مَا أَهَمَّهُ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ (مَوْقُوفًا)',
      practiceTip:
          'رَدِّدِيهَا سَبْعَ مَرَّاتٍ فِي الصَّبَاحِ، وَمَعَ كُلِّ مَرَّةٍ اتْرُكِي هَمًّا وَاحِدًا بَيْنَ يَدَيِ اللَّهِ تَعَالَى.',
      practiceIsSunnah: false,
      repetitions: 7,
      isEssential: true,
    ),
    Dhikr(
      id: 'morning_aafiyah_2',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ: فِي دِينِي وَدُنْيَايَ وَأَهْلِي، وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي، وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
      frenchText:
          'Ô Allah ! Je Te demande le pardon et le salut dans ma religion, ma vie ici-bas, ma famille et mes biens. Ô Allah ! Cache mes défauts et apaise mes craintes. Ô Allah ! Protège-moi par devant, par derrière, sur ma droite, sur ma gauche et au-dessus de moi. Et je me réfugie auprès de Ta grandeur contre le fait d’être englouti par-dessous moi',
      phoneticText: 'Allāhumma innī as’aluka al-‘afwa wa-l-‘āfiyata fī ad-dunyā wa-l-ākhirah, Allāhumma innī as’aluka al-‘afwa wa-l-‘āfiyata fī dīnī wa-dunyāya wa-ahlī wa-mālī, Allāhumma astur ‘awrātī wa-āmin raw‘ātī, Allāhumma iḥfaẓnī min bayni yadayy wa-min khalfī wa-‘an yamīnī wa-‘an shimālī wa-min fawqī, wa-a‘ūdhu bi-caẓamatika an ughtāla min taḥtī',
      englishText:
          'O Allah, I ask You for pardon and well-being in this world and the next. O Allah, I ask You for pardon and well-being in my religion and my worldly affairs, and in my family and my property. O Allah, conceal my faults and soothe my fears. O Allah, guard me from the front and from behind, from my right and from my left, and from above me, and I seek refuge in Your Greatness lest I be swallowed up from beneath me',
      virtue:
          'تُحِيطُكِ وَأَهْلَكِ وَبَيْتَكِ بِسِيَاجٍ مِنَ الدُّعَاءِ مِنْ كُلِّ جِهَةٍ، فَتَسْأَلِينَ اللَّهَ السَّتْرَ وَسَكِينَةَ الرَّوْعِ وَالْعَافِيَةَ فِي دِينِكِ وَدُنْيَاكِ.',
      sourceText:
          'عَنِ ابْنِ عُمَرَ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: لَمْ يَكُنْ رَسُولُ اللَّهِ ﷺ يَدَعُ هَؤُلَاءِ الدَّعَوَاتِ حِينَ يُمْسِي وَحِينَ يُصْبِحُ: «اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ...».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَابْنُ مَاجَهْ',
      practiceTip:
          'اسْتَحْضِرِي وَجُوهَ أَهْلِكِ وَأَحْبَابِكِ وَأَنْتِ تَقُولِينَ «وَأَهْلِي وَمَالِي» فَيَشْمَلَهُمْ دُعَاؤُكِ كُلَّ صَبَاحٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'morning_afiyah',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ. اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ، وَالْفَقْرِ، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَهَ إِلَّا أَنْتَ',
      frenchText:
          'Ô Allah ! Préserve ma santé dans mon corps, mon ouïe et ma vue. Il n’y a de divinité que Toi. Ô Allah ! Je me réfugie auprès de Toi contre la mécréance et la pauvreté, et je me réfugie auprès de Toi contre le châtiment de la tombe. Il n’y a de divinité que Toi',
      phoneticText: 'Allāhumma ‘āfinī fī badanī, Allāhumma ‘āfinī fī sam‘ī, Allāhumma ‘āfinī fī baṣarī, lā ilāha illā ant. Allāhumma innī a‘ūdhu bika mina al-kufri wa-l-faqri, wa-a‘ūdhu bika min ‘adhābi al-qabr, lā ilāha illā ant',
      englishText:
          'O Allah, make me healthy in my body, my hearing and my sight. None has the right to be worshipped except You. O Allah, I seek refuge in You from disbelief and poverty, and I seek refuge in You from the torment of the grave. None has the right to be worshipped except You',
      virtue:
          'تُشْعِرُكِ بِقِيمَةِ الْعَافِيَةِ الَّتِي نَغْفُلُ عَنْهَا أَحْيَانًا، وَتَدْعِينَ اللَّهَ أَنْ يُبَارِكَ لَكِ فِي صِحَّةِ جَسَدِكِ وَحَوَاسِّكِ الَّتِي بِهَا تَعْبُدِينَهُ وَتَنْفَعِينَ غَيْرَكِ.',
      sourceText:
          'عَنْ عَبْدِ الرَّحْمَنِ بْنِ أَبِي بَكْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّهُ قَالَ لِأَبِيهِ: يَا أَبَتِ إِنِّي أَسْمَعُكَ تَدْعُو كُلَّ غَدَاةٍ: «اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي...» تُعِيدُهَا ثَلَاثًا حِينَ تُصْبِحُ وَثَلَاثًا حِينَ تُمْسِي، قَالَ: إِنِّي سَمِعْتُ رَسُولَ اللَّهِ ﷺ يَدْعُو بِهِنَّ.',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ',
      practiceTip:
          'رَدِّدِيهَا ثَلَاثَ مَرَّاتٍ كُلَّ صَبَاحٍ مَعَ اسْتِشْعَارِ نِعْمَةِ السَّمْعِ وَالْبَصَرِ وَصِحَّةِ الْجَسَدِ.',
      practiceIsSunnah: true,
      repetitions: 3,
    ),
    Dhikr(
      id: 'morning_bismillah',
      category: DhikrCategory.morning,
      arabicText:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهو السَّمِيعُ الْعَلِيمُ',
      englishText:
          'In the Name of Allah, Who with His Name nothing can cause harm in the earth nor in the heavens, and He is the All-Hearing, the All-Knowing',
      frenchText:
          'Au nom d’Allah, tel qu’en compagnie de Son Nom rien ne peut nuire sur terre ni dans le ciel, et Il est l’Audient, l’Omniscient',
      phoneticText: 'Bismillāhi alladhī lā yaḍurru ma‘a ismihi shay’un fī al-arḍi wa-lā fī as-samā’i wa-huwa as-samī‘u al-‘alīm',
      virtue: 'تَزْرَعُ فِي نَفْسِكِ طُمَأْنِينَةً عَمِيقَةً وَتُبَدِّدُ الْخَوْفَ مِنَ الْمُفَاجَآتِ؛ فَمَنِ اسْتَعَانَ بِاسْمِ اللَّهِ السَّمِيعِ الْعَلِيمِ سَارَ فِي يَوْمِهِ بِثَبَاتٍ.',
      sourceText:
          'عَنْ عُثْمَانَ بْنِ عَفَّانَ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «مَا مِنْ عَبْدٍ يَقُولُ فِي صَبَاحِ كُلِّ يَوْمٍ وَمَسَاءِ كُلِّ لَيْلَةٍ: بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ، ثَلَاثَ مَرَّاتٍ، لَمْ يَضُرَّهُ شَيْءٌ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ وَأَبُو دَاوُدَ',
      practiceTip:
          'قُولِيهَا ثَلَاثَ مَرَّاتٍ كُلَّ صَبَاحٍ بِيَقِينٍ تَامٍّ قَبْلَ الِانْطِلَاقِ إِلَى أَعْمَالِ يَوْمِكِ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'morning_raditu',
      category: DhikrCategory.morning,
      arabicText:
          'رَضِيتُ بِاللَّهِ رَبَّاً، وَبِالْإِسْلَامِ دِيناً، وَبِمُحَمَّدٍ ﷺ نَبِيَّاً',
      englishText:
          'I am pleased with Allah as my Lord, with Islam as my religion and with Muhammad (peace and blessings of Allah be upon him) as my Prophet',
      frenchText:
          'J’ai agréé Allah comme Seigneur, l’Islam comme religion et Muhammad (salut et bénédictions d’Allah sur lui) comme Prophète',
      phoneticText: 'Raḍītu billāhi rabban, wa-bi-l-islāmi dīnan, wa-bi-Muḥammadin ﷺ nabiyyan',
      virtue:
          'تُصَفِّي قَلْبَكِ مِنْ السَّخَطِ وَالتَّمَرُّدِ، وَتُعْلِنِينَ رِضَاكِ التَّامَّ بِاللَّهِ وَبِشَرْعِهِ وَبِرَسُولِهِ ﷺ، فَيَتَنَزَّلُ الْقَبُولُ وَالسَّلَامُ عَلَى رُوحِكِ.',
      sourceText:
          'عَنْ ثَوْبَانَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَا مِنْ عَبْدٍ مُسْلِمٍ يَقُولُ حِينَ يُصْبِحُ وَحِينَ يُمْسِي ثَلَاثَ مَرَّاتٍ: رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا، إِلَّا كَانَ حَقًّا عَلَى اللَّهِ أَنْ يُرْضِيَهُ يَوْمَ الْقِيَامَةِ».',
      sourceRef: 'رَوَاهُ أَحْمَدُ وَالتِّرْمِذِيُّ',
      practiceTip:
          'قُولِيهَا ثَلَاثَ مَرَّاتٍ فِي الصَّبَاحِ، وَأَنْتِ تُعْلِنِينَ رِضَاكِ عَمَّا اخْتَارَهُ اللَّهُ لَكِ فِي هَذَا الْيَوْمِ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'morning_ya_hayyu',
      category: DhikrCategory.morning,
      arabicText:
          'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
      frenchText:
          'Ô Vivant ! Ô Celui qui subsiste par Lui-même ! C’est par Ta miséricorde que j’appelle au secours. Améliore ma situation entière et ne me laisse pas à mon propre sort, ne serait-ce que le temps d’un clin d’œil',
      phoneticText: 'Yā Ḥayyu yā Qayyūm bi-raḥmatika astaghīth aṣliḥ lī sha’nī kullahu wa-lā takilnī ilā nafsī ṭarfata ‘ayn',
      englishText:
          'O Ever Living, O Self-Subsisting, by Your mercy I seek help. Amend for me all my affairs and do not leave me to myself even for the blinking of an eye',
      virtue:
          'وَصِيَّةُ أَبٍ حَنُونٍ لِابْنَتِهِ رَضِيَ اللَّهُ عَنْهَا، تُعَلِّمُكِ أَنْ تَسْتَرِيحِي مِنْ ثِقَلِ الْكَمَالِ وَالِاعْتِمَادِ عَلَى نَفْسِكِ، وَتَطْلُبِي إِصْلَاحَ شَأْنِكِ كُلِّهِ بِرَحْمَتِهِ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ النَّبِيُّ ﷺ لِفَاطِمَةَ رَضِيَ اللَّهُ عَنْهَا: «مَا يَمْنَعُكِ أَنْ تَسْمَعِي مَا أُوصِيكِ بِهِ، أَنْ تَقُولِي إِذَا أَصْبَحْتِ وَإِذَا أَمْسَيْتِ: يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ».',
      sourceRef: 'رَوَاهُ النَّسَائِيُّ وَالْحَاكِمُ',
      practiceTip:
          'قُولِيهَا ثَلَاثًا صَبَاحًا وَاسْتَحْضِرِي لُطْفَ وَصِيَّةِ النَّبِيِّ ﷺ لِفَاطِمَةَ؛ فَدَعِي الثِّقَلَ وَاطْلُبِي عَوْنَهُ.',
      practiceIsSunnah: false,
      repetitions: 3,
    ),
    Dhikr(
      id: 'morning_abu_bakr',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ، وَأَنْ أَقْتَرِفَ عَلَى نَفْسِي سُوءًا، أَوْ أَجُرَّهُ إِلَى مُسْلِمٍ',
      englishText:
          "O Allah, Knower of the unseen and the seen, Creator of the heavens and the earth, Lord and Sovereign of all things. I bear witness that none has the right to be worshipped except You. I seek refuge in You from the evil of my soul and from the evil and shirk of the devil, and from committing any wrong against myself or bringing it upon another Muslim",
      frenchText:
          "Ô Allah ! Toi qui connais l'Inconnu et le Témoigné, Créateur des cieux et de la terre, Seigneur et Souverain de toute chose. Je témoigne qu'il n'y a de divinité que Toi. Je me réfugie auprès de Toi contre le mal de mon âme, contre le mal de Satan et de son polythéisme, et contre le fait de me faire du mal à moi-même ou d'en faire à un autre musulman",
      phoneticText: 'Allāhumma ‘ālimal-ghaybi wash-shahādah, fāṭira as-samāwāti wa-l-arḍ, rabba kulli shay’in wa-malīkah, ash-hadu an lā ilāha illā ant, a‘ūdhu bika min sharri nafsī, wa-min sharri ash-shayṭāni wa-shirkih, wa-an aqtarifa ‘alā nafsī sū’an, aw ajurrahu ilā muslim',
      virtue:
          'تُعِينُكِ عَلَى صَوْنِ لِسَانِكِ وَقَلْبِكِ وَمُرَاقَبَةِ نَفْسِكِ، فَتَحْيَيْنَ يَوْمَكِ حَرِيصَةً عَلَى أَلَّا تَظْلِمِي نَفْسَكِ وَلَا تُؤْذِيَ أَحَدًا مِنْ خَلْقِهِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ أَبَا بَكْرٍ الصِّدِّيقَ رَضِيَ اللَّهُ عَنْهُ قَالَ: يَا رَسُولَ اللَّهِ مُرْنِي بِكَلِمَاتٍ أَقُولُهُنَّ إِذَا أَصْبَحْتُ وَإِذَا أَمْسَيْتُ، فَعَلَّمَهُ: «قُلِ: اللَّهُمَّ فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ...» وَقَالَ: «قُلْهَا إِذَا أَصْبَحْتَ وَإِذَا أَمْسَيْتَ وَإِذَا أَخَذْتَ مَضْجَعَكَ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ وَأَبُو دَاوُدَ',
      practiceTip:
          'انْوِي مَعَ قِرَاءَتِهَا صَبَاحًا أَنْ يَمُرَّ يَوْمُكِ بِلَا أَذًى لِنَفْسِكِ وَلَا كَلِمَةٍ تَجْرَحُ أَحَدًا.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'morning_fitra',
      category: DhikrCategory.morning,
      arabicText:
          'أَصْبَحْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ، حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ',
      englishText:
          "We have entered the morning upon the natural religion of Islam, the word of sincere devotion, the religion of our Prophet Muhammad (peace and blessings of Allah be upon him), and the faith of our father Ibrahim, a man of pure belief and a Muslim, and he was not of those who worship others besides Allah",
      frenchText:
          "Nous voici au matin, sur la saine nature de l'Islam, sur la parole du dévouement sincère, sur la religion de notre Prophète Muhammad (salut et bénédictions d'Allah sur lui) et sur la confession de notre père Ibrahim, qui était un pur monothéiste, soumis à Allah, et n'était point du nombre des associateurs",
      phoneticText:
          "Aṣbaḥnā ‘alā fiṭrati al-islām, wa-‘alā kalimati al-ikhlāṣ, wa-‘alā dīni nabiyyinā Muḥammadin ﷺ, wa-‘alā millati abīnā Ibrāhīma ḥanīfan musliman wa-mā kāna mina al-mushrikīn",
      virtue:
          'تَجْدِيدٌ دَافِئٌ لِعَهْدِكِ مَعَ اللَّهِ عَلَى الْفِطْرَةِ النَّقِيَّةِ، يُذَكِّرُكِ بِهَوِيَّتِكِ وَغَايَتِكِ الْأَسْمَى كُلَّمَا كَثُرَتْ مَشَاغِلُ الدُّنْيَا مِنْ حَوْلِكِ.',
      sourceText:
          'عَنْ عَبْدِ الرَّحْمَنِ بْنِ أَبْزَى رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ النَّبِيُّ ﷺ إِذَا أَصْبَحَ قَالَ: «أَصْبَحْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ».',
      sourceRef: 'رَوَاهُ أَحْمَدُ وَالنَّسَائِيُّ',
      practiceTip:
          'قُولِيهَا فِي بِدَايَةِ الصَّبَاحِ تَجْدِيدًا لِنِيَّتِكِ بِأَنْ تَكُونَ أَعْمَالُكِ الْيَوْمَ عَلَى الْفِطْرَةِ وَالسُّنَّةِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'morning_subhan',
      category: DhikrCategory.morning,
      arabicText:
          'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ',
      frenchText:
          'Gloire et louange à Allah, autant de fois qu’Il a de créatures, autant qu’Il Lui plaît, autant que pèse Son Trône et autant qu’il faudrait d’encre pour écrire Ses paroles',
      phoneticText: 'Subḥān Allāhi wa-bi-ḥamdih, ‘adada khalqih, wa-riḍā nafsih, wa-zinata ‘arshih, wa-midāda kalimātih',
      englishText:
          'Glory is to Allah and praise is to Him, by the multitude of His creation, by His Pleasure, by the weight of His Throne, and by the extent of His Words',
      virtue:
          'بِشَارَةٌ لِكُلِّ امْرَأَةٍ مَشْغُولَةٍ؛ فَفِي دَقِيقَةٍ وَاحِدَةٍ مِنَ الْحُضُورِ وَالتَّأَمُّلِ، تُرَدِّدِينَ كَلِمَاتٍ تَتَّسِعُ بِقَدْرِ عَظَمَةِ الْخَلْقِ وَجَلَالِ الرَّبِّ.',
      sourceText:
          'عَنْ جُوَيْرِيَةَ بِنْتِ الْحَارِثِ رَضِيَ اللَّهُ عَنْهَا أَنَّ النَّبِيَّ ﷺ قَالَ لَهَا: «لَقَدْ قُلْتُ بَعْدَكِ أَرْبَعَ كَلِمَاتٍ، ثَلَاثَ مَرَّاتٍ، لَوْ وُزِنَتْ بِمَا قُلْتِ مُنْذُ الْيَوْمِ لَوَزَنَتْهُنَّ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِيهَا ثَلَاثَ مَرَّاتٍ فِي الصَّبَاحِ، وَلَا تَتَعَجَّلِي لِتَتَأَمَّلِي عَظَمَةَ خَلْقِ اللَّهِ وَسَعَةَ كَلِمَاتِهِ.',
      practiceIsSunnah: true,
      repetitions: 3,
    ),
    Dhikr(
      id: 'morning_istighfar_grand',
      category: DhikrCategory.morning,
      arabicText:
          'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيَّ الْقَيُّومَ وَأَتُوبُ إِلَيْهِ',
      englishText:
          "I seek the forgiveness of Allah the Mighty, whom there is none worthy of worship except Him, the Living, the Eternal, and I repent to Him",
      frenchText:
          "Je demande pardon à Allah l'Immense, en dehors duquel il n'y a pas d'autre divinité, le Vivant, Celui qui subsiste par Lui-même, et je me repens à Lui",
      phoneticText: 'Astaghfiru Allāha al-‘aẓīm alladhī lā ilāha illā huwa al-ḥayyu al-qayyūmu wa-atūbu ilayh',
      virtue: 'تَفْتَحُ لَكِ بَابَ الْأَمَلِ مَهْمَا شَعَرْتِ بِالتَّقْصِيرِ؛ فَمَغْفِرَةُ اللَّهِ الْحَيِّ الْقَيُّومِ أَوْسَعُ مِنْ كُلِّ عَثْرَةٍ، وَتُعِيدُ لِقَلْبِكِ خِفَّتَهُ وَبِدَايَتَهُ الْجَدِيدَةَ.',
      sourceText:
          'عَنْ زَيْدٍ مَوْلَى النَّبِيِّ ﷺ أَنَّهُ سَمِعَ رَسُولَ اللَّهِ ﷺ يَقُولُ: «مَنْ قَالَ: أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ، غُفِرَ لَهُ وَإِنْ كَانَ فَرَّ مِنَ الزَّحْفِ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'قُولِيهَا ثَلَاثَ مَرَّاتٍ بِصِدْقٍ مَعَ إِعْطَاءِ نَفْسِكِ بِدَايَةً صَافِيَةً بِلَا جَلْدٍ وَلَا يَأْسٍ.',
      practiceIsSunnah: false,
      repetitions: 3,
    ),
    Dhikr(
      id: 'morning_shirk_protection',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أُشْرِكَ بِكَ شَيْئًا أَعْلَمُهُ، وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُهُ',
      frenchText:
          'Ô Allah ! Je cherche protection auprès de Toi contre le fait de T’associer quoi que ce soit alors que je le sais, et je Te demande pardon pour ce que je ne sais pas',
      phoneticText: 'Allāhumma innī a‘ūdhu bika an ushrika bika shay’an a‘lamuh, wa-astaghfiruka limā lā a‘lamuh',
      englishText:
          'O Allah, I seek refuge in You lest I should associate anything with You while I know it, and I seek Your forgiveness for what I do not know',
      virtue: 'تَحْرُسُ إِخْلَاصَكِ مِنَ الرِّيَاءِ وَطَلَبِ رِضَا النَّاسِ، وَتُرَبِّي قَلْبَكِ عَلَى صِدْقِ النِّيَّةِ وَأَنْ يَكُونَ عَمَلُكِ كُلُّهُ لِوَجْهِ اللَّهِ وَحْدَهُ.',
      sourceText:
          'عَنْ مَعْقِلِ بْنِ يَسَارٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ قَالَ لِأَبِي بَكْرٍ: «الشِّرْكُ فِيكُمْ أَخْفَى مِنْ دَبِيبِ النَّمْلِ، وَسَأَدُلُّكَ عَلَى شَيْءٍ إِذَا فَعَلْتَهُ أَذْهَبَ عَنْكَ صِغَارَ الشِّرْكِ وَكِبَارَهُ: تَقُولُ: اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أُشْرِكَ بِكَ وَأَنَا أَعْلَمُ، وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ فِي الْأَدَبِ الْمُفْرَدِ',
      practiceTip:
          'جَدِّدِي بِهَا إِخْلَاصَ نِيَّتِكِ كُلَّ صَبَاحٍ، لِيَكُونَ مَا تَفْعَلِينَهُ الْيَوْمَ خَالِصًا لِوَجْهِ اللَّهِ وَحْدَهُ.',
      practiceIsSunnah: false,
      repetitions: 3,
    ),
    Dhikr(
      id: 'morning_ilman_nafian',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
      frenchText:
          'Ô Allah ! Je Te demande un savoir utile, une subsistance bonne et une œuvre agréée',
      phoneticText: 'Allāhumma innī as’aluka ‘ilman nāfi‘an, wa-rizqan ṭayyiban, wa-‘amalan mutaqabbalan',
      englishText:
          'O Allah, I ask You for knowledge that is of benefit, a good provision, and deeds that will be accepted',
      virtue:
          'تَرْسُمُ لِيَوْمِكِ أَرْقَى ثَلَاثَةِ أَهْدَافٍ: عِلْمٌ يُنِيرُ عَقْلَكِ، وَرِزْقٌ طَيِّبٌ يُبَارِكُ بَيْتَكِ، وَعَمَلٌ خَالِصٌ يُرْضِي رَبَّكِ عَنْكِ.',
      sourceText:
          'عَنْ أُمِّ سَلَمَةَ رَضِيَ اللَّهُ عَنْهَا أَنَّ النَّبِيَّ ﷺ كَانَ يَقُولُ إِذَا صَلَّى الصُّبْحَ حِينَ يُسَلِّمُ: «اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا».',
      sourceRef: 'رَوَاهُ ابْنُ مَاجَهْ',
      practiceTip:
          'قُولِيهَا بَعْدَ التَّسْلِيمِ مِنْ صَلَاةِ الصُّبْحِ قَبْلَ أَنْ تَنْهَضِي مِنْ مُصَلَّاكِ.',
      practiceIsSunnah: true,
      repetitions: 3,
    ),
    Dhikr(
      id: 'morning_hamm_hazan',
      category: DhikrCategory.morning,
      arabicText:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ، وَغَلَبَةِ الرِّجَالِ',
      frenchText:
          'Ô Allah ! Je me protège auprès de Toi contre l’anxiété et la tristesse, l’incapacité et la paresse, l’avarice et la lâcheté, le poids de la dette et la domination des hommes',
      phoneticText: 'Allāhumma innī a‘ūdhu bika mina al-hammi wa-l-ḥazan, wa-l-‘ajzi wa-l-kasal, wa-l-jubni wa-l-bukhl, wa-ḍala‘i ad-dayni wa-ghalabati ar-rijāl',
      englishText:
          'O Allah, I seek refuge in You from anxiety and sorrow, weakness and laziness, miserliness and cowardice, the burden of debts and from being overpowered by men',
      virtue:
          'تُحَرِّرُكِ مِنْ قَلَقِ الْمُسْتَقْبَلِ وَأَسَفِ الْمَاضِي وَثِقَلِ التَّأْجِيلِ، فَتَسْتَغِيثِينَ بِاللَّهِ لِيُجَدِّدَ هِمَّتَكِ وَيُطْلِقَ يَدَكِ لِلْخَيْرِ وَالشَّجَاعَةِ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ النَّبِيُّ ﷺ يَقُولُ: «اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ، وَغَلَبَةِ الرِّجَالِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'ارْبُطِيهَا بِدَفْعِ التَّأْجِيلِ؛ بَعْدَ أَنْ تَقُولِيهَا ابْدَئِي بِمَهَمَّةٍ صَغِيرَةٍ وَاحِدَةٍ وَتَوَكَّلِي عَلَى اللَّهِ.',
      practiceIsSunnah: false,
      repetitions: 3,
    ),
    Dhikr(
      id: 'morning_salat_alanabi',
      category: DhikrCategory.morning,
      arabicText: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
      englishText: 'O Allah, send prayers and peace upon our Prophet Muhammad',
      frenchText: 'Ô Allah, prie sur notre Prophète Muhammad et salue-le',
      phoneticText: 'Allāhumma ṣalli wa-sallim ‘alā nabiyyinā Muḥammad',
      virtue:
          'تَمْلَأُ صَبَاحَكِ بِعَبِيرِ الْمَحَبَّةِ لِرَسُولِ اللَّهِ ﷺ وَتُوثِقُ صِلَةَ قَلْبِكِ بِسِيرَتِهِ، فَتَشْعُرِينَ بِالْبَرَكَةِ وَتَفْرِيجِ الْهَمِّ مَعَ كُلِّ صَلَاةٍ عَلَيْهِ.',
      sourceText:
          'عَنْ أَبِي الدَّرْدَاءِ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «مَنْ صَلَّى عَلَيَّ حِينَ يُصْبِحُ عَشْرًا، وَحِينَ يُمْسِي عَشْرًا، أَدْرَكَتْهُ شَفَاعَتِي يَوْمَ الْقِيَامَةِ».',
      sourceRef: 'رَوَاهُ الطَّبَرَانِيُّ',
      practiceTip:
          'صَلِّي عَلَى النَّبِيِّ ﷺ عَشْرَ مَرَّاتٍ صَبَاحًا بِهُدُوءٍ وَمَحَبَّةٍ وَاسْتِشْعَارِ سُنَّتِهِ فِي يَوْمِكِ.',
      practiceIsSunnah: true,
      repetitions: 10,
    ),
    Dhikr(
      id: 'morning_tahlil_100',
      category: DhikrCategory.morning,
      arabicText:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      frenchText:
          'Il n’y a de divinité qu’Allah, l’Unique sans associé. À Lui la royauté et la louange, et Il est Capable de toute chose',
      phoneticText: 'Lā ilāha illā Allāh waḥdahu lā sharīka lah, lahu al-mulku wa-lahu al-ḥamdu, wa-huwa ‘alā kulli shay’in qadīr',
      englishText:
          'None has the right to be worshipped except Allah, alone, without partner. To Him belongs all sovereignty and praise and He is over all things omnipotent',
      virtue: 'تُغْرَسُ بِهَا حَقِيقَةُ التَّوْحِيدِ فِي عُمْقِ قَلْبِكِ، وَتَجْعَلُ يَوْمَكِ مَحْفُوظًا مِنْ نَزَغَاتِ الشَّيْطَانِ وَضَجِيجِ النَّفْسِ الَّذِي يُشَتِّتُ طُمَأْنِينَتَكِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ: لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، فِي يَوْمٍ مِائَةَ مَرَّةٍ، كَانَتْ لَهُ عَدْلَ عَشْرِ رِقَابٍ، وَكُتِبَتْ لَهُ مِائَةُ حَسَنَةٍ، وَمُحِيَتْ عَنْهُ مِائَةُ سَيِّئَةٍ، وَكَانَتْ لَهُ حِرْزًا مِنَ الشَّيْطَانِ يَوْمَهُ ذَلِكَ حَتَّى يُمْسِيَ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'يُمْكِنُكِ تَوْزِيعُ الْمِائَةِ عَلَى أَوْقَاتِ الصَّبَاحِ وَأَنْتِ تُنْجِزِينَ مَهَامَّكِ، حَتَّى يَبْقَى لِسَانُكِ رَطْبًا بِالذِّكْرِ.',
      practiceIsSunnah: false,
      repetitions: 10,
    ),
    Dhikr(
      id: 'morning_astaghfir',
      category: DhikrCategory.morning,
      arabicText: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
      englishText: 'I seek Allah’s forgiveness and I turn in repentance to Him',
      frenchText: 'Je demande pardon à Allah et je me repens à Lui',
      phoneticText: 'Astaghfiru Allāha wa-atūbu ilayh',
      virtue: 'تُلَيِّنُ قَلْبَكِ كَمَا يُلَيِّنُ الْمَاءُ الْأَرْضَ الْيَابِسَةَ، وَتُعَوِّدُكِ عَلَى الرُّجُوعِ السَّرِيعِ إِلَى اللَّهِ بِلَا يَأْسٍ وَلَا تَأْخِيرٍ، مُقْتَدِيَةً بِنَبِيِّكِ ﷺ.',
      sourceText:
          'عَنِ الْأَغَرِّ الْمُزَنِيِّ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «يَا أَيُّهَا النَّاسُ تُوبُوا إِلَى اللَّهِ، فَإِنِّي أَتُوبُ فِي الْيَوْمِ إِلَيْهِ مِائَةَ مَرَّةٍ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'اتَّخِذِي لَهَا لَحْظَةً سَاكِنَةً أَثْنَاءَ يَوْمِكِ، وَاسْتَحْضِرِي فِي كُلِّ تَوْبَةٍ أَنَّ اللَّهَ يَفْرَحُ بِرُجُوعِكِ.',
      practiceIsSunnah: false,
      repetitions: 10,
    ),
    Dhikr(
      id: 'morning_tasbih_100',
      category: DhikrCategory.morning,
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      englishText: 'Glory is to Allah and praise is to Him',
      frenchText: 'Gloire et louange à Allah',
      phoneticText: 'Subḥān Allāhi wa bi-ḥamdih',
      virtue:
          'ذِكْرٌ خَفِيفٌ عَلَى اللِّسَانِ يُزِيلُ عَنْ صَدْرِكِ عَنَاءَ الْأَخْطَاءِ، وَيَجْمَعُ لَكِ بَيْنَ تَنْزِيهِ اللَّهِ وَشُكْرِهِ فِي مِسَاحَةٍ هَادِئَةٍ مِنْ يَوْمِكِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، فِي يَوْمٍ مِائَةَ مَرَّةٍ، حُطَّتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'اغْتَنِمِي بِهَا دَقَائِقَ الِانْتِظَارِ أَوِ الطَّرِيقِ كُلَّ صَبَاحٍ لِتَبْلُغِي الْمِائَةَ بِخِفَّةٍ وَسُكُونٍ.',
      practiceIsSunnah: false,
      repetitions: 100,
    ),

    // --- أذكار المساء ---
    Dhikr(
      id: 'evening_kursi',
      category: DhikrCategory.evening,
      arabicText:
          'أَعُوذُ بِاللَّهِ مِنَ الشَّيطَانِ الرَّجِيمِ\nاللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ وَلَا يَئُودُهُ حِفْظُهُمَا وَهو الْعَلِيُّ الْعَظِيمُ',
      englishText:
          'Allah! There is no god but He, the Living, the Self-subsisting, Eternal. No slumber can seize Him nor sleep. His are all things in the heavens and on earth. Who is there can intercede in His presence except as He permitteth? He knoweth what (appeareth to His creatures as) before or after or behind them, nor shall they compass aught of His knowledge except as He willeth. His Throne doth extend over the heavens and the earth, and He feeleth no fatigue in guarding and preserving them for He is the Most High, the Supreme (in glory)',
      frenchText:
          'Allah ! Point de divinité à part Lui, le Vivant, Celui qui subsiste par Lui-même "Al-Qayyûm". Ni somnolence ni sommeil ne Le saisissent. À Lui appartient tout ce qui est dans les cieux et sur la terre. Qui peut intercéder auprès de Lui sans Sa permission ? Il connaît leur passé et leur futur. Et, de Sa science, ils n’embrassent que ce qu’Il veut. Son Trône "Kursî" déborde les cieux et la terre, dont la garde ne Lui coûte aucune peine. Et Il est le Très Haut, l’Immense',
      phoneticText: 'Allāhu lā ilāha illā huwa al-ḥayyu al-qayyūm, lā ta’khudhuhu sinatun wa-lā nawm, lahu mā fī as-samāwāti wa-mā fī al-arḍ, man dhā alladhī yashfa‘u ‘indahu illā bi-idhnih, ya‘lamu mā bayna aydīhim wa-mā khalfahum, wa-lā yuḥīṭūna bi-shay’in min ‘ilmihi illā bi-mā shā’, wasi‘a kursiyyuhu as-samāwāti wa-l-arḍ, wa-lā ya’ūduhu ḥifẓuhumā wa-huwa al-‘aliyyu al-‘aẓīm',
      virtue:
          'تُغْلِقِينَ بِهَا بَابَ يَوْمِكِ عَلَى أَمَانٍ عَمِيقٍ، مُسْتَحْضِرَةً أَنَّ مَنْ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ يَحْفَظُكِ وَبَيْتَكِ طِوَالَ سَاعَاتِ اللَّيْلِ.',
      sourceText:
          'عَنْ أُبَيِّ بْنِ كَعْبٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ قَالَ فِي آيَةِ الْكُرْسِيِّ: «مَنْ قَالَهَا حِينَ يُمْسِي أُجِيرَ مِنَ الْجِنِّ حَتَّى يُصْبِحَ، وَمَنْ قَالَهَا حِينَ يُصْبِحُ أُجِيرَ مِنْهُمْ حَتَّى يُمْسِيَ».',
      sourceRef: 'رَوَاهُ النَّسَائِيُّ وَالْحَاكِمُ',
      practiceTip:
          'اقْرَئِيهَا مَرَّةً حِينَ يَدْخُلُ الْمَسَاءُ بِيَقِينٍ أَنَّ اللَّهَ يَحْفَظُكِ وَبَيْتَكِ حَتَّى تُصْبِحِي.',
      practiceIsSunnah: true,
      repetitions: 1,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_ikhlas',
      category: DhikrCategory.evening,
      arabicText:
          'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ\nقُلْ هُوَ اللَّهُ أَحَدٌ، اللَّهُ الصَّمَدُ، لَمْ يَلِدْ وَلَمْ يُولَدْ، وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      englishText:
          'Say: He is Allah, the One and Only. Allah, the Eternal, Absolute; He begetteth not, nor is He begotten; And there is none like unto Him',
      frenchText:
          'Dis : "Il est Allah, Unique. Allah, Le Seul à être imploré pour ce que nous désirons. Il n’a jamais engendré, n’a pas été engendré non plus. Et nul n’est égal à Lui"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul huwa Allāhu aḥad, Allāhu aṣ-ṣamad, lam yalid wa-lam yūlad, wa-lam yakun lahu kufuwan aḥad',
      virtue:
          'تَجْمَعِينَ بِهَا شَتَاتَ قَلْبِكِ بَعْدَ يَوْمٍ طَوِيلٍ عَلَى مَعْرِفَةِ اللَّهِ الْأَحَدِ الصَّمَدِ، فَتَنَامُ نَفْسُكِ رَاضِيَةً بِكِفَايَتِهِ لَهَا.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ خُبَيْبٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ لِي رَسُولُ اللَّهِ ﷺ: «قُلْ: {قُلْ هُوَ اللَّهُ أَحَدٌ} وَالْمُعَوِّذَتَيْنِ حِينَ تُمْسِي وَحِينَ تُصْبِحُ ثَلَاثَ مَرَّاتٍ تَكْفِيكَ مِنْ كُلِّ شَيْءٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'اقْرَئِيهَا ثَلَاثًا مَعَ الْمُعَوِّذَتَيْنِ فِي الْمَسَاءِ لِتَكُونَ خِتَامًا مُحَصَّنًا لِيَوْمِكِ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_falaq',
      category: DhikrCategory.evening,
      arabicText:
          'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ الْفَلَقِ، مِن شَرِّ مَا خَلَقَ، وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ، وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ، وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      englishText:
          'Say: I seek refuge with the Lord of the Dawn. From the mischief of created things; From the mischief of Darkness as it overspreads; From the mischief of those who blow on knots; And from the mischief of the envious one as he practises envy',
      frenchText:
          'Dis : "Je cherche protection auprès du Seigneur de l’aube naissante, contre le mal des êtres qu’Il a créés, contre le mal de l’obscurité quand elle s’approfondit, contre le mal de celles qui soufflent [les sorcières] sur les nœuds, et contre le mal de l’envieux quand il envie"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul a‘ūdhu bi-rabbi al-falaq, min sharri mā khalaq, wa-min sharri ghāsiqin idhā waqab, wa-min sharri an-naffāthāti fī al-‘uqad, wa-min sharri ḥāsidin idhā ḥasad',
      virtue: 'حِصْنٌ لَطِيفٌ لَمَسَائِكِ تَسْتَعِيذِينَ فِيهِ مِنْ شَرِّ اللَّيْلِ وَالْحَسَدِ، فَتَتْرُكِينَ الْمَخَاوِفَ خَارِجَ قَلْبِكِ وَتَهْدَأُ أَعْصَابُكِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ خُبَيْبٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ لِي رَسُولُ اللَّهِ ﷺ: «قُلْ: {قُلْ هُوَ اللَّهُ أَحَدٌ} وَالْمُعَوِّذَتَيْنِ حِينَ تُمْسِي وَحِينَ تُصْبِحُ ثَلَاثَ مَرَّاتٍ تَكْفِيكَ مِنْ كُلِّ شَيْءٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'اقْرَئِيهَا ثَلَاثَ مَرَّاتٍ عِنْدَ دُخُولِ الْمَسَاءِ مُسْتَعِيذَةً بِاللَّهِ مِنْ كُلِّ مَكْرُوهٍ يَأْتِي لَيْلًا.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_nas',
      category: DhikrCategory.evening,
      arabicText:
          'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ النَّاسِ، مَلِكِ النَّاسِ، إِلَهِ النَّاسِ، مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ، الَّذِي يُوسْوَسُ فِي صُدُورِ النَّاسِ، مِنَ الْجِنَّةِ وَالنَّاسِ',
      englishText:
          'Say: I seek refuge with the Lord of Mankind, the King of Mankind, the God of Mankind, from the mischief of the Whisperer (of Evil), who withdraws (after his whisper). Who whispers into the hearts of Mankind. Among Jinns and among Men',
      frenchText:
          'Dis : "Je cherche protection auprès du Seigneur des hommes, Le Souverain des hommes, Dieu des hommes, contre le mal du mauvais conseiller, furtif, qui souffle le mal dans les poitrines des hommes, qu’il [le conseiller] soit un djinn, ou un être humain"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul a‘ūdhu bi-rabbi an-nās, maliki an-nās, ilāhi an-nās, min sharri al-waswāsi al-khannās, alladhī yuwaswisu fī ṣudūri an-nās, mina al-jinnati wa-an-nās',
      virtue: 'تُهَدِّئُ سَاعَاتِ الْمَسَاءِ مِنَ التَّفْكِيرِ الْمُرْهِقِ وَالْوَسْوَسَةِ، وَتَسْكُبُ عَلَى صَدْرِكِ طُمَأْنِينَةَ الِالْتِجَاءِ إِلَى مَلِكِ النَّاسِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ خُبَيْبٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ لِي رَسُولُ اللَّهِ ﷺ: «قُلْ: {قُلْ هُوَ اللَّهُ أَحَدٌ} وَالْمُعَوِّذَتَيْنِ حِينَ تُمْسِي وَحِينَ تُصْبِحُ ثَلَاثَ مَرَّاتٍ تَكْفِيكَ مِنْ كُلِّ شَيْءٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'اقْرَئِيهَا ثَلَاثَ مَرَّاتٍ مَسَاءً وَاتْرُكِي كُلَّ وَسْوَسَةٍ وَقَلَقٍ قَبْلَ أَنْ تَدْخُلِي سَاعَاتِ الرَّاحَةِ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_1',
      category: DhikrCategory.evening,
      arabicText:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ، وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ',
      englishText:
          'We have reached the evening and at this very time unto Allah belongs all sovereignty, and all praise is for Allah. None has the right to be worshipped except Allah, alone, without partner, to Him belongs all sovereignty and praise and He is over all things omnipotent. My Lord, I ask You for the good of this night and the good of what follows it and I seek refuge in You from the evil of this night and the evil of what follows it. My Lord, I seek refuge in You from laziness and senility. My Lord, I seek refuge in You from torment in the Fire and torment in the grave',
      frenchText:
          'Nous sommes au soir et la royauté appartient à Allah. Louange à Allah. Il n’y a de divinité qu’Allah, l’Unique sans associé. À Lui la royauté et la louange, et Il est Capable de toute chose. Seigneur ! Je Te demande le bien de cette nuit et le bien de ce qui la suit ; et je me réfugie auprès de Toi contre le mal de cette nuit et le mal de ce qui la suit. Seigneur ! Je me réfugie auprès de Toi contre la paresse et les maux de la vieillesse. Seigneur ! Je me réfugie auprès de Toi contre le châtiment du Feu et le châtiment de la tombe',
      phoneticText: 'Amsaynā wa-amsā al-mulku lillāh, wa-l-ḥamdu lillāh, lā ilāha illā Allāh waḥdahu lā sharīka lah, lahu al-mulku wa-lahu al-ḥamdu, wa-huwa ‘alā kulli shay’in qadīr. Rabbi as’aluka khayra mā fī hādhīhi al-laylati wa-khayra mā ba‘dahā, wa-a‘ūdhu bika min sharri mā fī hādhīhi al-laylati wa-sharri mā ba‘dahā, rabbi a‘ūdhu bika mina al-kasali wa-sū’i al-kibar, rabbi a‘ūdhu bika min ‘adhābin fī an-nāri wa-‘adhābin fī al-qabr',
      virtue:
          'تَطْوِينَ بِهَا صَفْحَةَ النَّهَارِ بِرِضًا وَشُكْرٍ، وَتَسْتَقْبِلِينَ لَيْلَكِ بِطَلَبِ الْخَيْرِ وَالْوِقَايَةِ مِنْ كُلِّ مَا يُقْلِقُكِ وَيُثْقِلُ رُوحَكِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ مَسْعُودٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ نَبِيُّ اللَّهِ ﷺ إِذَا أَمْسَى قَالَ: «أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ... رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا...».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِيهَا عِنْدَ غُرُوبِ الشَّمْسِ وَاسْتَحْضِرِي أَنَّكِ تَطْوِينَ صَفْحَةَ النَّهَارِ بِحَمْدٍ وَتَسْلِيمٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'evening_2',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
      englishText:
          'O Allah, by Your leave we have reached the evening and by Your leave we have reached the morning, by Your leave we live and die and unto You is our return',
      frenchText:
          'Ô Allah ! C’est par Toi que nous sommes au soir et c’est par Toi que nous sommes au matin. C’est par Toi que nous vivons et c’est par Toi que nous mourons, et c’est vers Toi que se fera le retour',
      phoneticText: 'Allāhumma bika amsaynā, wa-bika aṣbaḥnā, wa-bika naḥyā, wa-bika namūtu, wa-ilayka al-maṣīr',
      virtue:
          'وَقْفَةُ سَكِينَةٍ تُذَكِّرُكِ عِنْدَ غُرُوبِ الشَّمْسِ أَنَّ مَصِيرَ كُلِّ شَيْءٍ إِلَى اللَّهِ، فَيَهْدَأُ الْقَلَقُ عَلَى مَا فَاتَ وَمَا هُوَ آتٍ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ النَّبِيُّ ﷺ يُعَلِّمُ أَصْحَابَهُ يَقُولُ: «وَإِذَا أَمْسَى فَلْيَقُلْ: اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ',
      practiceTip:
          'تَوَقَّفِي لَحْظَةً فِي هُدُوءِ الْمَسَاءِ وَاسْتَشْعِرِي انْتِقَالَ النَّهَارِ إِلَى اللَّيْلِ بِلُطْفِ اللَّهِ وَقُدْرَتِهِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'evening_sayyid',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ أَنْتَ رَبِّي لاَ إِلَهَ إِلاَّ أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لاَ يَغْفِرُ الذُّنُوبَ إِلاَّ أَنْتَ',
      englishText:
          'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant, and I abide by Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favor upon me and I acknowledge my sin, so forgive me, for none forgives sins except You',
      frenchText:
          'Ô Allah ! Tu es mon Seigneur, il n’y a de divinité que Toi. C’est Toi qui m’as créé et je suis Ton serviteur. Je suis Ton engagement et Ta promesse autant que je le puis. Je me réfugie auprès de Toi contre le mal de ce que j’ai fait. Je reconnais Tes bienfaits envers moi et je reconnais mon péché. Pardonne-moi donc, car nul ne pardonne les péchés si ce n’est Toi',
      phoneticText: 'Allāhumma anta rabbī lā ilāha illā ant, khalaqtanī wa-anā ‘abduk, wa-anā ‘alā ‘ahdika wa-wa‘dika mā astaṭa‘t, a‘ūdhu bika min sharri mā ṣana‘t, abū’u laka bi-ni‘matika ‘alayy, wa-abū’u bi-dhanbī fa-ghfir lī fa-innahu lā yaghfiru adh-dhunūba illā ant',
      virtue: 'خِتَامٌ رَحِيمٌ لِيَوْمِكِ تَسْتَوْدِعِينَ فِيهِ زَلَّاتِ النَّهَارِ عِنْدَ مَغْفِرَةِ اللَّهِ، لِتُصْبِحِي صَافِيَةَ الْقَلْبِ بِلَا لَوْمٍ وَلَا ثِقَلٍ.',
      sourceText:
          'عَنْ شَدَّادِ بْنِ أَوْسٍ رَضِيَ اللَّهُ عَنْهُ عَنِ النَّبِيِّ ﷺ: «سَيِّدُ الِاسْتِغْفَارِ أَنْ تَقُولَ: اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ... وَمَنْ قَالَهَا مِنَ اللَّيْلِ وَهُوَ مُوقِنٌ بِهَا، فَمَاتَ قَبْلَ أَنْ يُصْبِحَ، فَهُوَ مِنْ أَهْلِ الْجَنَّةِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'قُولِيهَا مَرَّةً فِي الْمَسَاءِ مُوقِنَةً بِهَا، وَسَامِحِي نَفْسَكِ عَلَى عَثَرَاتِ الْيَوْمِ بَعْدَ التَّوْبَةِ الصَّادِقَةِ.',
      practiceIsSunnah: true,
      repetitions: 1,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_testimony',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ',
      englishText:
          "O Allah, I have entered the evening and I call upon You, the bearers of Your Throne, Your angels and all of Your creation to witness that surely You are Allah, there is none worthy of worship but You alone, You have no partners, and that Muhammad is Your slave and Your Messenger",
      frenchText:
          "Ô Allah ! Me voici au soir, je Te prends à témoin, et je prends à témoin les porteurs de Ton Trône, Tes anges et toute Ta création, pour témoigner que Tu es Allah, nulle divinité ne mérite d'être adorée à part Toi, l'Unique sans associé, et que Muhammad est Ton serviteur et Ton Messager",
      phoneticText: 'Allāhumma innī amsaytu ush-hiduka, wa-ush-hidu ḥamalata ‘arshika, wa-malā’ikataka, wa-jamī‘a khalqik, annaka anta Allāhu lā ilāha illā anta waḥdaka lā sharīka lak, wa-anna Muḥammadan ‘abduka wa-rasūluk',
      virtue:
          'تُخْتَمُ بِهَا سَاعَاتُكِ عَلَى أَصْدَقِ شَهَادَةٍ وَأَجَلِّ عَهْدٍ، فَيَطْمَئِنُّ قَلْبُكِ إِلَى ثَبَاتِهِ عَلَى التَّوْحِيدِ حِينَ يَسْكُنُ اللَّيْلُ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ حِينَ يُصْبِحُ أَوْ يُمْسِي: اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ وَأُشْهِدُ حَمَلَةَ عَرْشِكَ... أَعْتَقَهُ اللَّهُ مِنَ النَّارِ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ',
      practiceTip:
          'رَدِّدِيهَا أَرْبَعَ مَرَّاتٍ فِي الْمَسَاءِ بِثَبَاتٍ لِتَكُونَ شَهَادَةً صَادِقَةً تُخْتَمُ بِهَا سَاعَاتُكِ.',
      practiceIsSunnah: true,
      repetitions: 4,
    ),
    Dhikr(
      id: 'evening_shukr',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ مَا أَمْسَى بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
      englishText:
          'O Allah, whatever blessing has been received by me or by any of Your creatures in the evening is from You alone, without partner. To You belongs all praise and to You belongs all thanks',
      frenchText:
          'Ô Allah ! Tout bienfait qui m’arrive à moi ou à l’une de Tes créatures en ce soir provient de Toi seul, sans associé. À Toi la louange et à Toi le remerciement',
      phoneticText: 'Allāhumma mā amsā bī min ni‘matin aw bi-aḥadin min khalqika fa-minka waḥdaka lā sharīka lak, fa-laka al-ḥamdu wa-laka ash-shukr',
      virtue: 'تُعِينُكِ عَلَى إِغْلَاقِ يَوْمِكِ بِالِامْتِنَانِ بَدَلًا مِنَ الشَّكْوَى؛ فَتُرَاجِعِينَ مَا مَرَّ بِكِ بِعَيْنٍ تَرَى فَضْلَ اللَّهِ وَإِحْسَانَهُ فِي كُلِّ حَالٍ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ غَنَّامٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «وَمَنْ قَالَ مِثْلَ ذَلِكَ حِينَ يُمْسِي: اللَّهُمَّ مَا أَمْسَى بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ، فَقَدْ أَدَّى شُكْرَ لَيْلَتِهِ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ',
      practiceTip:
          'تَذَكَّرِي فِي هُدُوءِ الْمَسَاءِ أَجْمَلَ مَا مَرَّ بِكِ الْيَوْمَ ثُمَّ انْطِقِي بِهَا بِقَلْبٍ مُمْتَنٍّ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'evening_hasbi',
      category: DhikrCategory.evening,
      arabicText:
          'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      frenchText:
          'Allah me suffit. Il n’y a de divinité que Lui. C’est en Lui que je place ma confiance et Il est le Seigneur du Trône Immense',
      phoneticText: 'Ḥasbiya Allāhu lā ilāha illā huwa ‘alayhi tawakkaltu wa-huwa rabbu al-arshi al-‘aẓīm',
      englishText:
          'Allah is sufficient for me. None has the right to be worshipped except Him. In Him I put my trust and He is the Lord of the Mighty Throne',
      virtue:
          'تُخَفِّفُ عَنْ ذِهْنِكِ عِبْءَ التَّخْطِيطِ لِلْغَدِ؛ فَمَنْ وَكَّلَتْ أَمْرَهَا إِلَى رَبِّ الْعَرْشِ الْعَظِيمِ اسْتَرَاحَتْ وَهَدَأَ قَلْبُهَا.',
      sourceText:
          'أَثَرٌ عَنْ أَبِي الدَّرْدَاءِ رَضِيَ اللَّهُ عَنْهُ: «مَنْ قَالَ إِذَا أَصْبَحَ وَإِذَا أَمْسَى: حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ، سَبْعَ مَرَّاتٍ، كَفَاهُ اللَّهُ مَا أَهَمَّهُ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ (مَوْقُوفًا)',
      practiceTip:
          'رَدِّدِيهَا سَبْعَ مَرَّاتٍ مَسَاءً، وَأَغْلِقِي مَعَهَا مِلَفَّاتِ التَّفْكِيرِ الْمُؤَجَّلَةِ إِلَى الْغَدِ.',
      practiceIsSunnah: false,
      repetitions: 7,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_aafiyah_2',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ: فِي دِينِي وَدُنْيَايَ وَأَهْلِي، وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي، وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
      frenchText:
          'Ô Allah ! Je Te demande le pardon et le salut dans ma religion, ma vie ici-bas, ma famille et mes biens. Ô Allah ! Cache mes défauts et apaise mes craintes. Ô Allah ! Protège-me par devant, par derrière, sur ma droite, sur ma gauche et au-dessus de moi. Et je me réfugie auprès de Ta grandeur contre le fait d’être englouti par-dessous moi',
      phoneticText: 'Allāhumma innī as’aluka al-‘afwa wa-l-‘āfiyata fī ad-dunyā wa-l-ākhirah, Allāhumma innī as’aluka al-‘afwa wa-l-‘āfiyata fī dīnī wa-dunyāya wa-ahlī wa-mālī, Allāhumma astur ‘awrātī wa-āmin raw‘ātī, Allāhumma iḥfaẓnī min bayni yadayy wa-min khalfī wa-‘an yamīnī wa-‘an shimālī wa-min fawqī, wa-a‘ūdhu bi-caẓamatika an ughtāla min taḥtī',
      englishText:
          'O Allah, I ask You for pardon and well-being in this world and the next. O Allah, I ask You for pardon and well-being in my religion and my worldly affairs, and in my family and my property. O Allah, conceal my faults and soothe my fears. O Allah, guard me from the front and from behind, from my right and from my left, and from above me, and I seek refuge in Your Greatness lest I be swallowed up from beneath me',
      virtue:
          'دُعَاءٌ حَنُونٌ يَسْتَوْدِعُ الْبَيْتَ وَالْأَهْلَ وَالرِّزْقَ سِتْرَ اللَّهِ وَعَافِيَتَهُ، فَتَنْعَمِينَ بِسَكِينَةِ اللَّيْلِ وَلَا يُخِيفُكِ طَارِقٌ.',
      sourceText:
          'عَنِ ابْنِ عُمَرَ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: لَمْ يَكُنْ رَسُولُ اللَّهِ ﷺ يَدَعُ هَؤُلَاءِ الدَّعَوَاتِ حِينَ يُمْسِي وَحِينَ يُصْبِحُ: «اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ...».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَابْنُ مَاجَهْ',
      practiceTip:
          'قُولِيهَا مَسَاءً بِنِيَّةِ الْحِفْظِ وَالسَّتْرِ لَكِ وَلِأُسْرَتِكِ وَبَيْتِكِ طِوَالَ سَاعَاتِ اللَّيْلِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'evening_afiyah',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ. اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ، وَالْفَقْرِ، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَهَ إِلَّا أَنْتَ',
      frenchText:
          'Ô Allah ! Préserve ma santé dans mon corps, mon ouïe et ma vue. Il n’y a de divinité que Toi. Ô Allah ! Je me réfugie auprès de Toi contre la mécréance et la pauvreté, et je me réfugie auprès de Toi contre le châtiment de la tombe. Il n’y a de divinité que Toi',
      phoneticText: 'Allāhumma ‘āfinī fī badanī, Allāhumma ‘āfinī fī sam‘ī, Allāhumma ‘āfinī fī baṣarī, lā ilāha illā ant. Allāhumma innī a‘ūdhu bika mina al-kufri wa-l-faqri, wa-a‘ūdhu bika min ‘adhābi al-qabr, lā ilāha illā ant',
      englishText:
          'O Allah, make me healthy in my body, my hearing and my sight. None has the right to be worshipped except You. O Allah, I seek refuge in You from disbelief and poverty, and I seek refuge in You from the torment of the grave. None has the right to be worshipped except You',
      virtue:
          'شُكْرٌ هَادِئٌ عَلَى جَسَدِكِ الَّذِي خَدَمَكِ طِوَالَ النَّهَارِ، وَدُعَاءٌ صَادِقٌ بِأَنْ يُدِيمَ اللَّهُ عَلَيْكِ الصِّحَّةَ وَالْكِفَايَةَ وَالْأَمَانَ.',
      sourceText:
          'عَنْ عَبْدِ الرَّحْمَنِ بْنِ أَبِي بَكْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّهُ سَمِعَ أَبَاهُ يَدْعُو بِهِنَّ كُلَّ مَسَاءٍ ثَلَاثًا، وَقَالَ: إِنِّي سَمِعْتُ رَسُولَ اللَّهِ ﷺ يَدْعُو بِهِنَّ، فَأَنَا أُحِبُّ أَنْ أَسْتَنَّ بِسُنَّتِهِ.',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ',
      practiceTip:
          'رَدِّدِيهَا ثَلَاثَ مَرَّاتٍ كُلَّ مَسَاءٍ، شَاكِرَةً اللَّهَ عَلَى صِحَّةِ جَسَدِكِ طِوَالَ النَّهَارِ.',
      practiceIsSunnah: true,
      repetitions: 3,
    ),
    Dhikr(
      id: 'evening_bismillah',
      category: DhikrCategory.evening,
      arabicText:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهو السَّمِيعُ الْعَلِيمُ',
      englishText:
          'In the Name of Allah, Who with His Name nothing can cause harm in the earth nor in the heavens, and He is the All-Hearing, the All-Knowing',
      frenchText:
          'Au nom d’Allah, tel qu’en compagnie de Son Nom rien ne peut nuire sur terre ni dans le ciel, et Il est l’Audient, l’Omniscient',
      phoneticText: 'Bismillāhi alladhī lā yaḍurru ma‘a ismihi shay’un fī al-arḍi wa-lā fī as-samā’i wa-huwa as-samī‘u al-‘alīm',
      virtue:
          'غِطَاءٌ مِنَ الْأَمَانِ لِمَسَائِكِ؛ تُوقِنِينَ مَعَهُ أَنَّ اسْمَ اللَّهِ حِصْنٌ مَنِيعٌ لَا يَخْتَرِقُهُ أَذًى، فَتَسْكُنُ رُوحُكِ تَمَامًا.',
      sourceText:
          'عَنْ عُثْمَانَ بْنِ عَفَّانَ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «مَا مِنْ عَبْدٍ يَقُولُ فِي صَبَاحِ كُلِّ يَوْمٍ وَمَسَاءِ كُلِّ لَيْلَةٍ: بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ، ثَلَاثَ مَرَّاتٍ، لَمْ يَضُرَّهُ شَيْءٌ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ وَأَبُو دَاوُدَ',
      practiceTip:
          'قُولِيهَا ثَلَاثَ مَرَّاتٍ عِنْدَ الْمَسَاءِ بِيَقِينٍ يَغْمُرُ قَلْبَكِ بِالْأَمَانِ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_raditu',
      category: DhikrCategory.evening,
      arabicText:
          'رَضِيتُ بِاللَّهِ رَبَّاً، وَبِالْإِسْلَامِ دِيناً، وَبِمُحَمَّدٍ ﷺ نَبِيَّاً',
      englishText:
          'I am pleased with Allah as my Lord, with Islam as my religion and with Muhammad (peace and blessings of Allah be upon him) as my Prophet',
      frenchText:
          'J’ai agréé Allah comme Seigneur, l’Islam comme religion et Muhammad (salut et bénédictions d’Allah sur lui) comme Prophète',
      phoneticText: 'Raḍītu billāhi rabban, wa-bi-l-islāmi dīnan, wa-bi-Muḥammadin ﷺ nabiyyan',
      virtue:
          'تَغْمُرُ مَسَاءَكِ بِشُعُورِ الرِّضَا عَنْ مَسِيرَتِكِ وَقَضَاءِ اللَّهِ فِي يَوْمِكِ، فَيُصْبِحُ النَّوْمُ أَقْرَبَ إِلَى قَلْبٍ هَادِئٍ وَمُطْمَئِنٍّ.',
      sourceText:
          'عَنْ أَبِي سَعِيدٍ الْخُدْرِيِّ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ: رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا، ثَلَاثَ مَرَّاتٍ حِينَ يُصْبِحُ، وَثَلَاثَ مَرَّاتٍ حِينَ يُمْسِي، كَانَ حَقًّا عَلَى اللَّهِ أَنْ يُرْضِيَهُ يَوْمَ الْقِيَامَةِ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ وَأَحْمَدُ',
      practiceTip:
          'رَدِّدِيهَا ثَلَاثَ مَرَّاتٍ مَسَاءً وَتَقَبَّلِي مَا جَرَى فِي يَوْمِكِ بِرِضًا وَسَلَامٍ دَاخِلِيٍّ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_auzu',
      category: DhikrCategory.evening,
      arabicText:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      englishText:
          'I take refuge in Allah’s perfect words from the evil that He has created',
      frenchText:
          'Je cherche protection auprès des paroles parfaites d’Allah contre le mal des êtres qu’Il a créés',
      phoneticText: 'A‘ūdhu bi-kalimāti Allāhi at-tāmmāti min sharri mā khalaq',
      virtue:
          'مَلَاذٌ سَرِيعٌ وَمُؤْثِرٌ عِنْدَ حُلُولِ الظَّلَامِ أَوِ الْإِقَامَةِ فِي مَكَانٍ جَدِيدٍ؛ تَحْتَمِينَ بِكَلِمَاتِ اللَّهِ الْكَامِلَةِ فَيَحُفُّكِ الْأَمَانُ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: جَاءَ رَجُلٌ إِلَى النَّبِيِّ ﷺ فَقَالَ: يَا رَسُولَ اللَّهِ مَا لَقِيتُ مِنْ عَقْرَبٍ لَدَغَتْنِي الْبَارِحَةَ، قَالَ: «أَمَا لَوْ قُلْتَ حِينَ أَمْسَيْتَ: أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ، لَمْ تَضُرَّكَ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِيهَا ثَلَاثًا مَسَاءً وَخُصُوصًا إِذَا نَزَلْتِ مَكَانًا جَدِيدًا أَوْ أَطْفَأْتِ أَنْوَارَ الْبَيْتِ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'evening_ya_hayyu',
      category: DhikrCategory.evening,
      arabicText:
          'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
      frenchText:
          'Ô Vivant ! Ô Celui qui subsiste par Lui-même ! C’est par Ta miséricorde que j’appelle au secours. Améliore ma situation entière et ne me laisse pas à mon propre sort, ne serait-ce que le temps d’un clin d’œil',
      phoneticText: 'Yā Ḥayyu yā Qayyūm bi-raḥmatika astaghīth aṣliḥ lī sha’nī kullahu wa-lā takilnī ilā nafsī ṭarfata ‘ayn',
      englishText:
          'O Ever Living, O Self-Subsisting, by Your mercy I seek help. Amend for me all my affairs and do not leave me to myself even for the blinking of an eye',
      virtue:
          'عِنْدَمَا يُرْهِقُكِ تَعَبُ النَّهَارِ، تُعِيدُكِ هَذِهِ الْكَلِمَاتُ إِلَى حُضْنِ الرَّحْمَةِ الْإِلَهِيَّةِ، لِتُفَوِّضِي إِلَيْهِ مَا لَمْ تَسْتَطِيعِي إِصْلَاحَهُ وَحْدَكِ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ النَّبِيُّ ﷺ لِفَاطِمَةَ رَضِيَ اللَّهُ عَنْهَا: «مَا يَمْنَعُكِ أَنْ تَسْمَعِي مَا أُوصِيكِ بِهِ، أَنْ تَقُولِي إِذَا أَصْبَحْتِ وَإِذَا أَمْسَيْتِ: يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ».',
      sourceRef: 'رَوَاهُ النَّسَائِيُّ وَالْحَاكِمُ',
      practiceTip:
          'إِذَا ثَقُلَ عَلَيْكِ آخِرُ النَّهَارِ، رَدِّدِيهَا ثَلَاثًا مَسَاءً وَسَلِّمِي مَا لَمْ تَسْتَطِيعِي إِتْمَامَهُ لِرَحْمَتِهِ.',
      practiceIsSunnah: false,
      repetitions: 3,
    ),
    Dhikr(
      id: 'evening_abu_bakr',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ، وَأَنْ أَقْتَرِفَ عَلَى نَفْسِي سُوءًا، أَوْ أَجُرَّهُ إِلَى مُسْلِمٍ',
      englishText:
          "O Allah, Knower of the unseen and the seen, Creator of the heavens and the earth, Lord and Sovereign of all things. I bear witness that none has the right to be worshipped except You. I seek refuge in You from the evil of my soul and from the evil and shirk of the devil, and from committing any wrong against myself or bringing it upon another Muslim",
      frenchText:
          "Ô Allah ! Toi qui connais l'Inconnu et le Témoigné, Créateur des cieux et de la terre, Seigneur et Souverain de toute chose. Je témoigne qu'il n'y a de divinité que Toi. Je me réfugie auprès de Toi contre le mal de mon âme, contre le mal de Satan et de son polythéisme, et contre le fait de me faire du mal à moi-même ou d'en faire à un autre musulman",
      phoneticText: 'Allāhumma ‘ālimal-ghaybi wash-shahādah, fāṭira as-samāwāti wa-l-arḍ, rabba kulli shay’in wa-malīkah, ash-hadu an lā ilāha illā ant, a‘ūdhu bika min sharri nafsī, wa-min sharri ash-shayṭāni wa-shirkih, wa-an aqtarifa ‘alā nafsī sū’an, aw ajurrahu ilā muslim',
      virtue:
          'تُصَاحِبُكِ فِي سَاعَاتِ الْمَسَاءِ لِتُنَقِّي نَفْسَكِ مِنْ شَوَائِبِ النَّهَارِ، وَتَسْتَعِيذِينَ مِنْ كُلِّ خَطَرٍ بَاطِنِيٍّ أَوْ ظَاهِرِيٍّ قَبْلَ مَنَامِكِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ أَبَا بَكْرٍ الصِّدِّيقَ رَضِيَ اللَّهُ عَنْهُ قَالَ: يَا رَسُولَ اللَّهِ مُرْنِي بِكَلِمَاتٍ أَقُولُهُنَّ إِذَا أَصْبَحْتُ وَإِذَا أَمْسَيْتُ، فَعَلَّمَهُ هَذَا الدُّعَاءَ وَقَالَ: «قُلْهَا إِذَا أَصْبَحْتَ وَإِذَا أَمْسَيْتَ وَإِذَا أَخَذْتَ مَضْجَعَكَ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ وَأَبُو دَاوُدَ',
      practiceTip:
          'اجْعَلِيهَا مِقْيَاسًا لَطِيفًا قَبْلَ النَّوْمِ: هَلْ أَسَأْتُ لِأَحَدٍ الْيَوْمَ؟ ثُمَّ اسْتَغْفِرِي وَتَسَامَحِي.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'evening_fitra',
      category: DhikrCategory.evening,
      arabicText:
          'أَمْسَيْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ',
      englishText:
          "We have entered the evening upon the natural religion of Islam, the word of sincere devotion, the religion of our Prophet Muhammad (peace and blessings of Allah be upon him), and the faith of our father Ibrahim, a man of pure belief and a Muslim, and he was not of those who worship others besides Allah",
      frenchText:
          "Nous voici au soir, sur la saine nature de l'Islam, sur la parole du dévouement sincère, sur la religion de notre Prophète Muhammad (salut et bénédictions d'Allah sur lui) et sur la confession de notre père Ibrahim, qui était un pur monothéiste, soumis à Allah, et n'était point du nombre des associateurs",
      phoneticText:
          "Amsaynā ‘alā fiṭrati al-islām, wa-‘alā kalimati al-ikhlāṣ, wa-‘alā dīni nabiyyinā Muḥammadin ﷺ, wa-‘alā millati abīnā Ibrāhīma ḥanīfan musliman wa-mā kāna mina al-mushrikīn",
      virtue:
          'تَجْدِيدٌ لَطِيفٌ لِعَهْدِكِ مَعَ اللَّهِ عَلَى الْفِطْرَةِ وَالتَّوْحِيدِ عِنْدَ نِهَايَةِ النَّهَارِ، لِتَبْقَى قِيَمُ الْإِسْلَامِ وَاضِحَةً فِي قَلْبِكِ.',
      sourceText:
          'عَنْ عَبْدِ الرَّحْمَنِ بْنِ أَبْزَى رَضِيَ اللَّهُ عَنْهُ عَنِ النَّبِيِّ ﷺ أَنَّهُ كَانَ يَقُولُ إِذَا أَمْسَى: «أَمْسَيْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ...».',
      sourceRef: 'رَوَاهُ أَحْمَدُ وَالنَّسَائِيُّ',
      practiceTip:
          'قُولِيهَا عِنْدَ الْمَسَاءِ مُسْتَحْضِرَةً ثَبَاتَكِ عَلَى طَرِيقِ الْإِسْلَامِ رَغْمَ ضَجِيجِ الْحَيَاةِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'evening_istighfar_grand',
      category: DhikrCategory.evening,
      arabicText:
          'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيَّ الْقَيُّومَ وَأَتُوبُ إِلَيْهِ',
      englishText:
          "I seek the forgiveness of Allah the Mighty, whom there is none worthy of worship except Him, the Living, the Eternal, and I repent to Him",
      frenchText:
          "Je demande pardon à Allah l'Immense, en dehors duquel il n'y a pas d'autre divinité, le Vivant, Celui qui subsiste par Lui-même, et je me repens à Lui",
      phoneticText: 'Astaghfiru Allāha al-‘aẓīm alladhī lā ilāha illā huwa al-ḥayyu al-qayyūmu wa-atūbu ilayh',
      virtue: 'تَمْسَحُ بِهَا غُبَارَ الْيَوْمِ عَنْ صَحِيفَتِكِ وَقَلْبِكِ، فَتُقْبِلِينَ عَلَى لَيْلَكِ بِأَمَلٍ مُتَجَدِّدٍ وَعَفْوٍ وَاسِعٍ مِنَ الْحَيِّ الْقَيُّومِ.',
      sourceText:
          'عَنْ زَيْدٍ مَوْلَى النَّبِيِّ ﷺ أَنَّهُ سَمِعَ رَسُولَ اللَّهِ ﷺ يَقُولُ: «مَنْ قَالَ: أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ، غُفِرَ لَهُ وَإِنْ كَانَ فَرَّ مِنَ الزَّحْفِ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'رَدِّدِيهَا ثَلَاثَ مَرَّاتٍ مَسَاءً بِنِيَّةِ تَنْقِيَةِ صَحِيفَةِ يَوْمِكِ قَبْلَ أَنْ تَنْقَضِيَ السَّاعَاتُ.',
      practiceIsSunnah: false,
      repetitions: 3,
    ),
    Dhikr(
      id: 'evening_shirk_protection',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أُشْرِكَ بِكَ شَيْئًا أَعْلَمُهُ، وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُهُ',
      frenchText:
          'Ô Allah ! Je cherche protection auprès de Toi contre le fait de T’associer quoi que ce soit alors que je le sais, et je Te demande pardon pour ce que je ne sais pas',
      phoneticText: 'Allāhumma innī a‘ūdhu bika an ushrika bika shay’an a‘lamuh, wa-astaghfiruka limā lā a‘lamuh',
      englishText:
          'O Allah, I seek refuge in You lest I should associate anything with You while I know it, and I seek Your forgiveness for what I do not know',
      virtue: 'مُرَاجَعَةٌ خَفِيَّةٌ لِنِيَّاتِكِ فِي نِهَايَةِ الْيَوْمِ، تَرُدِّينَ بِهَا أَعْمَالَكِ كُلَّهَا لِلَّهِ وَحْدَهُ، وَتُطَهِّرِينَ قَلْبَكِ مِمَّا لَا تَشْعُرِينَ بِهِ.',
      sourceText:
          'عَنْ مَعْقِلِ بْنِ يَسَارٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ عَلَّمَ أَبَا بَكْرٍ هَذَا الدُّعَاءَ وَقَالَ: «إِذَا قُلْتَهُ أَذْهَبَ عَنْكَ صِغَارَ الشِّرْكِ وَكِبَارَهُ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ فِي الْأَدَبِ الْمُفْرَدِ',
      practiceTip:
          'تَأَمَّلِي لَحْظَةً فِي نِيَّاتِكِ الْيَوْمَ، وَاسْأَلِي اللَّهَ أَنْ يَقْبَلَ مَا كَانَ لَهُ وَيَعْفُوَ عَمَّا سِوَاهُ.',
      practiceIsSunnah: false,
      repetitions: 3,
    ),
    Dhikr(
      id: 'evening_hamm_hazan',
      category: DhikrCategory.evening,
      arabicText:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ، وَغَلَبَةِ الرِّجَالِ',
      frenchText:
          'Ô Allah ! Je me protège auprès de Toi contre l’anxiété et la tristesse, l’incapacité et la paresse, l’avarice et la lâcheté, le poids de la dette et la domination des hommes',
      phoneticText: 'Allāhumma innī a‘ūdhu bika mina al-hammi wa-l-ḥazan, wa-l-‘ajzi wa-l-kasal, wa-l-jubni wa-l-bukhl, wa-ḍala‘i ad-dayni wa-ghalabati ar-rijāl',
      englishText:
          'O Allah, I seek refuge in You from anxiety and sorrow, weakness and laziness, miserliness and cowardice, the burden of debts and from being overpowered by men',
      virtue:
          'تُفْرِغِينَ بِهَا مَا تَجَمَّعَ فِي صَدْرِكِ مِنْ هُمُومِ النَّهَارِ، وَتَسْتَقْبِلِينَ لَيْلَكِ بِرُوحٍ أَخَفَّ وَعَزِيمَةٍ مُتَجَدِّدَةٍ لِلْغَدِ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ النَّبِيُّ ﷺ يَقُولُ: «اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ، وَغَلَبَةِ الرِّجَالِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'قُولِيهَا مَسَاءً لِتُفْرِغِي مَا عَلِقَ بِقَلْبِكِ مِنْ تَوَتُّرٍ أَوْ أَسَفٍ قَبْلَ أَنْ يَبْدَأَ وَقْتُ الرَّاحَةِ.',
      practiceIsSunnah: false,
      repetitions: 3,
    ),
    Dhikr(
      id: 'evening_salat_alanabi',
      category: DhikrCategory.evening,
      arabicText: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
      englishText: 'O Allah, send prayers and peace upon our Prophet Muhammad',
      frenchText: 'Ô Allah, prie sur notre Prophète Muhammad',
      phoneticText: 'Allāhumma ṣalli wa-sallim ‘alā nabiyyinā Muḥammad',
      virtue:
          'تُهَدِّئُ خَفَقَانَ الْمَسَاءِ بِذِكْرِ أَحَبِّ الْخَلْقِ ﷺ، فَتُكْثِرِينَ مِنَ السَّلَامِ عَلَيْهِ وَتَجِدِينَ فِي قَلْبِكِ أُنْسًا وَبَرَكَةً.',
      sourceText:
          'عَنْ أَبِي الدَّرْدَاءِ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «مَنْ صَلَّى عَلَيَّ حِينَ يُصْبِحُ عَشْرًا، وَحِينَ يُمْسِي عَشْرًا، أَدْرَكَتْهُ شَفَاعَتِي يَوْمَ الْقِيَامَةِ».',
      sourceRef: 'رَوَاهُ الطَّبَرَانِيُّ',
      practiceTip:
          'صَلِّي عَلَى النَّبِيِّ ﷺ عَشْرَ مَرَّاتٍ فِي هُدُوءِ الْمَسَاءِ، تَجِدِي أُنْسًا وَسَكِينَةً فِي قَلْبِكِ.',
      practiceIsSunnah: true,
      repetitions: 10,
    ),
    Dhikr(
      id: 'evening_tahlil_100',
      category: DhikrCategory.evening,
      arabicText:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      englishText:
          'None has the right to be worshipped except Allah, alone, without partner. To Him belongs all sovereignty and praise and He is over all things omnipotent',
      frenchText:
          'Il n’y a de divinité qu’Allah, l’Unique sans associé. À Lui la royauté et la louange, et Il est Capable de toute chose',
      phoneticText: 'Lā ilāha illā Allāh waḥdahu lā sharīka lah, lahu al-mulku wa-lahu al-ḥamdu, wa-huwa ‘alā kulli shay’in qadīr',
      virtue: 'إِيقَاعٌ هَادِئٌ يُنَهِي يَوْمَكِ بِتَعْظِيمِ اللَّهِ الْقَدِيرِ وَالْمَالِكِ، فَيُجَرِّدُ قَلْبَكِ مِنْ كُلِّ تَعَلُّقٍ دُنْيَوِيٍّ قَبْلَ السُّكُونِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ: لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، فِي يَوْمٍ مِائَةَ مَرَّةٍ، كَانَتْ لَهُ عَدْلَ عَشْرِ رِقَابٍ... وَكَانَتْ لَهُ حِرْزًا مِنَ الشَّيْطَانِ يَوْمَهُ ذَلِكَ حَتَّى يُمْسِيَ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'اقْسِمِيهَا بَيْنَ جَلْسَةِ الْمَسَاءِ وَمَا قَبْلَ النَّوْمِ، وَلَا تَسْتَعْجِلِي فِي نُطْقِهَا.',
      practiceIsSunnah: false,
      repetitions: 10,
    ),
    Dhikr(
      id: 'evening_tasbih_100',
      category: DhikrCategory.evening,
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      englishText: 'Glory is to Allah',
      frenchText: 'Gloire et louange à Allah',
      phoneticText: 'Subḥān Allāhi wa bi-ḥamdih',
      virtue:
          'تَسْبِيحٌ رَقِيقٌ يَمْحُو أَثَرَ الْعَثَرَاتِ الصَّغِيرَةِ، وَيَجْعَلُ آخِرَ مَا يَمُرُّ عَلَى لِسَانِكِ فِي الْمَسَاءِ ثَنَاءً وَحَمْدًا لِلَّهِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، فِي يَوْمٍ مِائَةَ مَرَّةٍ، حُطَّتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'اتَّخِذِيهَا وِرْدًا هَادِئًا مَسَاءً؛ تَنَفَّسِي بِسَكُونٍ وَأَنْتِ تُنَزِّهِينَ اللَّهَ وَتَحْمَدِينَهُ.',
      practiceIsSunnah: false,
      repetitions: 100,
    ),

    // --- أذكار الاستيقاظ ---
    Dhikr(
      id: 'waking_1',
      category: DhikrCategory.wakingUp,
      arabicText:
          'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      englishText:
          'Praise is to Allah who gives us life after He has caused us to die and to Him is the resurrection',
      frenchText:
          'Louange à Allah qui nous a rendu la vie après nous avoir fait mourir, et c\'est vers Lui que se fera le retour',
      phoneticText: 'Al-ḥamdu lillāhi alladhī aḥyānā ba‘da mā amātanā wa-ilayhi an-nushūr',
      virtue:
          'أَجْمَلُ بِدَايَةٍ لِيَوْمِكِ: تَسْتَشْعِرِينَ أَنَّ اسْتِيقَاظَكِ فُرْصَةٌ جَدِيدَةٌ مَنَحَكِ اللَّهُ إِيَّاهَا، فَتَفْتَحِينَ عَيْنَيْكِ عَلَى شُكْرٍ وَنِيَّةٍ طَيِّبَةٍ لِلْعَطَاءِ.',
      sourceText:
          'عَنْ حُذَيْفَةَ بْنِ الْيَمَانِ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ النَّبِيُّ ﷺ إِذَا أَوَى إِلَى فِرَاشِهِ قَالَ: «بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا»، وَإِذَا اسْتَيْقَظَ قَالَ: «الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'قُولِيهَا عِنْدَ أَوَّلِ لَحْظَةٍ تَفْتَحِينَ فِيهَا عَيْنَيْكِ، قَبْلَ أَنْ تَتَصَفَّحِي هَاتِفَكِ أَوْ تَنْشَغِلِي بِشَيْءٍ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'waking_2',
      category: DhikrCategory.wakingUp,
      arabicText:
          'الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي فِي جَسَدِي، وَرَدَّ عَلَيَّ رُوحِي، وَأَذِنَ لِي بِذِكْرِهِ',
      englishText:
          'Praise is to Allah Who has given my body health, and restored my soul to me, and permitted me to remember Him',
      frenchText:
          'Louange à Allah qui m\'a rendu la santé, m\'a restitué mon âme et m\'a permis de L\'évoquer',
      phoneticText: 'Al-ḥamdu lillāhi alladhī ‘āfānī fī jasadī, wa-radda ‘alayya rūḥī, wa-adhina lī bi-dhikrih',
      virtue:
          'تُوقِظُ امْتِنَانَكِ لِثَلَاثِ نِعَمٍ عَظِيمَةٍ: جَسَدٌ مُعَافًى، وَرُوحٌ رُدَّتْ إِلَيْكِ، وَقَلْبٌ مَا زَالَ اللَّهُ يَأْذَنُ لَهُ بِذِكْرِهِ وَقُرْبِهِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ عَنِ النَّبِيِّ ﷺ قَالَ: «إِذَا اسْتَيْقَظَ أَحَدُكُمْ فَلْيَقُلِ: الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي فِي جَسَدِي، وَرَدَّ عَلَيَّ رُوحِي، وَأَذِنَ لِي بِذِكْرِهِ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ',
      practiceTip:
          'اسْتَشْعِرِي وَأَنْتِ تَجْلِسِينَ عَلَى فِرَاشِكِ نِعْمَةَ الصِّحَّةِ وَالْإِذْنِ لِقَلْبِكِ بِذِكْرِ اللَّهِ مِنْ جَدِيدٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),

    // --- أذكار النوم ---
    // --- أذكار النوم ---
    Dhikr(
      id: 'sleep_ikhlas',
      category: DhikrCategory.sleep,
      arabicText:
          'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ\nقُلْ هُوَ اللَّهُ أَحَدٌ، اللَّهُ الصَّمَدُ، لَمْ يَلِدْ وَلَمْ يُولَدْ، وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      englishText:
          'Say: He is Allah, the One and Only. Allah, the Eternal, Absolute; He begetteth not, nor is He begotten; And there is none like unto Him',
      frenchText:
          'Dis : "Il est Allah, Unique. Allah, Le Seul à être imploré pour ce que nous désirons. Il n’a jamais engendré, n’a pas été engendré non plus. Et nul n’est égal à Lui"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul huwa Allāhu aḥad, Allāhu aṣ-ṣamad, lam yalid wa-lam yūlad, wa-lam yakun lahu kufuwan aḥad',
      virtue:
          'سُنَّةٌ حَنُونَةٌ تَمْنَحُكِ إِحْسَاسًا دَافِئًا بِالِاحْتِوَاءِ وَالْحِمَايَةِ؛ تَمْسَحِينَ بِهَا جَسَدَكِ كُلَّهُ فَتَسْتَرْخِينَ تَحْتَ ظِلِّ التَّوْحِيدِ.',
      sourceText:
          'عَنْ عَائِشَةَ رَضِيَ اللَّهُ عَنْهَا أَنَّ النَّبِيَّ ﷺ كَانَ إِذَا أَوَى إِلَى فِرَاشِهِ كُلَّ لَيْلَةٍ جَمَعَ كَفَّيْهِ ثُمَّ نَفَثَ فِيهِمَا فَقَرَأَ فِيهِمَا: {قُلْ هُوَ اللَّهُ أَحَدٌ}، وَ{قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ}، وَ{قُلْ أَعُوذُ بِرَبِّ النَّاسِ}، ثُمَّ يَمْسَحُ بِهِمَا مَا اسْتَطَاعَ مِنْ جَسَدِهِ.',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'اجْمَعِي كَفَّيْكِ، انْفُثِي فِيهِمَا نَفْثًا خَفِيفًا، وَاقْرَئِي السُّوَرَ الثَّلَاثَ، ثُمَّ امْسَحِي رَأْسَكِ وَوَجْهَكِ وَمَا اسْتَطَعْتِ مِنْ جَسَدِكِ (ثَلَاثًا).',
      practiceIsSunnah: true,
      repetitions: 3,
    ),
    Dhikr(
      id: 'sleep_falaq',
      category: DhikrCategory.sleep,
      arabicText:
          'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ الْفَلَقِ، مِن شَرِّ مَا خَلَقَ، وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ، وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ، وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      englishText:
          'Say: I seek refuge with the Lord of the Dawn. From the mischief of created things; From the mischief of Darkness as it overspreads; From the mischief of those who blow on knots; And from the mischief of the envious one as he practises envy',
      frenchText:
          'Dis : "Je cherche protection auprès du Seigneur de l’aube naissante, contre le mal des êtres qu’Il a créés, contre le mal de l’obscurité quand elle s’approfondit, contre le mal de celles qui soufflent [les sorcières] sur les nœuds, et contre le mal de l’envieux quand il envie"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul a‘ūdhu bi-rabbi al-falaq, min sharri mā khalaq, wa-min sharri ghāsiqin idhā waqab, wa-min sharri an-naffāthāti fī al-‘uqad, wa-min sharri ḥāsidin idhā ḥasad',
      virtue: 'تُبْعِدُ عَنْ مَنَامِكِ رَهْبَةَ الظَّلَامِ وَأَفْكَارَ اللَّيْلِ الْمُقْلِقَةِ، وَتَسْتَوْدِعِينَ رَاحَتَكِ عِنْدَ رَبِّ الْفَلَقِ الَّذِي يُبَدِّدُ كُلَّ عَتَمَةٍ.',
      sourceText:
          'عَنْ عَائِشَةَ رَضِيَ اللَّهُ عَنْهَا أَنَّ النَّبِيَّ ﷺ كَانَ إِذَا أَوَى إِلَى فِرَاشِهِ كُلَّ لَيْلَةٍ جَمَعَ كَفَّيْهِ ثُمَّ نَفَثَ فِيهِمَا فَقَرَأَ فِيهِمَا السُّوَرَ الثَّلَاثَ، ثُمَّ يَمْسَحُ بِهِمَا مَا اسْتَطَاعَ مِنْ جَسَدِهِ، يَبْدَأُ بِهِمَا عَلَى رَأْسِهِ وَوَجْهِهِ.',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'تُقْرَأُ مَعَ الْإِخْلَاصِ وَالنَّاسِ مَعَ النَّفْثِ فِي الْكَفَّيْنِ وَمَسْحِ الْجَسَدِ ثَلَاثَ مَرَّاتٍ عِنْدَ أَخْذِ الْمَضْجَعِ.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'sleep_nas',
      category: DhikrCategory.sleep,
      arabicText:
          'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ النَّاسِ، مَلِكِ النَّاسِ، إِلَهِ النَّاسِ، مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ، الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ، مِنَ الْجِنَّةِ وَالنَّاسِ',
      englishText:
          'Say: I seek refuge with the Lord of Mankind, the King of Mankind, the God of Mankind, from the mischief of the Whisperer (of Evil), who withdraws (after his whisper), (the same) who whispers into the hearts of Mankind, among Jinns and among men',
      frenchText:
          'Dis : "Je cherche protection auprès du Seigneur des hommes. Le Souverain des hommes, Dieu des hommes, contre le mal du mauvais conseiller furtif, qui souffle le mal dans les poitrines des hommes, qu’il [le conseiller] soit un djinn, ou un être humain"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul a‘ūdhu bi-rabbi an-nās, maliki an-nās, ilāhi an-nās, min sharri al-waswāsi al-khannās, alladhī yuwaswisu fī ṣudūri an-nās, mina al-jinnati wa-an-nās',
      virtue: 'تُغْلِقُ أَبْوَابَ الْقَلَقِ وَالْوَسَاوِسِ الَّتِي تَتَسَلَّلُ عِنْدَ وِسَادَتِكِ، لِيَكُونَ نَوْمُكِ هَادِئًا وَسَاكِنًا فِي حِرْزِ رَبِّ النَّاسِ.',
      sourceText:
          'عَنْ عَائِشَةَ رَضِيَ اللَّهُ عَنْهَا أَنَّ النَّبِيَّ ﷺ كَانَ إِذَا أَوَى إِلَى فِرَاشِهِ كُلَّ لَيْلَةٍ جَمَعَ كَفَّيْهِ ثُمَّ نَفَثَ فِيهِمَا فَقَرَأَ فِيهِمَا السُّوَرَ الثَّلَاثَ، ثُمَّ يَفْعَلُ ذَلِكَ ثَلَاثَ مَرَّاتٍ.',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'أَتِمِّي بِهَا السُّوَرَ الثَّلَاثَ، وَامْسَحِي بِكَفَّيْكِ بَدَنَكِ ثَلَاثَ مَرَّاتٍ ثُمَّ اسْتَسْلِمِي لِلنَّوْمِ مُطْمَئِنَّةً.',
      practiceIsSunnah: true,
      repetitions: 3,
      isEssential: true,
    ),
    Dhikr(
      id: 'sleep_kursi',
      category: DhikrCategory.sleep,
      arabicText:
          'أَعُوذُ بِاللَّهِ مِنَ الشَّيطَانِ الرَّجِيمِ\nاللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ وَلَا يَئُودُهُ حِفْظُهُمَا وَهو الْعَلِيُّ الْعَظِيمُ',
      englishText:
          'Allah! There is no god but He, the Living, the Self-subsisting, Eternal. No slumber can seize Him nor sleep. His are all things in the heavens and on earth. Who is there can intercede in His presence except as He permitteth? He knoweth what (appeareth to His creatures as) before or after or behind them, nor shall they compass aught of His knowledge except as He willeth. His Throne doth extend over the heavens and the earth, and He feeleth no fatigue in guarding and preserving them for He is the Most High, the Supreme (in glory)',
      frenchText:
          'Allah ! Point de divinité à part Lui, le Vivant, Celui qui subsiste par Lui-même "Al-Qayyûm". Ni somnolence ni sommeil ne Le saisissent. À Lui appartient tout ce qui est dans les cieux et sur la terre. Qui peut intercéder auprès de Lui sans Sa permission ? Il connaît leur passé et leur futur. Et, de Sa science, ils n’embrassent que ce qu’Il veut. Son Trône "Kursî" déborde les cieux et la terre, dont la garde ne Lui coûte aucune peine. Et Il est le Très Haut, l’Immense',
      phoneticText: 'Allāhu lā ilāha illā huwa al-ḥayyu al-qayyūm, lā ta’khudhuhu sinatun wa-lā nawm, lahu mā fī as-samāwāti wa-mā fī al-arḍ, man dhā alladhī yashfa‘u ‘indahu illā bi-idhnih, ya‘lamu mā bayna aydīhim wa-mā khalfahum, wa-lā yuḥīṭūna bi-shay’in min ‘ilmihi illā bi-mā shā’, wasi‘a kursiyyuhu as-samāwāti wa-l-arḍ, wa-lā ya’ūduhu ḥifẓuhumā wa-huwa al-‘aliyyu al-‘aẓīm',
      virtue:
          'حَارِسٌ رَبَّانِيٌّ لِسَاعَاتِ نَوْمِكِ كُلِّهَا؛ تَتْرُكِينَ عَقْلَكِ لِلرَّاحَةِ وَقَلْبَكِ لِلسَّلَامِ وَأَنْتِ مُوقِنَةٌ أَنَّ اللَّهَ يَتَوَلَّى حِفْظَكِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ قَالَ: «إِذَا أَوَيْتَ إِلَى فِرَاشِكَ فَاقْرَأْ آيَةَ الْكُرْسِيِّ، فَإِنَّكَ لَنْ يَزَالَ عَلَيْكَ مِنَ اللَّهِ حَافِظٌ، وَلَا يَقْرَبُكَ شَيْطَانٌ حَتَّى تُصْبِحَ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'اقْرَئِيهَا بَعْدَ أَنْ تَأْوِيَ إِلَى فِرَاشِكِ مُبَاشَرَةً، وَدَعِي حِفْظَ اللَّهِ يَحُفُّ لَيْلَكِ كُلَّهُ.',
      practiceIsSunnah: true,
      repetitions: 1,
      isEssential: true,
    ),
    Dhikr(
      id: 'sleep_aslamtu',
      category: DhikrCategory.sleep,
      arabicText:
          'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ، وَفَوَّضْتُ أَمْرِي إِلَيْكَ، وَوَجَّهْتُ وَجْهِي إِلَيْكَ، وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ، رَغْبَةً وَرَهْبَةً إِلَيْكَ، لَا مَلْجَأَ وَلَا مَنْجَا مِنْكَ إِلَّا إِلَيْكَ، آمَنْتُ بِكِتَابِكَ الَّذِي أَنْزَلْتَ، وَبِنَبِيِّكَ الَّذِي أَرْسَلْتَ',
      englishText:
          'O Allah, I submit myself to You, entrust my affairs to You, turn my face to You, and lay myself down in reliance upon You, out of hope and fear of You. There is no refuge or escape from You except to You. I believe in Your Book which You have revealed and in Your Prophet whom You have sent',
      frenchText:
          'Ô Allah ! Je Te soumets mon âme, je Te confie mes affaires, je tourne mon visage vers Toi et je m’appuie sur Toi, par désir pour Toi et par crainte de Toi. Il n’y a de refuge ni de salut contre Toi qu’en Toi-même. Je crois au Livre que Tu as descendu et au Prophète que Tu as envoyé',
      phoneticText: 'Allāhumma aslamtu nafsī ilayk, wa-fawwaḍtu amrī ilayk, wa-wajjahtu wajhī ilayk, wa-alja’tu ẓahrī ilayk, raghbatan wa-rahbatan ilayk, lā malja’a wa-lā manjā minka illā ilayk, āmantu bi-kitābika alladhī anzalt, wa-bi-nabiyyika alladhī arsalt',
      virtue: 'ذُرْوَةُ التَّسْلِيمِ وَالسَّكِينَةِ قَبْلَ إِغْمَاضِ عَيْنَيْكِ؛ تُسَلِّمِينَ نَفْسَكِ وَأَمْرَكِ لِلَّهِ بِرَغْبَةٍ وَرَهْبَةٍ، فَتَنَامِينَ كَطِفْلَةٍ فِي كَنَفِ الْأَمَانِ.',
      sourceText:
          'عَنِ الْبَرَاءِ بْنِ عَازِبٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ قَالَ: «إِذَا أَتَيْتَ مَضْجَعَكَ فَتَوَضَّأْ وُضُوءَكَ لِلصَّلَاةِ، ثُمَّ اضْطَجِعْ عَلَى شِقِّكَ الْأَيْمَنِ وَقُلِ: اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ... فَإِنْ مِتَّ مِتَّ عَلَى الْفِطْرَةِ، وَاجْعَلْهُنَّ آخِرَ مَا تَقُولُ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'تَوَضَّئِي وُضُوءَكِ لِلصَّلَاةِ، اضْطَجِعِي عَلَى شِقِّكِ الْأَيْمَنِ، وَاجْعَلِيهَا آخِرَ كَلَامِكِ قَبْلَ النَّوْمِ.',
      practiceIsSunnah: true,
      repetitions: 1,
      isEssential: true,
    ),
    Dhikr(
      id: 'sleep_1',
      category: DhikrCategory.sleep,
      arabicText:
          'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ',
      englishText:
          'In Your name my Lord, I lie down and in Your name I rise. If You should take my soul then have mercy upon it, and if You should return my soul then protect it in the manner You do for Your righteous servants',
      frenchText:
          'C’est en Ton nom, Seigneur, que je pose mon côté et c’est en Ton nom que je me relève. Si Tu reprends mon âme, fais-lui miséricorde ; et si Tu me la rends, protège-la comme Tu protèges Tes serviteurs vertueux',
      phoneticText: 'Bismika rabbī waḍa‘tu janbī, wa-bika arfa‘uh, fa-in amsakta nafsī fa-rḥam-hā, wa-in arsaltahā fa-ḥfaẓ-hā bi-mā taḥfaẓu bihi ‘ibādaka aṣ-ṣāliḥīn',
      virtue:
          'تُذَكِّرُكِ بِأَنَّ النَّوْمَ نِعْمَةٌ وَوَدِيعَةٌ بِيَدِ اللَّهِ؛ تَضَعِينَ جَنْبَكِ بِاسْمِهِ، سَائِلَةً الرَّحْمَةَ إِنْ قَبَضَكِ وَالْحِفْظَ إِنْ أَصْبَحْتِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ قَالَ: «إِذَا أَوَى أَحَدُكُمْ إِلَى فِرَاشِهِ فَلْيَنْفُضْ فِرَاشَهُ بِدَاخِلَةِ إِزَارِهِ... فَإِذَا اضْطَجَعَ فَلْيَقُلْ: بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'انْفُضِي فِرَاشَكِ بِطَرَفِ ثَوْبِكِ ثَلَاثًا قَبْلَ الِاضْطِجَاعِ، ثُمَّ قُولِيهَا وَأَنْتِ تَضَعِينَ جَنْبَكِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'sleep_baqarah',
      category: DhikrCategory.sleep,
      arabicText: '''أَعُوذُ بِاللَّهِ مِنَ الشَّيطَانِ الرَّجِيمِ
آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِّن رُّسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ. لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِن نَّسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِن قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنتَ مَوْلَانَا فَانصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ''',
      englishText:
          'The Messenger has believed in what was revealed to him from his Lord, and [so have] the believers. All of them have believed in Allah and His angels and His books and His messengers... Allah does not charge a soul except with that which is within its capacity. It will have [the consequence of] what [good] it has gained, and it will bear [the consequence of] what [evil] it has earned. "Our Lord, do not impose blame upon us if we have forgotten or erred. Our Lord, and lay not upon us a burden like that which You laid upon those before us. Our Lord, and burden us not with that which we have no ability to bear. And pardon us; and forgive us; and have mercy upon us. You are our protector, so give us victory over the disbelieving people."',
      frenchText:
          'Le Messager a cru en ce qui lui a été descendu de son Seigneur, et aussi les croyants : tous ont cru en Allah, en Ses Anges, à Ses Livres et en Ses Messagers... Allah n’impose à aucune âme une charge supérieure à sa capacité. Elle sera récompensée du bien qu’elle aura fait, et punie du mal qu’elle aura fait. "Seigneur, ne nous châtie pas s’il nous arrive d’oublier ou de commettre une erreur. Seigneur ! Ne nous charge pas d’un fardeau lourd comme Tu as chargé ceux qui vécurent avant nous. Seigneur ! Ne nous impose pas ce que nous ne pouvons supporter, efface nos fautes, pardonne-nous et fais-nous miséricorde. Tu es notre Maître, accorde-nous donc la victoire sur les peuples infidèles"',
      phoneticText: 'Āmana ar-rasūlu bi-mā unzila ilayhi min rabbihi wa-l-mu’minūn. Kullun āmana billāhi wa-malā’ikatihi wa-kutubihi wa-rusulih, lā nufarriqu bayna aḥadin min rusulih, wa-qālū sami‘nā wa-aṭa‘nā, ghufrānaka rabbanā wa-ilayka al-maṣīr. Lā yukallifu Allāhu nafsan illā wus‘ahā, lahā mā kasabat wa-‘alayhā mā aktasabat. Rabbanā lā tu’ākhidhnā in nasīnā aw akhṭa’nā, rabbanā wa-lā taḥmil ‘alaynā iṣran kamā ḥamaltahu ‘alā alladhīna min qablinā, rabbanā wa-lā tuḥammilnā mā lā ṭāqata lanā bih, wa-fu ‘annā wa-ghfir lanā wa-rḥamnā, anta mawlānā fa-nṣurnā ‘alā al-qawmi al-kāfirīn',
      virtue: 'آيَتَانِ تَجْمَعَانِ لَكِ كُلَّ مَا تَحْتَاجِينَهُ لَيْلَتَكِ: طُمَأْنِينَةُ الْإِيمَانِ، وَالْغُفْرَانُ، وَالتَّيْسِيرُ، وَالرَّحْمَةُ؛ وَتَكْفِيَانِكِ مِنَ الشُّرُورِ بِإِذْنِ اللَّهِ.',
      sourceText:
          'عَنْ أَبِي مَسْعُودٍ الْبَدْرِيِّ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ النَّبِيُّ ﷺ: «الْآيَتَانِ مِنْ آخِرِ سُورَةِ الْبَقَرَةِ مَنْ قَرَأَهُمَا فِي لَيْلَةٍ كَفَتَاهُ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'اقْرَئِي الْآيَتَيْنِ الْأَخِيرَتَيْنِ مِنْ سُورَةِ الْبَقَرَةِ قَبْلَ النَّوْمِ؛ وَيَكْفِي قِرَاءَتُهُمَا مَرَّةً وَاحِدَةً فِي اللَّيْلَةِ.',
      practiceIsSunnah: true,
      repetitions: 1,
      isEssential: true,
    ),
    Dhikr(
      id: 'sleep_qini',
      category: DhikrCategory.sleep,
      arabicText: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
      englishText:
          'O Allah, save me from Your punishment the Day You resurrect Your slaves',
      frenchText:
          'Ô Allah ! Préserve-moi de Ton châtiment le jour où Tu ressusciteras Tes serviteurs',
      phoneticText: 'Allāhumma qinī ‘adhābaka yawma tab‘athu ‘ibādak',
      virtue:
          'مَشْهَدٌ نَبَوِيٌّ رَقِيقٌ يُرَبِّي قَلْبَكِ عَلَى الْخَشْيَةِ الْهَادِئَةِ وَالرَّجَاءِ قَبْلَ النَّوْمِ، وَأَنْتِ تَتَمَثَّلِينَ وَضْعَ يَدِهِ الشَّرِيفَةِ ﷺ تَحْتَ خَدِّهِ.',
      sourceText:
          'عَنْ حُذَيْفَةَ بْنِ الْيَمَانِ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ النَّبِيُّ ﷺ إِذَا أَرَادَ أَنْ يَرْقُدَ وَضَعَ يَدَهُ الْيُمْنَى تَحْتَ خَدِّهِ ثُمَّ يَقُولُ: «اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'اضْطَجِعِي عَلَى شِقِّكِ الْأَيْمَنِ، وَضَعِي يَدَكِ الْيُمْنَى تَحْتَ خَدِّكِ، وَرَدِّدِيهَا ثَلَاثَ مَرَّاتٍ بِخُشُوعٍ.',
      practiceIsSunnah: true,
      repetitions: 3,
    ),
    Dhikr(
      id: 'sleep_tasbih_subhanallah',
      category: DhikrCategory.sleep,
      arabicText: 'سُبْحَانَ اللَّهِ',
      englishText: 'Glory is to Allah',
      frenchText: 'Gloire à Allah',
      phoneticText: 'Subḥān Allāh',
      virtue: 'وَصِيَّةٌ نَبَوِيَّةٌ لِكُلِّ أُمٍّ وَمُجْتَهِدَةٍ أَرْهَقَتْهَا أَعْبَاءُ الْيَوْمِ؛ تُسَبِّحِينَ اللَّهَ فَتُسْقِطِينَ التَّعَبَ وَتَسْتَمِدِّينَ قُوَّةً هَادِئَةً لِلْغَدِ.',
      sourceText:
          'عَنْ عَلِيٍّ رَضِيَ اللَّهُ عَنْهُ أَنَّ فَاطِمَةَ شَكَتْ مَا تَلْقَى مِنَ الرَّحَى، فَأَتَاهُمَا النَّبِيُّ ﷺ وَقَدْ أَخَذَا مَضَاجِعَهُمَا فَقَالَ: «أَلَا أُعَلِّمُكُمَا خَيْرًا مِمَّا سَأَلْتُمَا؟ إِذَا أَخَذْتُمَا مَضَاجِعَكُمَا تُكَبِّرَا أَرْبَعًا وَثَلَاثِينَ، وَتُسَبِّحَا ثَلَاثًا وَثَلَاثِينَ، وَتَحْمَدَا ثَلَاثًا وَثَلَاثِينَ، فَهَذَا خَيْرٌ لَكُمَا مِنْ خَادِمٍ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'سَبِّحِي ثَلَاثًا وَثَلَاثِينَ عَلَى أَنَامِلِكِ بَعْدَ الِاسْتِلْقَاءِ، وَقْتَ تَسْتَرْخِي يَدَاكِ مِنْ تَعَبِ الْيَوْمِ.',
      practiceIsSunnah: true,
      repetitions: 33,
    ),
    Dhikr(
      id: 'sleep_tasbih_alhamdulillah',
      category: DhikrCategory.sleep,
      arabicText: 'الْحَمْدُ لِلَّهِ',
      englishText: 'Praise is to Allah',
      frenchText: 'Louange à Allah',
      phoneticText: 'Al-ḥamdu lillāh',
      virtue: 'تُحَوِّلُ إِرْهَاقَ يَوْمِكِ إِلَى امْتِنَانٍ وَرِضًا؛ فَتَحْمَدِينَ اللَّهَ عَلَى مَا أَنْجَزْتِهِ وَمَا لَمْ تُنْجِزِيهِ، فَيَنَامُ قَلْبُكِ مَجْبُورَ الْخَاطِرِ.',
      sourceText:
          'عَنْ عَلِيٍّ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ أَوْصَاهُ وَفَاطِمَةَ رَضِيَ اللَّهُ عَنْهَا بِالتَّسْبِيحِ وَالتَّحْمِيدِ وَالتَّكْبِيرِ عِنْدَ النَّوْمِ وَقَالَ: «فَهَذَا خَيْرٌ لَكُمَا مِنْ خَادِمٍ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'أَتْبِعِي التَّسْبِيحَ بِالْحَمْدِ ثَلَاثًا وَثَلَاثِينَ، مُسْتَحْضِرَةً أَنَّ مَا أَنْجَزْتِهِ الْيَوْمَ بِفَضْلِ اللَّهِ وَحْدَهُ.',
      practiceIsSunnah: true,
      repetitions: 33,
    ),
    Dhikr(
      id: 'sleep_tasbih_allahuakbar',
      category: DhikrCategory.sleep,
      arabicText: 'اللَّهُ أَكْبَرُ',
      englishText: 'Allah is the Greatest',
      frenchText: 'Allah est le plus Grand',
      phoneticText: 'Allāhu akbar',
      virtue: 'تُذَكِّرُكِ قَبْلَ نَوْمِكِ أَنَّ اللَّهَ أَكْبَرُ مِنْ مَسْؤُولِيَّاتِكِ وَتَخَوُّفَاتِكِ وَمَشَاقِّ الْغَدِ، فَتُغَادِرُ الضُّغُوطُ ذِهْنَكِ وَتَمْلَؤُهُ الرَّاحَةُ.',
      sourceText:
          'عَنْ عَلِيٍّ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ أَوْصَاهُ وَفَاطِمَةَ رَضِيَ اللَّهُ عَنْهَا عِنْدَ النَّوْمِ أَنْ يُكَبِّرَا أَرْبَعًا وَثَلَاثِينَ، وَيُسَبِّحَا ثَلَاثًا وَثَلَاثِينَ، وَيَحْمَدَا ثَلَاثًا وَثَلَاثِينَ.',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'اخْتِمِي بِالتَّكْبِيرِ أَرْبَعًا وَثَلَاثِينَ قَبْلَ أَنْ يَغْلِبَكِ النُّعَاسُ، فَتَكْبُرَ ثِقَتُكِ وَيَصْغُرَ تَعَبُكِ.',
      practiceIsSunnah: true,
      repetitions: 34,
    ),
    Dhikr(
      id: 'sleep_kafirun',
      category: DhikrCategory.sleep,
      arabicText:
          '''بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ\nقُلْ يَا أَيُّهَا الْكَافِرُونَ، لَا أَعْبُدُ مَا تَعْبُدُونَ، وَلَا أَنتُمْ عَابِدُونَ مَا أَعْبُدُ، وَلَا أَنَا عَابِدٌ مَّا عَبَدتُّمْ، وَلَا أَنتُمْ عَابِدُونَ مَا أَعْبُدُ، لَكُمْ دِينُكُمْ وَلِيَ دِينِ''',
      englishText:
          'Say, "O disbelievers, I do not worship what you worship. Nor are you worshippers of what I worship. Nor will I be a worshipper of what you worship. Nor will you be worshippers of what I worship. For you is your religion, and for me is my religion."',
      frenchText:
          'Dis : "Ô vous les infidèles ! Je n’adore pas ce que vous adorez. Et vous n’êtes pas adorateurs de ce que j’adore. Et je ne suis pas adorateur de ce que vous avez adoré. Et vous n’êtes pas adorateurs de ce que j’adore. À vous votre religion, et à moi ma religion"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul yā ayyuhā al-kāfirūn, lā a‘budu mā ta‘budūn, wa-lā antum ‘ābidūna mā a‘bud, wa-lā anā ‘ābidun mā ‘abadtum, wa-lā antum ‘ābidūna mā a‘bud, lakum dīnukum wa-liya dīn',
      virtue: 'تُعْلِنُ فِيهَا صَفَاءَ عَقِيدَتِكِ وَتَمَيُّزَ قَلْبِكِ بِالْحَقِّ قَبْلَ النَّوْمِ، فَتُسْدِلِينَ السِّتَارَ عَلَى يَوْمِكِ بِتَوْحِيدٍ خَالِصٍ وَنَقِيٍّ.',
      sourceText:
          'عَنْ فَرْوَةَ بْنِ نَوْفَلٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ قَالَ لَهُ: «اقْرَأْ {قُلْ يَا أَيُّهَا الْكَافِرُونَ} ثُمَّ نَمْ عَلَى خَاتِمَتِهَا، فَإِنَّهَا بَرَاءَةٌ مِنَ الشِّرْكِ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'اقْرَئِيهَا فِي آخِرِ أَذْكَارِ نَوْمِكِ ثُمَّ نَامِي عَلَى خَاتِمَتِهَا دُونَ كَلَامٍ بَعْدَهَا.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // --- أذكار بعد الصلاة ---
    Dhikr(
      id: 'prayer_1',
      category: DhikrCategory.afterPrayer,
      arabicText: 'أَسْتَغْفِرُ اللهَ',
      englishText: 'I ask Allah for forgiveness',
      frenchText: 'Je demande pardon à Allah',
      phoneticText: 'Astaghfiru Allāh',
      virtue: 'يُعَلِّمُكِ التَّوَاضُعَ بَعْدَ الطَّاعَةِ؛ فَتَسْتَغْفِرِينَ ثَلَاثًا عِنْدَ انْتِهَاءِ الصَّلَاةِ جَبْرًا لِأَيِّ سَهْوٍ أَوْ تَشَتُّتٍ، وَلَا تَغْتَرِّينَ بِعَمَلِكِ.',
      sourceText:
          'عَنْ ثَوْبَانَ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ رَسُولُ اللَّهِ ﷺ إِذَا انْصَرَفَ مِنْ صَلَاتِهِ اسْتَغْفَرَ ثَلَاثًا، وَقَالَ: «اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِي «أَسْتَغْفِرُ اللَّهَ» ثَلَاثًا مُبَاشَرَةً بَعْدَ التَّسْلِيمِ مِنْ كُلِّ صَلَاةٍ مَكْتُوبَةٍ.',
      practiceIsSunnah: true,
      repetitions: 3,
    ),
    Dhikr(
      id: 'prayer_2',
      category: DhikrCategory.afterPrayer,
      arabicText:
          'اللَّهُمَّ أَنْتَ السَّلامُ وَمِنْكَ السَّلامُ، تَبَارَكْتَ يَا ذَا الْجَلالِ وَالإِكْرَامِ',
      englishText:
          'O Allah, You are Peace and from You comes peace. Blessed are You, O Owner of Majesty and Honor',
      frenchText:
          'Ô Allah ! Tu es la Paix et la paix vient de Toi. Béni sois-Tu, ô Détenteur de la Majesté et de la Générosité',
      phoneticText: 'Allāhumma anta as-salām wa-minka as-salām, tabārakta yā dhā al-jalāli wa-l-ikrām',
      virtue: 'يَغْمُرُكِ بِالْإِحْسَانِ وَالْأَمَانِ؛ فَأَنْتِ تَنْهَضِينَ مِنْ سَجَّادَتِكِ مُسْتَمِدَّةً السَّلَامَ مِنْ مَصْدَرِهِ الْأَوَّلِ، لِيَصْحَبَكِ فِي بَقِيَّةِ وَقْتِكِ.',
      sourceText:
          'عَنْ ثَوْبَانَ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ رَسُولُ اللَّهِ ﷺ إِذَا انْصَرَفَ مِنْ صَلَاتِهِ اسْتَغْفَرَ ثَلَاثًا، وَقَالَ: «اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِيهَا مُبَاشَرَةً بَعْدَ الِاسْتِغْفَارِ الثَّلَاثِ وَاسْتَمِدِّي السَّلَامَ لِقَلْبِكِ قَبْلَ الِانْصِرَافِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'prayer_3',
      category: DhikrCategory.afterPrayer,
      arabicText:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ',
      englishText:
          'None has the right to be worshipped but Allah alone, Who has no partner, His is the dominion and His is the praise, and He is Able to do all things. O Allah, none can prevent what You have granted, nor can anyone grant what You have prevented, and no wealth or majesty can benefit anyone, as from You is all wealth and majesty',
      frenchText:
          'Il n’y a de divinité qu’Allah, l’Unique sans associé. À Lui la royauté et la louange, et Il est Capable de toute chose. Ô Allah, nul ne peut retenir ce que Tu as donné et nul ne peut donner ce que Tu as retenu. La fortune des fortunés ne leur est d’aucune utilité auprès de Toi',
      phoneticText: 'Lā ilāha illā Allāh waḥdahu lā sharīka lah, lahu al-mulku wa-lahu al-ḥamdu, wa-huwa ‘alā kulli shay’in qadīr, Allāhumma lā māni‘a limā a‘ṭayt, wa-lā mu‘ṭiya limā mana‘t, wa-lā yanfa‘u dhā al-jaddi minka al-jadd',
      virtue:
          'يُحَرِّرُ قَلْبَكِ مِنَ الْخَوْفِ مِنَ النَّاسِ وَمِنْ شُعُورِ الْحِرْمَانِ؛ فَمَا كَتَبَهُ اللَّهُ لَكِ لَنْ يَمْنَعَهُ أَحَدٌ، وَمَا صَرَفَهُ فَلِحِكْمَةٍ وَرَحْمَةٍ.',
      sourceText:
          'عَنِ الْمُغِيرَةِ بْنِ شُعْبَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ كَانَ يَقُولُ فِي دُبُرِ كُلِّ صَلَاةٍ مَكْتُوبَةٍ: «لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ... اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'تَأَمَّلِي مَعْنَى «لَا مَانِعَ لِمَا أَعْطَيْتَ» عِنْدَ قِرَاءَتِهَا، فَتَنْزِلَ سَكِينَةُ الرِّضَا عَلَى أُمْنِيَاتِكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'prayer_tasbih_subhanallah',
      category: DhikrCategory.afterPrayer,
      arabicText: 'سُبْحَانَ اللهِ',
      englishText: 'Glory is to Allah',
      frenchText: 'Gloire à Allah',
      phoneticText: 'Subḥān Allāh',
      virtue:
          'دَقَائِقُ هَادِئَةٌ بَعْدَ التَّسْلِيمِ تُجَدِّدُ تَنَزُّهَ اللَّهِ فِي قَلْبِكِ وَتُطَهِّرُ أَفْكَارَكِ، قَبْلَ أَنْ تَعُودِي إِلَى إِيقَاعِ الْحَيَاةِ وَمَشَاغِلِهَا.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ عَنْ رَسُولِ اللَّهِ ﷺ قَالَ: «مَنْ سَبَّحَ اللَّهَ فِي دُبُرِ كُلِّ صَلَاةٍ ثَلَاثًا وَثَلَاثِينَ، وَحَمِدَ اللَّهَ ثَلَاثًا وَثَلَاثِينَ، وَكَبَّرَ اللَّهَ ثَلَاثًا وَثَلَاثِينَ... وَقَالَ تَمَامَ الْمِائَةِ: لَا إِلَهَ إِلَّا اللَّهُ... غُفِرَتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'سَبِّحِي ثَلَاثًا وَثَلَاثِينَ بِأَنَامِلِ يَدِكِ الْيُمْنَى عَقِبَ كُلِّ فَرِيضَةٍ دُونَ عَجَلَةٍ.',
      practiceIsSunnah: true,
      repetitions: 33,
    ),
    Dhikr(
      id: 'prayer_tasbih_alhamdulillah',
      category: DhikrCategory.afterPrayer,
      arabicText: 'الْحَمْدُ للهِ',
      englishText: 'Praise is to Allah',
      frenchText: 'Louange à Allah',
      phoneticText: 'Al-ḥamdu lillāh',
      virtue:
          'تُعَوِّدُ قَلْبَكِ خَمْسَ مَرَّاتٍ يَوْمِيًّا عَلَى تَذَوُّقِ النِّعَمِ وَالثَّنَاءِ عَلَى اللَّهِ، فَيَتَلَاشَى التَّذَمُّرُ وَيَحِلُّ مَحَلَّهُ الرِّضَا.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ عَنْ رَسُولِ اللَّهِ ﷺ قَالَ: «مَنْ سَبَّحَ اللَّهَ فِي دُبُرِ كُلِّ صَلَاةٍ ثَلَاثًا وَثَلَاثِينَ، وَحَمِدَ اللَّهَ ثَلَاثًا وَثَلَاثِينَ، وَكَبَّرَ اللَّهَ ثَلَاثًا وَثَلَاثِينَ... غُفِرَتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'احْمَدِي اللَّهَ ثَلَاثًا وَثَلَاثِينَ وَاسْتَشْعِرِي بِقَلْبِكِ امْتِنَانَكِ لِتَوْفِيقِهِ لَكِ إِلَى هَذِهِ الصَّلَاةِ.',
      practiceIsSunnah: true,
      repetitions: 33,
    ),
    Dhikr(
      id: 'prayer_tasbih_allahuakbar',
      category: DhikrCategory.afterPrayer,
      arabicText: 'اللهُ أَكْبَرُ',
      englishText: 'Allah is the Greatest',
      frenchText: 'Allah est le plus Grand',
      phoneticText: 'Allāhu akbar',
      virtue:
          'تُصَغِّرُ فِي عَيْنَيْكِ مَا كُنْتِ تَحْسَبِينَهُ عَظِيمًا مِنَ الْقَلَقِ وَالضُّغُوطِ؛ فَاللَّهُ أَكْبَرُ مِنْ كُلِّ عَقَبَةٍ تَنْتَظِرُكِ بَعْدَ الصَّلَاةِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ عَنْ رَسُولِ اللَّهِ ﷺ قَالَ: «مَنْ سَبَّحَ اللَّهَ فِي دُبُرِ كُلِّ صَلَاةٍ ثَلَاثًا وَثَلَاثِينَ، وَحَمِدَ اللَّهَ ثَلَاثًا وَثَلَاثِينَ، وَكَبَّرَ اللَّهَ ثَلَاثًا وَثَلَاثِينَ... غُفِرَتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'كَبِّرِي ثَلَاثًا وَثَلَاثِينَ، وَاجْعَلِي كُلَّ تَكْبِيرَةٍ تُبْعِدُ عَنْ قَلْبِكِ هَمًّا مِنْ هُمُومِ الْيَوْمِ.',
      practiceIsSunnah: true,
      repetitions: 33,
    ),
    Dhikr(
      id: 'prayer_tamam',
      category: DhikrCategory.afterPrayer,
      arabicText:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      englishText:
          'None has the right to be worshipped but Allah alone, Who has no partner, His is the dominion and His is the praise, and He is Able to do all things',
      frenchText:
          'Il n’y a de divinité qu’Allah, l’Unique sans associé. À Lui la royauté et la louange, et Il est Capable de toute chose',
      phoneticText: 'Lā ilāha illā Allāh waḥdahu lā sharīka lah, lahu al-mulku wa-lahu al-ḥamdu, wa-huwa ‘alā kulli shay’in qadīr',
      virtue:
          'خِتَامٌ مَهِيبٌ لِلْمِائَةِ يُلَخِّصُ الصَّلَاةَ كُلَّهَا فِي كَلِمَةٍ وَاحِدَةٍ: التَّوْحِيدُ الْخَالِصُ؛ تَقُومِينَ بِهِ وَقَدْ خَفَّ قَلْبُكِ وَتَجَدَّدَتْ صَحِيفَتُكِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ عَنْ رَسُولِ اللَّهِ ﷺ قَالَ: «فَتِلْكَ تِسْعَةٌ وَتِسْعُونَ، وَقَالَ تَمَامَ الْمِائَةِ: لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، غُفِرَتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'اخْتِمِي بِهَا تَمَامَ الْمِائَةِ بَعْدَ التَّسْبِيحِ وَالتَّحْمِيدِ وَالتَّكْبِيرِ دُبُرَ كُلِّ صَلَاةٍ مَكْتُوبَةٍ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'prayer_tahlil_fajr_maghrib',
      category: DhikrCategory.afterPrayer,
      arabicText:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، يُحْيِي وَيُمِيتُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      englishText:
          'None has the right to be worshipped but Allah alone, Who has no partner, His is the dominion and His is the praise. He gives life and causes death, and He is Able to do all things',
      frenchText:
          'Il n’y a de divinité qu’Allah, l’Unique sans associé. À Lui la royauté et la louange. Il donne la vie et donne la mort, et Il est Capable de toute chose',
      phoneticText: 'Lā ilāha illā Allāh waḥdahu lā sharīka lah, lahu al-mulku wa-lahu al-ḥamdu, yuḥyī wa-yumīt, wa-huwa ‘alā kulli shay’in qadīr',
      virtue:
          'حِفْظٌ عَظِيمٌ لِلْيَوْمِ كُلِّهِ بَعْدَ الْفَجْرِ وَلِلَّيْلَةِ كُلِّهَا بَعْدَ الْمَغْرِبِ؛ لَحَظَاتٌ قَلِيلَةٌ قَبْلَ الْكَلَامِ تُحِيطُكِ بِالْحَرَسِ الرَّبَّانِيِّ.',
      sourceText:
          'عَنْ أَبِي ذَرٍّ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ فِي دُبُرِ صَلَاةِ الْفَجْرِ، وَهُوَ ثَانٍ رِجْلَيْهِ، قَبْلَ أَنْ يَتَكَلَّمَ: لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، يُحْيِي وَيُمِيتُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، عَشْرَ مَرَّاتٍ... كَانَ يَوْمُهُ ذَلِكَ كُلُّهُ فِي حِرْزٍ مِنْ كُلِّ مَكْرُوهٍ، وَحَرَسٍ مِنَ الشَّيْطَانِ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ',
      practiceTip:
          'رَدِّدِيهَا عَشْرَ مَرَّاتٍ بَعْدَ الْفَجْرِ وَالْمَغْرِبِ وَأَنْتِ جَالِسَةٌ فِي مُصَلَّاكِ قَبْلَ أَنْ تَتَكَلَّمِي.',
      practiceIsSunnah: true,
      repetitions: 10,
    ),
    Dhikr(
      id: 'prayer_kursi',
      category: DhikrCategory.afterPrayer,
      arabicText:
          'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ وَلَا يَئُودُهُ حِفْظُهُمَا وَهو الْعَلِيُّ الْعَظِيمُ',
      englishText:
          'Allah! There is no god but He, the Living, the Self-subsisting, Eternal. No slumber can seize Him nor sleep. His are all things in the heavens and on earth. Who is there can intercede in His presence except as He permitteth? He knoweth what (appeareth to His creatures as) before or after or behind them, nor shall they compass aught of His knowledge except as He willeth. His Throne doth extend over the heavens and the earth, and He feeleth no fatigue in guarding and preserving them for He is the Most High, the Supreme (in glory)',
      frenchText:
          'Allah ! Point de divinité à part Lui, le Vivant, Celui qui subsiste par Lui-même "Al-Qayyûm". Ni somnolence ni sommeil ne Le saisissent. À Lui appartient tout ce qui est dans les cieux et sur la terre. Qui peut intercéder auprès de Lui sans Sa permission ? Il connaît leur passé et leur futur. Et, de Sa science, ils n’embrassent que ce qu’Il veut. Son Trône "Kursî" déborde les cieux et la terre, dont la garde ne Lui coûte aucune peine. Et Il est le Très Haut, l’Immense',
      phoneticText: 'Allāhu lā ilāha illā huwa al-ḥayyu al-qayyūm, lā ta’khudhuhu sinatun wa-lā nawm, lahu mā fī as-samāwāti wa-mā fī al-arḍ, man dhā alladhī yashfa‘u ‘indahu illā bi-idhnih, ya‘lamu mā bayna aydīhim wa-mā khalfahum, wa-lā yuḥīṭūna bi-shay’in min ‘ilmihi illā bi-mā shā’, wasi‘a kursiyyuhu as-samāwāti wa-l-arḍ, wa-lā ya’ūduhu ḥifẓuhumā wa-huwa al-‘aliyyu al-‘aẓīm',
      virtue:
          'صِلَةٌ مُتَكَرِّرَةٌ بِأَعْظَمِ آيَةٍ فِي الْقُرْآنِ خَمْسَ مَرَّاتٍ فِي الْيَوْمِ، تَحْفَظُ عَلَيْكِ نُورَ الصَّلَاةِ وَبُشْرَى الْجَنَّةِ فِي قَلْبِكِ.',
      sourceText:
          'عَنْ أَبِي أُمَامَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «مَنْ قَرَأَ آيَةَ الْكُرْسِيِّ دُبُرَ كُلِّ صَلَاةٍ مَكْتُوبَةٍ لَمْ يَمْنَعْهُ مِنْ دُخُولِ الْجَنَّةِ إِلَّا أَنْ يَمُوتَ».',
      sourceRef: 'رَوَاهُ النَّسَائِيُّ فِي السُّنَنِ الْكُبْرَى',
      practiceTip:
          'اقْرَئِيهَا دُبُرَ كُلِّ صَلَاةٍ مَكْتُوبَةٍ؛ وَلَوِ انْشَغَلْتِ بَعْدَ السَّلَامِ فَأَتِمِّيهَا حِينَ تَتَذَكَّرِينَ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'prayer_ikhlas',
      category: DhikrCategory.afterPrayer,
      arabicText:
          'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ\nقُلْ هُوَ اللَّهُ أَحَدٌ، اللَّهُ الصَّمَدُ، لَمْ يَلِدْ وَلَمْ يُولَدْ، وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      englishText:
          'Say: He is Allah, the One and Only. Allah, the Eternal, Absolute; He begetteth not, nor is He begotten; And there is none like unto Him',
      frenchText:
          'Dis : "Il est Allah, Unique. Allah, Le Seul à être imploré pour ce que nous désirons. Il n’a jamais engendré, n’a pas été engendré non plus. Et nul n’est égal à Lui"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul huwa Allāhu aḥad, Allāhu aṣ-ṣamad, lam yalid wa-lam yūlad, wa-lam yakun lahu kufuwan aḥad',
      virtue:
          'تُثَبِّتُ فِي صَدْرِكِ مَعْنَى التَّوْحِيدِ بَعْدَ كُلِّ فَرِيضَةٍ (مَرَّةً، وَثَلَاثًا بَعْدَ الْفَجْرِ وَالْمَغْرِبِ)، لِتَبْقَى صِلَتُكِ بِاللَّهِ نَقِيَّةً صَافِيَةً.',
      sourceText:
          'عَنْ عُقْبَةَ بْنِ عَامِرٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: «أَمَرَنِي رَسُولُ اللَّهِ ﷺ أَنْ أَقْرَأَ بِالْمُعَوِّذَاتِ دُبُرَ كُلِّ صَلَاةٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالنَّسَائِيُّ',
      practiceTip:
          'اقْرَئِيهَا مَرَّةً بَعْدَ الظُّهْرِ وَالْعَصْرِ وَالْعِشَاءِ، وَثَلَاثًا بَعْدَ صَلَاةِ الْفَجْرِ وَالْمَغْرِبِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'prayer_falaq',
      category: DhikrCategory.afterPrayer,
      arabicText:
          'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ الْفَلَقِ، مِن شَرِّ مَا خَلَقَ، وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ، وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ، وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      englishText:
          'Say: I seek refuge with the Lord of the Dawn. From the mischief of created things; From the mischief of Darkness as it overspreads; From the mischief of those who blow on knots; And from the mischief of the envious one as he practises envy',
      frenchText:
          'Dis : "Je cherche protection auprès du Seigneur de l’aube naissante, contre le mal des êtres qu’Il a créés, contre le mal de l’obscurité quand elle s’approfondit, contre le mal de celles qui soufflent [les sorcières] sur les nœuds, et contre le mal de l’envieux quand il envie"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul a‘ūdhu bi-rabbi al-falaq, min sharri mā khalaq, wa-min sharri ghāsiqin idhā waqab, wa-min sharri an-naffāthāti fī al-‘uqad, wa-min sharri ḥāsidin idhā ḥasad',
      virtue:
          'تَمُدُّ بِكِ طَاقَةَ الصَّلَاةِ إِلَى حِمَايَةٍ مُتَجَدِّدَةٍ مِنْ كُلِّ شَرٍّ وَحَسَدٍ، فَتَمْضِينَ بَعْدَ سَجَّادَتِكِ مُطْمَئِنَّةً وَقَوِيَّةً.',
      sourceText:
          'عَنْ عُقْبَةَ بْنِ عَامِرٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: «أَمَرَنِي رَسُولُ اللَّهِ ﷺ أَنْ أَقْرَأَ بِالْمُعَوِّذَاتِ دُبُرَ كُلِّ صَلَاةٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالنَّسَائِيُّ',
      practiceTip:
          'اقْرَئِيهَا دُبُرَ كُلِّ فَرِيضَةٍ (مَرَّةً، وَثَلَاثًا بَعْدَ الْفَجْرِ وَالْمَغْرِبِ) اسْتِمْرَارًا لِسَكِينَةِ الصَّلَاةِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'prayer_nas',
      category: DhikrCategory.afterPrayer,
      arabicText:
          'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ النَّاسِ، مَلِكِ النَّاسِ، إِلَهِ النَّاسِ، مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ، الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ، مِنَ الْجِنَّةِ وَالنَّاسِ',
      englishText:
          'Say: I seek refuge with the Lord of Mankind, the King of Mankind, the God of Mankind, from the mischief of the Whisperer (of Evil), who withdraws (after his whisper), (the same) who whispers into the hearts of Mankind, among Jinns and among men',
      frenchText:
          'Dis : "Je cherche protection auprès du Seigneur des hommes. Le Souverain des hommes, Dieu des hommes, contre le mal du mauvais conseiller furtif, qui souffle le mal dans les poitrines des hommes, qu’il [le conseiller] soit un djinn, ou un être humain"',
      phoneticText: 'Bismi-llāhi ar-raḥmāni ar-raḥīm. Qul a‘ūdhu bi-rabbi an-nās, maliki an-nās, ilāhi an-nās, min sharri al-waswāsi al-khannās, alladhī yuwaswisu fī ṣudūri an-nās, mina al-jinnati wa-an-nās',
      virtue:
          'تَحْمِي سَكِينَةَ الصَّلَاةِ الَّتِي وَجَدْتِهَا مِنْ تَشْتِيتِ الْوَسَاوِسِ، لِيَدُومَ حُضُورُ قَلْبِكِ وَصَفَاؤُهُ حَتَّى الصَّلَاةِ التَّالِيَةِ.',
      sourceText:
          'عَنْ عُقْبَةَ بْنِ عَامِرٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: «أَمَرَنِي رَسُولُ اللَّهِ ﷺ أَنْ أَقْرَأَ بِالْمُعَوِّذَاتِ دُبُرَ كُلِّ صَلَاةٍ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالنَّسَائِيُّ',
      practiceTip:
          'اخْتِمِي بِهَا أَذْكَارَ مَا بَعْدَ الصَّلَاةِ (مَرَّةً، وَثَلَاثًا بَعْدَ الْفَجْرِ وَالْمَغْرِبِ) بِقَلْبٍ حَاضِرٍ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // --- مشاعري (Emotional Support) ---
    // Sadness (حزينة)
    Dhikr(
      id: 'feel_sad_1',
      sourceText:
          'عَنْ أُمِّ سَلَمَةَ رَضِيَ اللَّهُ عَنْهَا قَالَتْ: سَمِعْتُ رَسُولَ اللَّهِ ﷺ يَقُولُ: «مَا مِنْ مُسْلِمٍ تُصِيبُهُ مُصِيبَةٌ فَيَقُولُ مَا أَمَرَهُ اللَّهُ: {إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ}، اللَّهُمَّ أْجُرْنِي فِي مُصِيبَتِي وَأَخْلِفْ لِي خَيْرًا مِنْهَا، إِلَّا أَخْلَفَ اللَّهُ لَهُ خَيْرًا مِنْهَا».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِيهَا عِنْدَ أَوَّلِ صَدْمَةٍ أَوْ خَسَارَةٍ، وَلَوْ مَعَ دُمُوعِكِ؛ فَقَبُولُ الْبِدَايَةِ يَفْتَحُ بَابَ الْعِوَضِ.',
      practiceIsSunnah: true,
      category: DhikrCategory.feelings,
      emotionTag: 'sad',
      arabicText:
          'إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ، اللَّهُمَّ أْجُرْنِي فِي مُصِيبَتِي، وَأَخْلِفْ لِي خَيْرًا مِنْهَا',
      englishText:
          'We belong to Allah and to Him we shall return. O Allah, reward me for my affliction and give me something better than it in exchange',
      frenchText:
          'Nous sommes à Allah et nous reviendrons à Lui. Ô Allah, récompense-moi dans mon malheur et remplace-le moi par quelque chose de meilleur',
      phoneticText: 'Innā lillāhi wa-innā ilayhi rāji‘ūn, Allāhumma’-jurnī fī muṣībatī, wa-akhlif lī khayran minhā',
      virtue: 'بَلْسَمٌ صَادِقٌ لِلْفَقْدِ وَالْخَيْبَةِ؛ تُقِرِّينَ بِأَنَّنَا مِلْكٌ لِلَّهِ وَرَاجِعُونَ إِلَيْهِ، ثُمَّ تَنْتَظِرِينَ عِوَضَهُ الْكَرِيمَ الَّذِي يُنْسِي مَرَارَةَ الْأَلَمِ.',
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_sad_2',
      category: DhikrCategory.feelings,
      emotionTag: 'sad',
      arabicText:
          'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
      englishText:
          'There is no god but You, glory be to You, I have indeed been among the wrongdoers',
      frenchText:
          'Il n’y a pas d’autre divinité que Toi, Gloire à Toi, j’ai été du nombre des injustes',
      phoneticText: 'Lā ilāha illā anta subḥānaka innī kuntu mina aẓ-ẓālimīn',
      virtue:
          'حِينَ تَضِيقُ بِكِ الْأَرْضُ وَتَعْجِزُ الْكَلِمَاتُ، يَجْمَعُ هَذَا الدُّعَاءُ بَيْنَ التَّوْحِيدِ وَالتَّنْزِيهِ وَالتَّوَاضُعِ؛ فَيَفْتَحُ لَكِ بَابَ الْفَرَجِ كَمَا فَتَحَهُ لِيُونُسَ عَلَيْهِ السَّلَامُ فِي أَعْمَقِ الظُّلُمَاتِ.',
      sourceText:
          'عَنْ سَعْدِ بْنِ أَبِي وَقَّاصٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «دَعْوَةُ ذِي النُّونِ إِذْ دَعَا وَهُوَ فِي بَطْنِ الْحُوتِ: {لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ}، فَإِنَّهُ لَمْ يَدْعُ بِهَا رَجُلٌ مُسْلِمٌ فِي شَيْءٍ قَطُّ إِلَّا اسْتَجَابَ اللَّهُ لَهُ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ وَأَحْمَدُ',
      practiceTip:
          'تَوَقَّفِي لَحْظَةً وَقُولِيهَا بِتَمَهُّلٍ قَبْلَ أَنْ تَبْدَئِي بِشَكْوَى أَلَمِكِ لِأَحَدٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_sad_3',
      category: DhikrCategory.feelings,
      emotionTag: 'sad',
      arabicText:
          'اللَّهُمَّ رَحْمَتَكَ أَرْجُو فَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ، وَأَصْلِحْ لِي شَأْنِي كُلَّهُ لَا إِلَهَ إِلَّا أَنْتَ',
      englishText:
          'O Allah, I hope for Your mercy, so do not leave me to myself even for the blinking of an eye, and amend all my affairs for me, there is no god but You',
      frenchText:
          'Ô Allah ! C’est Ta miséricorde que j’espère. Ne me laisse donc pas à mon propre sort, ne serait-ce que le temps d’un clin d’œil. Améliore ma situation entière. Il n’y a de divinité que Toi',
      phoneticText: 'Allāhumma raḥmataka arjū falā takilnī ilā nafsī ṭarfata ‘ayn, wa-aṣliḥ lī sha’nī kullahu lā ilāha illā ant',
      virtue:
          'تُذَكِّرُكِ بِأَنَّكِ لَسْتِ مُطَالَبَةً بِحَمْلِ الْعَالَمِ كُلِّهِ وَحْدَكِ؛ تَتَوَكَّلِينَ عَلَى رَحْمَةِ اللَّهِ الَّتِي تَسَعُ ضَعْفَكِ وَتُصْلِحُ مَا تَعَقَّدَ مِنْ أَمْرِكِ.',
      sourceText:
          'عَنْ أَبِي بَكْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «دَعَوَاتُ الْمَكْرُوبِ: اللَّهُمَّ رَحْمَتَكَ أَرْجُو، فَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ، وَأَصْلِحْ لِي شَأْنِي كُلَّهُ، لَا إِلَهَ إِلَّا أَنْتَ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَأَحْمَدُ',
      practiceTip:
          'ضَعِي يَدَكِ عَلَى قَلْبِكِ وَتَوَقَّفِي عَنِ التَّخْطِيطِ لِلْحَلِّ لِدَقِيقَةٍ، ثُمَّ قُولِيهَا بِصَوْتٍ هَادِئٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_sad_4',
      category: DhikrCategory.feelings,
      emotionTag: 'sad',
      arabicText:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
      englishText:
          'O Allah, I seek refuge in You from anxiety and sorrow, weakness and laziness, miserliness and cowardice, the burden of debts and from being overpowered by men',
      frenchText:
          'Ô Allah ! Je me protège auprès de Toi contre l’anxiété et la tristesse, l’incapacité et la paresse, l’avarice et la lâcheté, le poids de la dette et la domination des hommes',
      phoneticText: 'Allāhumma innī a‘ūdhu bika mina al-hammi wa-l-ḥazan, wa-l-‘ajzi wa-l-kasal, wa-l-jubni wa-l-bukhl, wa-ḍala‘i ad-dayni wa-ghalabati ar-rijāl',
      virtue:
          'تَفْصِلُ لَكِ الْحُزْنَ الَّذِي يُثْقِلُ الرُّوحَ عَنْ قُدْرَتِكِ عَلَى الْمَسِيرِ؛ تَسْتَعِيذِينَ بِاللَّهِ مِمَّا يَشُلُّ قَلْبَكِ لِتَخْرُجِي مِنَ الْعَجْزِ إِلَى الرَّجَاءِ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ النَّبِيُّ ﷺ يَقُولُ: «اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ، وَغَلَبَةِ الرِّجَالِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'قُولِيهَا حِينَ يَثْقُلُ صَدْرُكِ بِحُزْنٍ لَا تَعْرِفِينَ سَبَبَهُ، ثُمَّ غَيِّرِي جِلْسَتَكِ أَوْ تَوَضَّئِي.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_sad_5',
      category: DhikrCategory.feelings,
      emotionTag: 'sad',
      arabicText: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
      englishText:
          'Allah is sufficient for us, and He is the best Disposer of affairs',
      frenchText: 'Allah nous suffit, quel excellent Protecteur !',
      phoneticText: 'Ḥasbunā Allāhu wa-ni‘ma al-wakīl',
      virtue:
          'تَمْنَحُ قَلْبَكِ شَجَاعَةً هَادِئَةً عِنْدَمَا تَشْعُرِينَ بِالْوَحْدَةِ أَوِ الْخُذْلَانِ؛ فَيَكْفِيكِ أَنَّ الْوَكِيلَ الْأَعْظَمَ مَعَكِ وَلَنْ يُضَيِّعَكِ.',
      sourceText:
          'عَنِ ابْنِ عَبَّاسٍ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: «{حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ} قَالَهَا إِبْرَاهِيمُ عَلَيْهِ السَّلَامُ حِينَ أُلْقِيَ فِي النَّارِ، وَقَالَهَا مُحَمَّدٌ ﷺ حِينَ قَالُوا: {إِنَّ النَّاسَ قَدْ جَمَعُوا لَكُمْ فَاخْشَوْهُمْ فَزَادَهُمْ إِيمَانًا وَقَالُوا حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ}».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ (آلُ عِمْرَانَ: 173)',
      practiceTip:
          'رَدِّدِيهَا كُلَّمَا أَحْسَسْتِ أَنَّكِ وَحِيدَةٌ أَمَامَ ظَرْفٍ صَعْبٍ، وَاسْتَحْضِرِي مَعِيَّةَ اللَّهِ لَكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_sad_6',
      category: DhikrCategory.feelings,
      emotionTag: 'sad',
      arabicText: 'إِنَّمَا أَشْكُو بَثِّي وَحُزْنِي إِلَى اللَّهِ',
      englishText:
          'I only complain of my suffering and my grief to Allah',
      frenchText:
          'Je ne me plains qu’à Allah de mon déchirement et de mon chagrin',
      phoneticText: 'Innamā ashkū baththī wa-ḥuznī ilā Allāh',
      virtue:
          'تُعَلِّمُكِ أَنَّ أَصْدَقَ مَكَانٍ تَضَعِينَ فِيهِ حُزْنَكِ الْعَمِيقَ هُوَ بَيْنَ يَدَيِ اللَّهِ؛ فَمَا اشْتَكَتْ رُوحٌ إِلَيْهِ إِلَّا وَسَعَتْهَا رَحْمَتُهُ وَهَانَ عَلَيْهَا ثِقَلُ الْأَلَمِ.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى عَلَى لِسَانِ يَعْقُوبَ عَلَيْهِ السَّلَامُ فِي شِدَّةِ الْحُزْنِ: {قَالَ إِنَّمَا أَشْكُو بَثِّي وَحُزْنِي إِلَى اللَّهِ وَأَعْلَمُ مِنَ اللَّهِ مَا لَا تَعْلَمُونَ}.',
      sourceRef: 'سُورَةُ يُوسُفَ: 86',
      practiceTip:
          'ابْسُطِي حُزْنَكِ لِلَّهِ بِدَعْوَةٍ صَادِقَةٍ فِي خَلْوَةٍ، وَثِقِي أَنَّهُ يَسْمَعُ وَيَعْلَمُ مَا لَا تَعْلَمِينَ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_sad_7',
      category: DhikrCategory.feelings,
      emotionTag: 'sad',
      arabicText: 'رَبِّ إِنِّي مَغْلُوبٌ فَانْتَصِرْ',
      englishText: 'My Lord, indeed I am overpowered, so help',
      frenchText: 'Seigneur ! Je suis vaincu, fais donc triompher ma cause',
      phoneticText: 'Rabbi innī maghlūbun fa-ntaṣir',
      virtue:
          'دَعْوَةٌ وَجِيزَةٌ عِنْدَمَا تَعْجِزُ الْحِيلَةُ وَيَبْلُغُ الصَّبْرُ مَبْلَغَهُ؛ فَتَصْدُقِينَ مَعَ رَبِّكِ بِضَعْفِكِ، فَيَأْتِي عَوْنُهُ وَفَرَجُهُ أَعْظَمَ مِمَّا تَتَوَقَّعِينَ.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى عَنْ نُوحٍ عَلَيْهِ السَّلَامُ: {فَدَعَا رَبَّهُ أَنِّي مَغْلُوبٌ فَانْتَصِرْ * فَفَتَحْنَا أَبْوَابَ السَّمَاءِ بِمَاءٍ مُنْهَمِرٍ}.',
      sourceRef: 'سُورَةُ الْقَمَرِ: 10',
      practiceTip:
          'قُولِيهَا بِقَلْبٍ صَادِقٍ حِينَ يَتَجَاوَزُ الْأَمْرُ طَاقَتَكِ؛ فَالِافْتِقَارُ إِلَى اللَّهِ بِدَايَةُ النُّصْرَةِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_sad_8',
      category: DhikrCategory.feelings,
      emotionTag: 'sad',
      arabicText:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ جَهْدِ الْبَلَاءِ، وَدَرَكِ الشَّقَاءِ، وَسُوءِ الْقَضَاءِ، وَشَمَاتَةِ الْأَعْدَاءِ',
      englishText:
          'O Allah, I seek refuge in You from the hardship of trial, from being overtaken by misery, from an evil decree, and from the gloating of enemies',
      frenchText:
          'Ô Allah ! Je cherche protection auprès de Toi contre la rigueur de l’épreuve, l’abîme du malheur, le mauvais décret et la joie maligne des ennemis',
      phoneticText:
          'Allāhumma innī a‘ūdhu bika min jahdi al-balā’, wa-daraki ash-shaqā’, wa-sū’i al-qaḍā’, wa-shamātati al-a‘dā’',
      virtue:
          'تَحْمِي قَلْبَكِ فِي أَوْقَاتِ الِابْتِلَاءِ مِنْ كُلِّ مَا يَكْسِرُ الْعَزِيمَةَ أَوْ يُطِيلُ الْأَلَمَ، وَتُحَصِّنُكِ بِالْعَافِيَةِ وَاللُّطْفِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: «كَانَ رَسُولُ اللَّهِ ﷺ يَتَعَوَّذُ مِنْ جَهْدِ الْبَلَاءِ، وَدَرَكِ الشَّقَاءِ، وَسُوءِ الْقَضَاءِ، وَشَمَاتَةِ الْأَعْدَاءِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'رَدِّدِيهَا كُلَّمَا خَشِيتِ تَتَابُعَ الشَّدَائِدِ، وَاسْأَلِي اللَّهَ لُطْفَهُ فِي الْقَضَاءِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // Anxiety (قلقة)
    Dhikr(
      id: 'feel_anxious_1',
      category: DhikrCategory.feelings,
      emotionTag: 'anxious',
      arabicText:
          'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
      englishText:
          'O Ever Living, O Self-Subsisting, by Your mercy I seek help. Amend for me all my affairs and do not leave me to myself even for the blinking of an eye',
      frenchText:
          'Ô Vivant ! Ô Celui qui subsiste par Lui-même ! C’est par Ta miséricorde que j’appelle au secours. Améliore ma situation entière et ne me laisse pas à mon propre sort, ne serait-ce que le temps d’un clin d’œil',
      phoneticText: 'Yā Ḥayyu yā Qayyūm bi-raḥmatika astaghīth aṣliḥ lī sha’nī kullahu wa-lā takilnī ilā nafsī ṭarfata ‘ayn',
      virtue:
          'لَحْظَةُ اسْتِسْلَامٍ رَقِيقَةٌ عِنْدَ ارْتِفَاعِ الْقَلَقِ؛ تُسَلِّمِينَ لِلَّهِ كُلَّ مَا يُشَتِّتُ بَالَكِ، وَتَسْأَلِينَهُ أَنْ يَرْأَفَ بِكِ وَيُدَبِّرَ شَأْنَكِ بِلُطْفِهِ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ أَوْصَى ابْنَتَهُ فَاطِمَةَ رَضِيَ اللَّهُ عَنْهَا أَنْ تَقُولَ صَبَاحًا وَمَسَاءً: «يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ».',
      sourceRef: 'رَوَاهُ النَّسَائِيُّ وَالْحَاكِمُ',
      practiceTip:
          'اسْتَحْضِرِي أَنَّكِ تَسْتَغِيثِينَ بِالْحَيِّ الْقَيُّومِ، وَأَطْلِقِي نَفَسًا هَادِئًا مَعَ كُلِّ جُمْلَةٍ فِيهَا.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_anxious_2',
      category: DhikrCategory.feelings,
      emotionTag: 'anxious',
      arabicText:
          'اللَّهُمَّ إِنِّي عَبْدُكَ، وَابْنُ عَبْدِكَ، وَابْنُ أَمَتِكَ، نَاصِيَتِي بِيَدِكَ، مَاضٍ فِيَّ حُكمُكَ، عَدْلٌ فِيَّ قَضَاؤُكَ، أَسْأَلُكَ بِكُلِّ اسْمٍ هُوَ لَكَ سَمَّيْتَ بِهِ نَفْسَكَ، أَوْ أَنْزَلْتَهُ فِي كِتَابِكَ، أَوْ عَلَّمْتَهُ أَحَدًا مِنْ خَلْقِكَ، أَوِ اسْتَأْثَرْتَ بِهِ فِي عِلْمِ الْغَيْبِ عِنْدَكَ، أَنْ تَجْعَلَ الْقُرْآنَ رَبِيعَ قَلْبِي، وَنُورَ صَدْرِي، وَجَلَاءَ حُزْنِي، وَذَهَابَ هَمِّي',
      englishText:
          'O Allah, I am Your slave, the son of Your slave, the son of Your maidservant; my forelock is in Your hand, Your command over me is forever executed and Your decree over me is just. I ask You by every name belonging to You which You have named Yourself with, or revealed in Your Book, or taught to any of Your creation, or You have preserved in the knowledge of the unseen with You, that You make the Quran the spring of my heart and the light of my chest, the banisher of my sadness and the reliever of my distress',
      frenchText:
          'Ô Allah ! Je suis Ton serviteur, fils de Ton serviteur, fils de Ta servante. Mon toupet est dans Ta main, Ton jugement s’accomplit sur moi, Ton décret sur moi est juste. Je Te demande par chacun de Tes noms par lesquels Tu T’es nommé, ou que Tu as révélé dans Ton Livre, ou que Tu as enseigné à l’une de Tes créatures, ou que Tu as gardé secret dans la science de l’invisible auprès de Toi, de faire du Coran le printemps de mon cœur, la lumière de ma poitrine, la dissipation de ma tristesse et la fin de mes soucis',
      phoneticText: 'Allāhumma innī ‘abduk, wa-ibnu ‘abdik, wa-ibnu amatik, nāṣiyatī bi-yadik, māḍin fiyya ḥukmuk, ‘adlun fiyya qaḍā’uk, as’aluka bi-kulli ismin huwa lak sammayta bihi nafsak, aw anzaltahu fī kitābik, aw ‘allamtahu aḥadan min khalqik, aw ista’tharta bihi fī ‘ilmi al-ghaybi ‘indak, an taj‘ala al-qur’āna rabī‘a qalbī, wa-nūra ṣadrī, wa-jalā’a ḥuznī, wa-dhahāba hammī',
      virtue:
          'تُذَكِّرُكِ بِرَحْمَةِ قَضَاءِ اللَّهِ وَعَدْلِهِ فِيكِ، وَتَسْأَلِينَ الْقُرْآنَ أَنْ يَكُونَ رَبِيعَ قَلْبِكِ؛ فَيَتَحَوَّلُ الْقَلَقُ إِلَى نُورٍ وَسَكِينَةٍ تَمْلَأُ صَدْرَكِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ مَسْعُودٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «مَا أَصَابَ أَحَدًا قَطُّ هَمٌّ وَلَا حَزَنٌ، فَقَالَ: اللَّهُمَّ إِنِّي عَبْدُكَ وَابْنُ عَبْدِكَ... إِلَّا أَذْهَبَ اللَّهُ هَمَّهُ وَحُزْنَهُ، وَأَبْدَلَهُ مَكَانَهُ فَرَحًا».',
      sourceRef: 'رَوَاهُ أَحْمَدُ',
      practiceTip:
          'اقْرَئِيهَا بِتَأَنٍّ دُونَ اسْتِعْجَالٍ، وَتَخَيَّلِي الْقُرْآنَ نُورًا يُذِيبُ ضِيقَ صَدْرِكِ شَيْئًا فَشَيْئًا.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_anxious_3',
      category: DhikrCategory.feelings,
      emotionTag: 'anxious',
      arabicText:
          'لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ السَّمَاوَاتِ وَرَبُّ الْأَرْضِ وَرَبُّ الْعَرْشِ الْكَرِيمِ',
      englishText:
          'There is no god but Allah, the Great, the Forbearing; There is no god but Allah, the Lord of the Magnificent Throne; There is no god but Allah, the Lord of the heavens and the Lord of the earth, and the Lord of the Noble Throne',
      frenchText:
          'Point de divinité à part Allah, le Magnifique, le Clément. Point de divinité à part Allah, le Seigneur du Trône Immense. Point de divinité à part Allah, le Seigneur des cieux, le Seigneur de la terre et le Seigneur du Trône Généreux',
      phoneticText: 'Lā ilāha illā Allāhu al-‘aẓīmu al-ḥalīm, lā ilāha illā Allāhu rabbu al-‘arshi al-‘aẓīm, lā ilāha illā Allāhu rabbu as-samāwāti wa-rabbu al-arḍi wa-rabbu al-arshi al-karīm',
      virtue:
          'حِينَ يَتَضَخَّمُ الْقَلَقُ فِي رَأْسِكِ، يُوَازِنُهُ هَذَا الذِّكْرُ بِتَعْظِيمِ الرَّبِّ الْحَلِيمِ الْكَرِيمِ؛ فَتَسْتَصْغِرِينَ الْمَخَاوِفَ أَمَامَ جَلَالِهِ وَرَحْمَتِهِ.',
      sourceText:
          'عَنِ ابْنِ عَبَّاسٍ رَضِيَ اللَّهُ عَنْهُمَا أَنَّ النَّبِيَّ ﷺ كَانَ يَقُولُ عِنْدَ الْكَرْبِ: «لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ السَّمَاوَاتِ وَرَبُّ الْأَرْضِ وَرَبُّ الْعَرْشِ الْكَرِيمِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'قُولِيهَا كُلَّمَا تَسَارَعَتْ أَفْكَارُكِ؛ فَتَمْجِيدُ اللَّهِ الْحَلِيمِ الْكَرِيمِ يُبْطِئُ ضَجِيجَ الْقَلَقِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_anxious_4',
      category: DhikrCategory.feelings,
      emotionTag: 'anxious',
      arabicText:
          'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
      englishText:
          'O Allah, suffice me with what You have allowed instead of what You have forbidden, and make me independent of all others besides You',
      frenchText:
          'Ô Allah ! Accorde-moi de Tes biens licites pour m’épargner Tes interdits, et accorde-moi de Ta grâce pour ne plus dépendre d’aucun autre que Toi',
      phoneticText: 'Allāhumma-kfinī bi-ḥalālika ‘an ḥarāmik, wa-aghninī bi-faḍlika ‘amman siwāk',
      virtue:
          'تَسْكُبُ فِي قَلْبِكِ عِزَّةً وَاسْتِغْنَاءً عِنْدَ ضِيقِ الرِّزْقِ أَوِ الدَّيْنِ؛ فَتَثِقِينَ أَنَّ أَبْوَابَ الْحَلَالِ وَاسِعَةٌ وَأَنَّ فَضْلَ اللَّهِ لَا يَنْفَدُ.',
      sourceText:
          'عَنْ عَلِيِّ بْنِ أَبِي طَالِبٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ مُكَاتَبًا جَاءَهُ يَسْتَعِينُهُ، فَقَالَ: أَلَا أُعَلِّمُكَ كَلِمَاتٍ عَلَّمَنِيهِنَّ رَسُولُ اللَّهِ ﷺ، لَوْ كَانَ عَلَيْكَ مِثْلُ جَبَلِ صِيرٍ دَيْنًا أَدَّاهُ اللَّهُ عَنْكَ: «قُلِ: اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ',
      practiceTip:
          'انْطِقِي بِهَا عِنْدَ هَمِّ الرِّزْقِ أَوِ الدَّيْنِ ثُمَّ ابْحَثِي عَنْ سَعْيٍ حَلَالٍ صَغِيرٍ بِيَقِينٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_anxious_5',
      category: DhikrCategory.feelings,
      emotionTag: 'anxious',
      arabicText: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      englishText: 'There is no might and no power except with Allah',
      frenchText: 'Il n’y a de force et de puissance que par Allah',
      phoneticText: 'Lā ḥawla wa-lā quwwata illā billāh',
      virtue:
          'كَنْزٌ مِنْ طُمَأْنِينَةِ الِاعْتِرَافِ بِضَعْفِكِ؛ فَمَا مِنْ تَحَوُّلٍ مِنْ هَمٍّ إِلَى فَرَجٍ وَلَا قُوَّةٍ عَلَى تَجَاوُزِ الصِّعَابِ إِلَّا بِعَوْنِ اللَّهِ وَحْدَهُ.',
      sourceText:
          'عَنْ أَبِي مُوسَى الْأَشْعَرِيِّ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ لِي النَّبِيُّ ﷺ: «يَا عَبْدَ اللَّهِ بْنَ قَيْسٍ، أَلَا أَدُلُّكَ عَلَى كَنْزٍ مِنْ كُنُوزِ الْجَنَّةِ؟» فَقُلْتُ: بَلَى يَا رَسُولَ اللَّهِ، قَالَ: «لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'قُولِيهَا بِتَمَهُّلٍ قَبْلَ أَيِّ أَمْرٍ يَفُوقُ طَاقَتَكِ؛ فَهِيَ تَسْلِيمٌ صَادِقٌ لِلَّهِ لَا عَجْزٌ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_anxious_6',
      category: DhikrCategory.feelings,
      emotionTag: 'anxious',
      arabicText:
          'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      englishText:
          'Sufficient for me is Allah; there is no deity except Him. On Him I have relied, and He is the Lord of the Great Throne',
      frenchText:
          'Allah me suffit. Il n’y a de divinité que Lui. C’est en Lui que je place ma confiance et Il est le Seigneur du Trône Immense',
      phoneticText:
          'Ḥasbiya Allāhu lā ilāha illā huwa ‘alayhi tawakkaltu wa-huwa rabbu al-‘arshi al-‘aẓīm',
      virtue:
          'تُسْقِطُ عَنْ صَدْرِكِ ثِقَلَ الْقَلَقِ مِنَ الْمَجْهُولِ؛ فَحِينَ تَكْتَفِينَ بِرَبِّ الْعَرْشِ الْعَظِيمِ، يَتَرَاجَعُ الْخَوْفُ وَتَسْكُنُ النَّفْسُ.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى: {فَإِنْ تَوَلَّوْا فَقُلْ حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ}.',
      sourceRef: 'سُورَةُ التَّوْبَةِ: 129',
      practiceTip:
          'رَدِّدِيهَا سَبْعَ مَرَّاتٍ بِتَمَهُّلٍ عِنْدَ تَسَارُعِ الْقَلَقِ، وَاتْرُكِي مَا يُخِيفُكِ بَيْنَ يَدَيِ اللَّهِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_anxious_7',
      category: DhikrCategory.feelings,
      emotionTag: 'anxious',
      arabicText:
          'اللَّهُمَّ لَا سَهْلَ إِلَّا مَا جَعَلْتَهُ سَهْلًا، وَأَنْتَ تَجْعَلُ الْحَزْنَ إِذَا شِئْتَ سَهْلًا',
      englishText:
          'O Allah, there is no ease except in that which You have made easy, and You make the difficulty, if You wish, easy',
      frenchText:
          'Ô Allah ! Il n’y a de chose facile que ce que Tu rends facile, et Tu rends la difficulté facile si Tu le veux',
      phoneticText:
          'Allāhumma lā sahla illā mā ja‘altahu sahlan, wa-anta taj‘alu al-ḥazna idhā shi’ta sahlā',
      virtue:
          'تُبَدِّدُ رَهْبَةَ الْمَوَاقِفِ الصَّعْبَةِ وَالْأُمُورِ الْمُعَقَّدَةِ؛ فَتَذْكُرِينَ أَنَّ مَا تَسْتَصْعِبِينَهُ الْيَوْمَ يَهْوُنُ بِلُطْفِ اللَّهِ وَتَيْسِيرِهِ.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «اللَّهُمَّ لَا سَهْلَ إِلَّا مَا جَعَلْتَهُ سَهْلًا، وَأَنْتَ تَجْعَلُ الْحَزْنَ إِذَا شِئْتَ سَهْلًا».',
      sourceRef: 'رَوَاهُ ابْنُ حِبَّانَ وَصَحَّحَهُ الْأَلْبَانِيُّ',
      practiceTip:
          'قُولِيهَا قَبْلَ اخْتِبَارٍ أَوْ مُقَابَلَةٍ أَوْ خُطْوَةٍ تُقْلِقُكِ، ثُمَّ تَقَدَّمِي مُطْمَئِنَّةً.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_anxious_8',
      category: DhikrCategory.feelings,
      emotionTag: 'anxious',
      arabicText: 'اللَّهُ اللَّهُ رَبِّي لَا أُشْرِكُ بِهِ شَيْئًا',
      englishText:
          'Allah, Allah is my Lord; I do not associate anything with Him',
      frenchText:
          'Allah, Allah est mon Seigneur, je ne Lui associe absolument rien',
      phoneticText: 'Allāhu Allāhu rabbī lā ushriku bihi shay’ā',
      virtue:
          'كَلِمَاتٌ قَلِيلَةٌ عَمِيقَةُ الْأَثَرِ عِنْدَ اشْتِدَادِ الْكَرْبِ؛ تُعِيدُكِ إِلَى جَوْهَرِ التَّوْحِيدِ فَيَهْدَأُ الْفُؤَادُ وَيَسْكُنُ الِاضْطِرَابُ.',
      sourceText:
          'عَنْ أَسْمَاءَ بِنْتِ عُمَيْسٍ رَضِيَ اللَّهُ عَنْهَا قَالَتْ: قَالَ لِي رَسُولُ اللَّهِ ﷺ: «أَلَا أُعَلِّمُكِ كَلِمَاتٍ تَقُولِينَهُنَّ عِنْدَ الْكَرْبِ؟ اللَّهُ اللَّهُ رَبِّي لَا أُشْرِكُ بِهِ شَيْئًا».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَأَحْمَدُ',
      practiceTip:
          'اجْعَلِيهَا مَلَاذَكِ السَّرِيعَ حِينَ يَضِيقُ صَدْرُكِ فَجْأَةً، وَرَدِّدِيهَا بِسَكِينَةٍ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // Happy (سعيدة)
    Dhikr(
      id: 'feel_happy_1',
      category: DhikrCategory.feelings,
      emotionTag: 'happy',
      arabicText:
          'الْحَمْدُ لِلَّهِ الَّذِي بِنِعْمَتِهِ تَتِمُّ الصَّالِحَاتُ',
      englishText:
          'Praise be to Allah, by Whose grace good things are accomplished',
      frenchText:
          'Louange à Allah par la grâce de qui s’accomplissent les bonnes œuvres',
      phoneticText: 'Al-ḥamdu lillāhi alladhī bi-ni‘matihi tatimmu aṣ-ṣāliḥāt',
      virtue:
          'تُرَبِّطُ فَرَحَتَكِ بِمَصْدَرِهَا الْأَعْظَمِ، فَتُتِمُّ لَكِ لَذَّةَ النِّعْمَةِ بِالتَّوَاضُعِ وَالشُّكْرِ، وَتُحَصِّنُ قَلْبَكِ مِنَ الْعُجْبِ وَالْغَفْلَةِ.',
      sourceText:
          'عَنْ عَائِشَةَ رَضِيَ اللَّهُ عَنْهَا قَالَتْ: كَانَ رَسُولُ اللَّهِ ﷺ إِذَا رَأَى مَا يُحِبُّ قَالَ: «الْحَمْدُ لِلَّهِ الَّذِي بِنِعْمَتِهِ تَتِمُّ الصَّالِحَاتُ».',
      sourceRef: 'رَوَاهُ ابْنُ مَاجَهْ',
      practiceTip:
          'اسْتَحْضِرِي نِعْمَةً وَاحِدَةً مُحَدَّدَةً أَسْعَدَتْكِ الْيَوْمَ وَأَنْتِ تَنْطِقِينَ بِهَا، وَابْتَسِمِي.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_happy_2',
      category: DhikrCategory.feelings,
      emotionTag: 'happy',
      arabicText:
          'رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَى وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ',
      englishText:
          'My Lord, enable me to be grateful for Your favor which You have bestowed upon me and upon my parents and to do righteousness of which You approve',
      frenchText:
          'Seigneur ! Permets-moi d’être reconnaissant pour le bienfait dont Tu m’as comblé, ainsi que mes parents, et de faire le bien qui Te dise',
      phoneticText: 'Rabbi awzi‘nī an ashkura ni‘mataka allatī an‘amta ‘alayya wa-‘alā wālidayya wa-an a‘mala ṣāliḥan tarḍāh',
      virtue:
          'حِينَ تَغْمُرُكِ السَّعَادَةُ، يُعَلِّمُكِ هَذَا الدُّعَاءُ أَنْ تَطْلُبِي مِنَ اللَّهِ التَّوْفِيقَ لِشُكْرٍ يَلِيقُ بِهِ وَعَمَلٍ صَالِحٍ يَحْفَظُ النِّعْمَةَ وَيُزِيدُهَا.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى عَنْ نَبِيِّهِ سُلَيْمَانَ عَلَيْهِ السَّلَامُ: {رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَى وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ}.',
      sourceRef: 'سُورَةُ النَّمْلِ: 19',
      practiceTip:
          'ارْبُطِي فَرْحَتَكِ الْيَوْمَ بِشُكْرٍ عَمَلِيٍّ بَسِيطٍ: صَدَقَةٍ صَغِيرَةٍ، أَوْ كَلِمَةٍ طَيِّبَةٍ لِوَالِدَيْكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_happy_3',
      category: DhikrCategory.feelings,
      emotionTag: 'happy',
      arabicText:
          'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ، وَشُكْرِكَ، وَحُسْنِ عِبَادَتِكَ',
      englishText:
          'O Allah, help me to remember You, to give thanks to You and to worship You in the best way',
      frenchText:
          'Ô Allah ! Aide-moi à T’évoquer, à Te remercier et à T’adorer de la meilleure manière',
      phoneticText: 'Allāhumma a‘innī ‘alā dhikrika, wa-shukrika, wa-ḥusni ‘ibādatik',
      virtue:
          'دُعَاءٌ يُجَسِّدُ مَحَبَّةَ النَّبِيِّ ﷺ، يَحْفَظُكِ مِنْ أَنْ تُلْهِيَكِ النِّعَمُ عَنِ الْمُنْعِمِ، وَيَجْعَلُ فَرَحَكِ دَافِعًا لِمَزِيدٍ مِنَ الْقُرْبِ وَالْإِحْسَانِ.',
      sourceText:
          'عَنْ مُعَاذِ بْنِ جَبَلٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ أَخَذَ بِيَدِهِ وَقَالَ: «يَا مُعَاذُ، وَاللَّهِ إِنِّي لَأُحِبُّكَ، فَأُوصِيكَ يَا مُعَاذُ لَا تَدَعَنَّ فِي دُبُرِ كُلِّ صَلَاةٍ أَنْ تَقُولَ: اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ، وَشُكْرِكَ، وَحُسْنِ عِبَادَتِكَ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالنَّسَائِيُّ',
      practiceTip:
          'رَدِّدِيهَا دُبُرَ كُلِّ صَلَاةٍ تَأَسِّيًا بِوَصِيَّةِ النَّبِيِّ ﷺ لِمُعَاذٍ رَضِيَ اللَّهُ عَنْهُ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_happy_4',
      category: DhikrCategory.feelings,
      emotionTag: 'happy',
      arabicText: 'مَا شَاءَ اللَّهُ لَا قُوَّةَ إِلَّا بِاللَّهِ',
      englishText:
          'What Allah willed [has occurred]; there is no power except in Allah',
      frenchText:
          'Telle est la volonté d’Allah ! Il n’y a de puissance que par Allah',
      phoneticText: 'Mā shā’a Allāhu lā quwwata illā billāh',
      virtue:
          'كَلِمَةٌ رَاقِيَةٌ تَحْمِي فَرْحَتَكِ وَنِعَمَ بَيْتِكِ وَأَحْبَابِكِ؛ تَرُدِّينَ بِهَا الْفَضْلَ لِلَّهِ وَتَسْكُبِينَ الْبَرَكَةَ عَلَى كُلِّ مَا يُعْجِبُكِ.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى: {وَلَوْلَا إِذْ دَخَلْتَ جَنَّتَكَ قُلْتَ مَا شَاءَ اللَّهُ لَا قُوَّةَ إِلَّا بِاللَّهِ}.',
      sourceRef: 'سُورَةُ الْكَهْفِ: 39',
      practiceTip:
          'عَوِّدِي لِسَانَكِ أَنْ يَسْبِقَ بِهَا عِنْدَ كُلِّ نِعْمَةٍ تُعْجِبُكِ فِي بَيْتِكِ أَوْ نَفْسِكِ أَوْ أَحْبَابِكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_happy_5',
      category: DhikrCategory.feelings,
      emotionTag: 'happy',
      arabicText:
          'الْحَمْدُ لِلَّهِ حَمْداً كَثِيراً طَيِّباً مُبَارَكاً فِيهِ',
      englishText: 'Praise be to Allah, much praise, good and blessed',
      frenchText: 'Louange à Allah, une louange abondante, pure et bénie',
      phoneticText: 'Al-ḥamdu lillāhi ḥamdan kathīran ṭayyiban mubārakan fīh',
      virtue:
          'تُضِيفُ لِحَمْدِكِ حَلَاوَةً وَعُمْقًا عِنْدَمَا يَفِيضُ قَلْبُكِ بِالْفَرَحِ؛ فَيَسْتَجِيبُ اللَّهُ لِلثَّنَاءِ الصَّادِقِ بِبَرَكَةٍ تَغْمُرُ مَسِيرَتَكِ.',
      sourceText:
          'عَنْ رِفَاعَةَ بْنِ رَافِعٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: كُنَّا يَوْمًا نُصَلِّي وَرَاءَ النَّبِيِّ ﷺ، فَقَالَ رَجُلٌ: «رَبَّنَا وَلَكَ الْحَمْدُ حَمْدًا كَثِيرًا طَيِّبًا مُبَارَكًا فِيهِ»، فَقَالَ ﷺ: «رَأَيْتُ بِضْعَةً وَثَلَاثِينَ مَلَكًا يَبْتَدِرُونَهَا أَيُّهُمْ يَكْتُبُهَا أَوَّلُ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'أَرْسِلِي الْحَمْدَ فِي قَلْبِكِ بِسَخَاءٍ عِنْدَمَا يَغْمُرُكِ السُّرُورُ، وَدَعِي الثَّنَاءَ يَسْبِقُ كُلَّ كَلَامٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_happy_6',
      category: DhikrCategory.feelings,
      emotionTag: 'happy',
      arabicText:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ زَوَالِ نِعْمَتِكَ، وَتَحَوُّلِ عَافِيَتِكَ، وَفُجَاءَةِ نِقْمَتِكَ، وَجَمِيعِ سَخَطِكَ',
      englishText:
          'O Allah, I seek refuge in You from the withdrawal of Your blessing, from the change of Your protection, from the suddenness of Your punishment, and from all Your displeasure',
      frenchText:
          'Ô Allah ! Je cherche protection auprès de Toi contre la disparition de Tes bienfaits, le changement de Ta préservation, la soudaineté de Ton châtiment et toute Ta colère',
      phoneticText:
          'Allāhumma innī a‘ūdhu bika min zawāli ni‘matik, wa-taḥawwuli ‘āfiyatik, wa-fujā’ati niqmatik, wa-jamī‘i sakhaṭik',
      virtue:
          'تُحَصِّنُ فَرْحَتَكِ وَنِعَمَ يَوْمِكِ بِالتَّوَاضُعِ وَالِاعْتِرَافِ بِالْفَضْلِ؛ فَدَوَامُ الْخَيْرِ مَقْرُونٌ بِحِفْظِ اللَّهِ وَشُكْرِهِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ عُمَرَ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: كَانَ مِنْ دُعَاءِ رَسُولِ اللَّهِ ﷺ: «اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ زَوَالِ نِعْمَتِكَ، وَتَحَوُّلِ عَافِيَتِكَ، وَفُجَاءَةِ نِقْمَتِكَ، وَجَمِيعِ سَخَطِكَ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِيهَا حِينَ يَمْتَلِئُ قَلْبُكِ بِالرِّضَا وَالْعَافِيَةِ؛ فَهِيَ سِيَاجُ شُكْرٍ وَطُمَأْنِينَةٍ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_happy_7',
      category: DhikrCategory.feelings,
      emotionTag: 'happy',
      arabicText:
          'اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
      englishText:
          'O Allah, whatever blessing has been received by me or by any of Your creatures in the morning is from You alone, without partner. To You belongs all praise and to You belongs all thanks',
      frenchText:
          'Ô Allah ! Tout bienfait qui m’arrive à moi ou à l’une de Tes créatures en ce matin provient de Toi seul, sans associé. À Toi la louange et à Toi le remerciement',
      phoneticText:
          'Allāhumma mā aṣbaḥa bī min ni‘matin aw bi-aḥadin min khalqika fa-minka waḥdaka lā sharīka lak, fa-laka al-ḥamdu wa-laka ash-shukr',
      virtue:
          'تُدَرِّبُ قَلْبَكِ عَلَى رُؤْيَةِ النِّعَمِ وَنِسْبَتِهَا كُلِّهَا إِلَى الْمُنْعِمِ، فَيُصْبِحُ سُرُورُكِ شُكْرًا صَادِقًا وَرَحْمَةً بِمَنْ حَوْلَكِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ غَنَّامٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ حِينَ يُصْبِحُ: اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ، فَقَدْ أَدَّى شُكْرَ يَوْمِهِ» (وَيَقُولُ فِي الْمَسَاءِ: «مَا أَمْسَى بِي»).',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ',
      practiceTip:
          'سَمِّي نِعْمَتَيْنِ أَسْعَدَتَاكِ الْيَوْمَ ثُمَّ قُولِيهَا، وَفِي الْمَسَاءِ قُولِي: «مَا أَمْسَى بِي».',
      practiceIsSunnah: false,
      repetitions: 1,
    ),

    // Tired (متعبة)
    Dhikr(
      id: 'tired_tasbih_subhanallah',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText: 'سُبْحَانَ اللَّهِ',
      englishText: 'Glory is to Allah',
      frenchText: 'Gloire à Allah',
      phoneticText: 'Subḥān Allāh',
      virtue:
          'إِذَا أَرْهَقَكِ جُهْدُ الْبَيْتِ أَوِ الْعَمَلِ، يُجَدِّدُ التَّسْبِيحُ أَنْفَاسَكِ وَيُخَفِّفُ ثِقَلَ الْجَسَدِ، وَيَسْكُبُ رَوْحًا وَقُوَّةً لَا تُدْرَكُ بِالْأَسْبَابِ وَحْدَهَا.',
      sourceText:
          'عَنْ عَلِيٍّ رَضِيَ اللَّهُ عَنْهُ أَنَّ فَاطِمَةَ شَكَتْ مَا تَلْقَى مِنَ الرَّحَى، فَعَلَّمَهُمَا النَّبِيُّ ﷺ التَّسْبِيحَ ثَلَاثًا وَثَلَاثِينَ وَالتَّحْمِيدَ ثَلَاثًا وَثَلَاثِينَ وَالتَّكْبِيرَ أَرْبَعًا وَثَلَاثِينَ عِنْدَ الْمَنَامِ، وَقَالَ: «فَهُوَ خَيْرٌ لَكُمَا مِنْ خَادِمٍ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'عَدِّدِيهَا ثَلَاثًا وَثَلَاثِينَ عَلَى أَنَامِلِكِ عِنْدَ اسْتِرَاحَتِكِ أَوْ قَبْلَ النَّوْمِ، وَاسْتَشْعِرِي الْعَوْنَ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'tired_tasbih_alhamdulillah',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText: 'الْحَمْدُ لِلَّهِ',
      englishText: 'Praise is to Allah',
      frenchText: 'Louange à Allah',
      phoneticText: 'Al-ḥamdu lillāh',
      virtue:
          'وَسَطَ الْإِرْهَاقِ، يَحْفَظُكِ الْحَمْدُ مِنْ شُعُورِ التَّبَرُّمِ وَالنُّقْصَانِ، فَتَجِدِينَ فِي تَعَبِكِ أَثَرًا طَيِّبًا وَرِضًا يَمْسَحُ الْعَنَاءَ عَنْ قَلْبِكِ.',
      sourceText:
          'عَنْ عَلِيٍّ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ أَوْصَى فَاطِمَةَ وَعَلِيًّا رَضِيَ اللَّهُ عَنْهُمَا بِالْحَمْدِ ثَلَاثًا وَثَلَاثِينَ مَعَ التَّسْبِيحِ وَالتَّكْبِيرِ عِنْدَ أَخْذِ مَضَاجِعِهِمَا، وَقَالَ: «فَهَذَا خَيْرٌ لَكُمَا مِنْ خَادِمٍ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'اجْمَعِيهَا مَعَ التَّسْبِيحِ ثَلَاثًا وَثَلَاثِينَ قَبْلَ نَوْمِكِ، وَاسْتَحْضِرِي مَا يَسَّرَهُ اللَّهُ لَكِ الْيَوْمَ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'tired_tasbih_allahuakbar',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText: 'اللَّهُ أَكْبَرُ',
      englishText: 'Allah is the Greatest',
      frenchText: 'Allah est le plus Grand',
      phoneticText: 'Allāhu akbar',
      virtue:
          'حِينَ تَشْعُرِينَ أَنَّ الْمَهَامَّ أَكْبَرُ مِنْ طَاقَتِكِ، يُذَكِّرُكِ التَّكْبِيرُ أَنَّ اللَّهَ أَكْبَرُ مِنْ كُلِّ عِبْءٍ، فَتَنْتَهِي السَّاعَاتُ الشَّاقَّةُ بِسَكِينَةٍ وَثِقَةٍ.',
      sourceText:
          'عَنْ عَلِيٍّ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ أَوْصَاهُ وَفَاطِمَةَ رَضِيَ اللَّهُ عَنْهَا بِالتَّكْبِيرِ أَرْبَعًا وَثَلَاثِينَ عِنْدَ النَّوْمِ، فَيُصْبِحُ عَوْنًا وَبَرَكَةً خَيْرًا لَهُمَا مِنْ خَادِمٍ.',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'اخْتِمِي بِهَا أَرْبَعًا وَثَلَاثِينَ عِنْدَ أَخْذِ مَضْجَعِكِ، وَاتْرُكِي مَا بَقِيَ مِنَ الْمَهَامِّ لِرَحْمَةِ اللَّهِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_tired_2',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText:
          'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ',
      englishText:
          'O Allah, make me healthy in my body. O Allah, make me healthy in my hearing. O Allah, make me healthy in my sight. None has the right to be worshipped except You',
      frenchText:
          'Ô Allah ! Préserve ma santé dans mon corps. Ô Allah ! Préserve mon ouïe. Ô Allah ! Préserve ma vue. Point de divinité à part Toi',
      phoneticText: 'Allāhumma ‘āfinī fī badanī, Allāhumma ‘āfinī fī sam‘ī, Allāhumma ‘āfinī fī baṣarī, lā ilāha illā ant',
      virtue:
          'دُعَاءٌ لَطِيفٌ تُرَافِقِينَ بِهِ جَسَدَكِ الْمُنْهَكَ؛ تَسْأَلِينَ اللَّهَ أَنْ يَرْحَمَ ضَعْفَكِ وَيَرُدَّ إِلَيْكِ نَشَاطَكِ وَعَافِيَتَكِ بِرِفْقٍ.',
      sourceText:
          'عَنْ عَبْدِ الرَّحْمَنِ بْنِ أَبِي بَكْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ لِأَبِيهِ: إِنِّي أَسْمَعُكَ تَدْعُو كُلَّ غَدَاةٍ: «اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي...»، قَالَ: إِنِّي سَمِعْتُ رَسُولَ اللَّهِ ﷺ يَدْعُو بِهِنَّ.',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ',
      practiceTip:
          'رَدِّدِيهَا ثَلَاثًا مَعَ اسْتِرَاحَةٍ قَصِيرَةٍ لِجَسَدِكِ؛ فَالْعِنَايَةُ بِصِحَّتِكِ أَمَانَةٌ وَجُزْءٌ مِنَ الشُّكْرِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_tired_3',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      englishText:
          'None has the right to be worshipped except Allah, alone, without partner. To Him belongs all sovereignty and praise and He is over all things omnipotent',
      frenchText:
          'Il n’y a de divinité qu’Allah, l’Unique sans associé. À Lui la royauté et la louange, et Il est Capable de toute chose',
      phoneticText: 'Lā ilāha illā Allāh waḥdahu lā sharīka lah, lahu al-mulku wa-lahu al-ḥamdu, wa-huwa ‘alā kulli shay’in qadīr',
      virtue:
          'يُزِيلُ الْفُتُورَ وَيَنْفَخُ فِي رُوحِكِ حَيَوِيَّةَ الْإِيمَانِ، فَيُصْبِحُ التَّعَبُ الْجَسَدِيُّ أَخَفَّ مَعَ قَلْبٍ مَمْلُوءٍ بِالتَّوْحِيدِ وَالسَّكِينَةِ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «مَنْ قَالَ: لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، فِي يَوْمٍ مِائَةَ مَرَّةٍ... كَانَتْ لَهُ حِرْزًا مِنَ الشَّيْطَانِ يَوْمَهُ ذَلِكَ حَتَّى يُمْسِيَ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'خُذِي اسْتِرَاحَةً لِدَقِيقَةٍ وَرَدِّدِي بِهَا عَدَدًا يُنَشِّطُ رُوحَكِ دُونَ أَنْ تُثْقِلِي عَلَى نَفْسِكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_tired_4',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText: 'اللَّهُمَّ بَارِكْ لِي فِي وَقْتِي وَجُهْدِي',
      englishText: 'O Allah, bless my time and my efforts',
      frenchText: 'Ô Allah ! Bénis mon temps et mes efforts',
      phoneticText: 'Allāhumma bārik lī fī waqtī wa-juhdī',
      virtue:
          'يُهَدِّئُ إِحْسَاسَ الْعَجَلَةِ وَالْإِحْبَاطِ حِينَ تَتَزَاحَمُ وَاجِبَاتُكِ؛ فَبَرَكَةُ اللَّهِ تُثْمِرُ فِي الْقَلِيلِ مِنَ الْوَقْتِ مَا لَا يُثْمِرُ فِي الْكَثِيرِ.',
      sourceText:
          'دُعَاءٌ جَامِعٌ مُبَاحٌ بِمَعْنًى صَحِيحٍ، وَلَا يُنْسَبُ بِلَفْظِهِ إِلَى حَدِيثٍ مَرْفُوعٍ؛ يُطْلَبُ بِهِ التَّوْفِيقُ وَالْبَرَكَةُ فِي الْوَقْتِ وَالْجُهْدِ.',
      sourceRef: 'دُعَاءٌ عَامٌّ',
      practiceTip:
          'قُولِيهَا قَبْلَ أَنْ تَبْدَئِي قَائِمَةَ أَعْمَالِكِ، ثُمَّ رَكِّزِي عَلَى أَهَمِّ عَمَلٍ وَاحِدٍ بِهُدُوءٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_tired_5',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText:
          'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
      englishText:
          'I seek the forgiveness of Allah the Magnificent, besides Whom there is no other god, the Living, the Self-Subsisting, and I repent to Him',
      frenchText:
          'Je demande pardon à Allah l’Immense, en dehors de Qui il n’y a point de divinité, le Vivant, Celui qui subsiste par Lui-même, et je me repens à Lui',
      phoneticText: 'Astaghfiru Allāha al-‘aẓīm alladhī lā ilāha illā huwa al-ḥayyu al-qayyūmu wa-atūbu ilayh',
      virtue:
          'كَمَا يَغْسِلُ الْمَطَرُ الْأَرْضَ الْمُتْعَبَةَ، يُجَدِّدُ الِاسْتِغْفَارُ طَاقَتَكِ الرُّوحِيَّةَ وَالْجَسَدِيَّةَ وَيَفْتَحُ لَكِ أَبْوَابَ التَّيْسِيرِ وَالْعَوْنِ.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى عَلَى لِسَانِ هُودٍ عَلَيْهِ السَّلَامُ: {وَيَا قَوْمِ اسْتَغْفِرُوا رَبَّكُمْ ثُمَّ تُوبُوا إِلَيْهِ يُرْسِلِ السَّمَاءَ عَلَيْكُمْ مِدْرَارًا وَيَزِدْكُمْ قُوَّةً إِلَى قُوَّتِكُمْ}.',
      sourceRef: 'سُورَةُ هُودٍ: 52',
      practiceTip:
          'اجْعَلِي الِاسْتِغْفَارَ رَفِيقَكِ فِي لَحَظَاتِ الْخُمُولِ؛ كَمَا يُوقِظُ الْمَطَرُ الْأَرْضَ يُنْعِشُ الذِّكْرُ الْقَلْبَ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_tired_6',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText: 'رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ',
      englishText:
          'Our Lord, and burden us not with that which we have no ability to bear',
      frenchText:
          'Seigneur ! Ne nous impose pas ce que nous n’avons pas la force de supporter',
      phoneticText: 'Rabbanā wa-lā tuḥammilnā mā lā ṭāqata lanā bih',
      virtue:
          'دُعَاءٌ رَحِيمٌ يُسْكِنُ الرُّوحَ حِينَ تَتَجَاوَزُ الْمَهَامُّ أَوِ الْآلَامُ طَاقَتَكِ؛ فَتَطْلُبِينَ رِفْقَ اللَّهِ وَلُطْفَهُ بِضَعْفِكِ.',
      sourceText:
          'مِنْ خَوَاتِيمِ سُورَةِ الْبَقَرَةِ الَّتِي عَلَّمَنَاهَا اللَّهُ تَعَالَى: {رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا}.',
      sourceRef: 'سُورَةُ الْبَقَرَةِ: 286',
      practiceTip:
          'اسْتَحْضِرِي أَنَّكِ لَسْتِ مُطَالَبَةً بِمَا يَفُوقُ وُسْعَكِ، وَاسْمَحِي لِنَفْسِكِ بِاسْتِرَاحَةٍ لَطِيفَةٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_tired_7',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText: 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
      englishText: 'My Lord, expand for me my breast and ease for me my task',
      frenchText: 'Seigneur ! Ouvre-moi ma poitrine et facilite ma tâche',
      phoneticText: 'Rabbi ishraḥ lī ṣadrī wa-yassir lī amrī',
      virtue:
          'يُخَفِّفُ عَنْكِ ضِيقَ التَّعَبِ قَبْلَ أَنْ تَبْدَئِي وَاجِبًا شَاقًّا؛ فَيُوسِعُ اللَّهُ صَدْرَكِ وَيُبَارِكُ فِي جُهْدِكِ.',
      sourceText:
          'دُعَاءُ نَبِيِّ اللَّهِ مُوسَى عَلَيْهِ السَّلَامُ حِينَ كُلِّفَ بِالْأَمْرِ الْعَظِيمِ: {قَالَ رَبِّ اشْرَحْ لِي صَدْرِي * وَيَسِّرْ لِي أَمْرِي}.',
      sourceRef: 'سُورَةُ طَهَ: 25–26',
      practiceTip:
          'قُولِيهَا قَبْلَ أَيِّ عَمَلٍ يُثْقِلُكِ الْيَوْمَ، وَاخْطِي أَوَّلَ خُطْوَةٍ بِهُدُوءٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_tired_8',
      category: DhikrCategory.feelings,
      emotionTag: 'tired',
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ',
      englishText:
          'O Allah, I ask You for pardon and well-being in this world and the next',
      frenchText:
          'Ô Allah ! Je Te demande le pardon et le salut dans cette vie et dans l’au-delà',
      phoneticText:
          'Allāhumma innī as’aluka al-‘afwa wa-l-‘āfiyata fī ad-dunyā wa-l-ākhirah',
      virtue:
          'سُؤَالُ الْعَافِيَةِ مِنْ أَغْلَى النِّعَمِ وَأَوْسَعِ الْأَدْعِيَةِ؛ فَيَشْمَلُ رَاحَةَ الْجَسَدِ، وَصِحَّةَ الْقَلْبِ، وَسَلَامَةَ الدِّينِ وَالدُّنْيَا.',
      sourceText:
          'عَنِ ابْنِ عُمَرَ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: لَمْ يَكُنْ رَسُولُ اللَّهِ ﷺ يَدَعُ هَؤُلَاءِ الدَّعَوَاتِ حِينَ يُمْسِي وَحِينَ يُصْبِحُ: «اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ...».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَابْنُ مَاجَهْ',
      practiceTip:
          'اسْأَلِي اللَّهَ الْعَافِيَةَ بِرِفْقٍ، وَتَذَكَّرِي أَنَّ الرَّاحَةَ وَالنَّوْمَ نِعْمَةٌ تَسْتَحِقُّ الشُّكْرَ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // Lost (تائهة)
    Dhikr(
      id: 'feel_lost_1',
      category: DhikrCategory.feelings,
      emotionTag: 'lost',
      arabicText: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
      englishText: 'O Turner of hearts, keep my heart firm on Your religion',
      frenchText:
          'Ô Toi qui retournes les cœurs ! Raffermis mon cœur dans Ta religion',
      phoneticText: 'Yā muqalliba al-qulūbi thabbit qalbī ‘alā dīnik',
      virtue:
          'يَمْنَحُكِ مِرْسَاةً أَمِينَةً حِينَ تَتَزَاحَمُ الْآرَاءُ وَالْمُغْرَيَاتُ؛ فَتَسْتَوْدِعِينَ قَلْبَكِ عِنْدَ مَنْ يَمْلِكُ تَثْبِيتَهُ وَطُمَأْنِينَتَهُ.',
      sourceText:
          'عَنْ أَنَسٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ رَسُولُ اللَّهِ ﷺ يُكْثِرُ أَنْ يَقُولَ: «يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ»، فَقُلْتُ: يَا رَسُولَ اللَّهِ، آمَنَّا بِكَ فَهَلْ تَخَافُ عَلَيْنَا؟ قَالَ: «نَعَمْ، إِنَّ الْقُلُوبَ بَيْنَ أُصْبُعَيْنِ مِنْ أَصَابِعِ اللَّهِ يُقَلِّبُهَا كَيْفَ يَشَاءُ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ',
      practiceTip:
          'قُولِيهَا كُلَّمَا تَأَثَّرَ قَلْبُكِ بِمَا تَرَيْنَ أَوْ تَسْمَعِينَ، سَائِلَةً اللَّهَ الثَّبَاتَ عَلَى الْحَقِّ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lost_2',
      category: DhikrCategory.feelings,
      emotionTag: 'lost',
      arabicText: 'اللَّهُمَّ اهْدِنِي وَسَدِّدْنِي',
      englishText: 'O Allah, guide me and keep me on the right path',
      frenchText: 'Ô Allah ! Guide-moi et affermis mes pas',
      phoneticText: 'Allāhumma ihdinī wa-saddidnī',
      virtue:
          'أَوْجَزُ وَأَبْلَغُ دُعَاءٍ عِنْدَ الْحَيْرَةِ؛ تَسْأَلِينَ اللَّهَ أَنْ يُنِيرَ لَكِ الطَّرِيقَ أَوَّلًا ثُمَّ يُصِيبَ قَرَارُكِ وَخُطْوَتُكِ الصَّوَابَ.',
      sourceText:
          'عَنْ عَلِيِّ بْنِ أَبِي طَالِبٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ لِي رَسُولُ اللَّهِ ﷺ: «قُلِ: اللَّهُمَّ اهْدِنِي وَسَدِّدْنِي، وَاذْكُرْ بِالْهُدَى هِدَايَتَكَ الطَّرِيقَ، وَالسَّدَادَ سَدَادَ السَّهْمِ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'اسْأَلِيهَا اللَّهَ قَبْلَ اتِّخَاذِ أَيِّ قَرَارٍ يُحَيِّرُكِ، وَاسْتَخِرِي مَعَهَا ثُمَّ امْضِي مُطْمَئِنَّةً.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lost_3',
      category: DhikrCategory.feelings,
      emotionTag: 'lost',
      arabicText:
          'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ',
      englishText:
          'Our Lord, let not our hearts deviate after You have guided us and grant us from Yourself mercy. Indeed, You are the Bestower',
      frenchText:
          'Seigneur ! Ne laisse pas nos cœurs dévier après que Tu nous as guidés ; et accorde-nous Ta miséricorde. C’est Toi, certes, le Grand Dispensateur',
      phoneticText: 'Rabbanā lā tuzigh qulūbanā ba‘da idh hadaytanā wa-hab lanā min ladunka raḥmatan innaka anta al-wahhāb',
      virtue:
          'يُذَكِّرُكِ بِأَنَّ طَلَبَ الثَّبَاتِ لَيْسَ عَجْزًا بَلْ عَلَامَةُ وَعْيٍ وَحِكْمَةٍ؛ فَتَسْأَلِينَ اللَّهَ رَحْمَةً تَحْفَظُ عَلَيْكِ نُورَ الْهِدَايَةِ وَالسَّكِينَةَ.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى عَنِ الرَّاسِخِينَ فِي الْعِلْمِ: {رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ}.',
      sourceRef: 'سُورَةُ آلِ عِمْرَانَ: 8',
      practiceTip:
          'رَدِّدِيهَا فِي سُجُودِكِ حِينَ تَخْشَيْنَ التَّشَتُّتَ، وَاسْأَلِي اللَّهَ رَحْمَةً تَجْمَعُ شَتَاتَ قَلْبِكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lost_4',
      category: DhikrCategory.feelings,
      emotionTag: 'lost',
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى',
      englishText:
          'O Allah, I ask You for guidance, piety, chastity and self-sufficiency',
      frenchText:
          'Ô Allah ! Je Te demande la guidée, la piété, la chasteté et la suffisance',
      phoneticText: 'Allāhumma innī as’aluka al-hudā wa-t-tuqā wa-l-‘afāfa wa-l-ghinā',
      virtue:
          'يُرَتِّبُ لَكِ بُوصَلَةَ حَيَاتِكِ فِي أَرْبَعِ كَلِمَاتٍ: عِلْمٌ يُنِيرُ، وَتَقْوًى تَعْصِمُ، وَعَفَافٌ يَحْفَظُ كَرَامَتَكِ، وَغِنَى قَلْبٍ يَكْفِيكِ.',
      sourceText:
          'عَنْ عَبْدِ اللَّهِ بْنِ مَسْعُودٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ كَانَ يَقُولُ: «اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى، وَالتُّقَى، وَالْعَفَافَ، وَالْغِنَى».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'تَوَقَّفِي عِنْدَ كَلِمَاتِهَا الْأَرْبَعِ وَسَلِي نَفْسَكِ: أَيُّهَا أَحْوَجُ إِلَيْهِ قَلْبِي الْيَوْمَ؟',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lost_5',
      category: DhikrCategory.feelings,
      emotionTag: 'lost',
      arabicText:
          'اللَّهُمَّ رَبَّ جِبْرَائِيلَ وَمِيكَائِيلَ وَإِسْرَافِيلَ، فَاطِرَ السَّمَاوَاتِ وَالأَرْضِ، عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، أَنْتَ تَحْكُمُ بَيْنَ عِبَادِكَ فِيمَا كَانُوا فِيهِ يَخْتَلِفُونَ، اهْدِنِي لِمَا اخْتُلِفَ فِيهِ مِنَ الْحَقِّ بِإِذْنِكَ، إِنَّكَ تَهْدِي مَنْ تَشَاءُ إِلَى صِرَاطٍ مُسْتَقِيمٍ',
      englishText:
          'O Allah, Lord of Jibrail, Mikhail and Israfil, Creator of the heavens and the earth, Knower of the unseen and the seen, You judge between Your servants concerning that wherein they differ. Guide me to the truth concerning that wherein they differed by Your permission. Verily, You guide whom You will to a straight path',
      frenchText:
          'Ô Allah ! Seigneur de Jibrîl, Mîkâ’îl et Isrâfîl, Créateur des cieux et de la terre, Connaisseur de l’invisible et du visible. C’est Toi qui juges entre Tes serviteurs ce sur quoi ils divergeaient. Guide-moi, avec Ta permission, vers la vérité là où il y a eu divergence. Certes, Tu guides qui Tu veux vers le droit chemin',
      phoneticText: 'Allāhumma rabba Jibrā’īla wa-Mīkā’īla wa-Isrāfīla, fāṭira as-samāwāti wa-l-arḍ, ‘ālimal-ghaybi wash-shahādah, anta taḥkumu bayna ‘ibādika fīmā kānū fīhi yakhtalifūn, ihdinī limā akhtulifa fīhi mina al-ḥaqqi bi-idhnika, innaka tahdī man tashā’u ilā ṣirāṭin mustaqīm',
      virtue:
          'مَلَاذُكِ الْهَادِئُ عِنْدَ تَضَارُبِ النَّصَائِحِ وَتَشَتُّتِ الْفِكْرِ؛ تَلْجَئِينَ إِلَى عَالِمِ الْغَيْبِ وَالشَّهَادَةِ لِيُجَلِّيَ لَكِ وَجْهَ الْحَقِّ بِوُضُوحٍ.',
      sourceText:
          'عَنْ عَائِشَةَ رَضِيَ اللَّهُ عَنْهَا أَنَّ النَّبِيَّ ﷺ كَانَ إِذَا قَامَ مِنَ اللَّيْلِ افْتَتَحَ صَلَاتَهُ: «اللَّهُمَّ رَبَّ جِبْرَائِيلَ وَمِيكَائِيلَ وَإِسْرَافِيلَ... اهْدِنِي لِمَا اخْتُلِفَ فِيهِ مِنَ الْحَقِّ بِإِذْنِكَ، إِنَّكَ تَهْدِي مَنْ تَشَاءُ إِلَى صِرَاطٍ مُسْتَقِيمٍ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'قُولِيهَا فِي اسْتِفْتَاحِ قِيَامِ اللَّيْلِ إِنْ تَيَسَّرَ، أَوْ فِي خَلْوَةٍ هَادِئَةٍ عِنْدَ اشْتِدَادِ الْحَيْرَةِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lost_6',
      category: DhikrCategory.feelings,
      emotionTag: 'lost',
      arabicText:
          'رَبَّنَا آتِنَا مِنْ لَدُنْكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا',
      englishText:
          'Our Lord, grant us from Yourself mercy and prepare for us from our affair right guidance',
      frenchText:
          'Seigneur ! Accorde-nous de Ta part une miséricorde, et assure-nous la droiture dans notre affaire',
      phoneticText:
          'Rabbanā ātinā min ladunka raḥmatan wa-hayyi’ lanā min amrinā rashadā',
      virtue:
          'دُعَاءُ أَصْحَابِ الْكَهْفِ عِنْدَمَا ضَاقَتْ بِهِمُ السُّبُلُ؛ يَجْمَعُ بَيْنَ الرَّحْمَةِ الَّتِي تَجْبُرُ الْخَوْفَ وَالرَّشَدِ الَّذِي يُنِيرُ الطَّرِيقَ.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى عَنْ أَصْحَابِ الْكَهْفِ: {رَبَّنَا آتِنَا مِنْ لَدُنْكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا}.',
      sourceRef: 'سُورَةُ الْكَهْفِ: 10',
      practiceTip:
          'قُولِيهَا كُلَّمَا تَشَعَّبَتْ أَمَامَكِ الْخِيَارَاتُ، وَسَلِي اللَّهَ أَنْ يُهَيِّئَ لَكِ الْخَيْرَ وَيَرْضِيَكِ بِهِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lost_7',
      category: DhikrCategory.feelings,
      emotionTag: 'lost',
      arabicText: 'عَسَى رَبِّي أَنْ يَهْدِيَنِي سَوَاءَ السَّبِيلِ',
      englishText: 'Perhaps my Lord will guide me to the sound way',
      frenchText: 'J’espère que mon Seigneur me guidera vers le droit chemin',
      phoneticText: '‘Asā rabbī an yahdiyanī sawā’a as-sabīl',
      virtue:
          'تَبُثُّ فِي قَلْبِكِ حُسْنَ الظَّنِّ حِينَ تَغِيبُ الْمَعَالِمُ؛ فَمَنْ صَدَقَتْ فِي رَجَاءِ رَبِّهَا هَدَاهَا إِلَى أَقْوَمِ طَرِيقٍ.',
      sourceText:
          'قَالَهَا مُوسَى عَلَيْهِ السَّلَامُ حِينَ تَوَجَّهَ إِلَى أَرْضٍ لَا يَعْرِفُهَا: {وَلَمَّا تَوَجَّهَ تِلْقَاءَ مَدْيَنَ قَالَ عَسَى رَبِّي أَنْ يَهْدِيَنِي سَوَاءَ السَّبِيلِ}.',
      sourceRef: 'سُورَةُ الْقَصَصِ: 22',
      practiceTip:
          'رَدِّدِيهَا فِي بِدَايَةِ مَرْحَلَةٍ جَدِيدَةٍ أَوْ قَرَارٍ غَيْرِ وَاضِحٍ بِيَقِينٍ وَطُمَأْنِينَةٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lost_8',
      category: DhikrCategory.feelings,
      emotionTag: 'lost',
      arabicText:
          'اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا مَعَادِي، وَاجْعَلِ الْحَيَاةَ زِيَادَةً لِي فِي كُلِّ خَيْرٍ، وَاجْعَلِ الْمَوْتَ رَاحَةً لِي مِنْ كُلِّ شَرٍّ',
      englishText:
          'O Allah, set right my religion which is the safeguard of my affairs, set right my worldly life in which is my livelihood, set right my Hereafter to which is my return, make life an increase for me in every good, and make death a relief for me from every evil',
      frenchText:
          'Ô Allah ! Améliore ma religion qui est le garant de mes affaires, améliore ma vie ici-bas où se trouve ma subsistance, améliore mon au-delà vers lequel je retournerai, fais de la vie un accroissement de tout bien pour moi et fais de la mort un repos contre tout mal',
      phoneticText:
          'Allāhumma aṣliḥ lī dīnī alladhī huwa ‘iṣmatu amrī, wa-aṣliḥ lī dunyāya allatī fīhā ma‘āshī, wa-aṣliḥ lī ākhiratī allatī fīhā ma‘ādī, wa-j‘ali al-ḥayāta ziyādatan lī fī kulli khayr, wa-j‘ali al-mawta rāḥatan lī min kulli sharr',
      virtue:
          'يُعِيدُ تَرْتِيبَ أَوْلَوِيَّاتِكِ فِي لَحْظَةِ تَشَتُّتٍ؛ فَيَجْمَعُ صَلَاحَ الدِّينِ وَالدُّنْيَا وَالْآخِرَةِ فِي دَعْوَةٍ نَبَوِيَّةٍ وَاحِدَةٍ.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: كَانَ رَسُولُ اللَّهِ ﷺ يَقُولُ: «اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي...».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'اقْرَئِيهَا بِتَأَنٍّ حِينَ يَتَزَاحَمُ ذِهْنُكِ، لِتَتَذَكَّرِي أَنَّ صَلَاحَ دِينِكِ هُوَ أَسَاسُ ثَبَاتِكِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // Angry (غاضبة)
    Dhikr(
      id: 'feel_angry_1',
      category: DhikrCategory.feelings,
      emotionTag: 'angry',
      arabicText: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
      englishText: 'I seek refuge in Allah from Satan the outcast',
      frenchText: 'Je cherche protection auprès d’Allah contre Satan le maudit',
      phoneticText: 'A‘ūdhu billāhi min ash-shayṭān ir-rajīm',
      virtue:
          'أَسْرَعُ طَرِيقٍ لِإِطْفَاءِ شَرَارَةِ الْغَضَبِ قَبْلَ أَنْ تَخْرُجَ كَلِمَةٌ تَنْدَمِينَ عَلَيْهَا؛ تُطْفِئِينَ بِهَا الْحِدَّةَ وَتَسْتَعِيدِينَ هُدُوءَكِ.',
      sourceText:
          'عَنْ سُلَيْمَانَ بْنِ صُرَدٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: اسْتَبَّ رَجُلَانِ عِنْدَ النَّبِيِّ ﷺ، فَاشْتَدَّ غَضَبُ أَحَدِهِمَا، فَقَالَ النَّبِيُّ ﷺ: «إِنِّي لَأَعْلَمُ كَلِمَةً لَوْ قَالَهَا لَذَهَبَ عَنْهُ مَا يَجِدُ، لَوْ قَالَ: أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'إِنْ كُنْتِ وَاقِفَةً فَاجْلِسِي، وَخُذِي نَفَسًا هَادِئًا، وَقُولِيهَا قَبْلَ أَنْ تُجِيبِي أَوْ تَكْتُبِي.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_angry_2',
      category: DhikrCategory.feelings,
      emotionTag: 'angry',
      arabicText:
          'اللَّهُمَّ اغْفِرْ لِي ذَنْبِي، وَأَذْهِبْ غَيْظَ قَلْبِي، وَأَجِرْنِي مِنَ الشَّيْطَانِ',
      englishText:
          'O Allah, forgive my sin, remove the anger of my heart, and protect me from Satan',
      frenchText:
          'Ô Allah ! Pardonne mes péchés, dissipe la colère de mon cœur et protège-moi de Satan',
      phoneticText: 'Allāhumma ighfir lī dhanbī, wa-adhhib ghayẓa qalbī, wa-ajirnī mina ash-shayṭān',
      virtue:
          'يُدَاوِي جَمْرَةَ الْغَيْظِ فِي الصَّدْرِ بَدَلًا مِنْ كَتْمِهَا أَوْ إِخْرَاجِهَا أَذًى؛ فَتَسْأَلِينَ اللَّهَ الْمَغْفِرَةَ وَالسَّكِينَةَ لِيَبْرُدَ قَلْبُكِ.',
      sourceText:
          'أَوْرَدَهُ ابْنُ السُّنِّيِّ فِي «عَمَلِ الْيَوْمِ وَاللَّيْلَةِ» وَغَيْرُهُ فِي دُعَاءِ سُكُونِ الْغَضَبِ: «اللَّهُمَّ اغْفِرْ لِي ذَنْبِي، وَأَذْهِبْ غَيْظَ قَلْبِي، وَأَجِرْنِي مِنَ الشَّيْطَانِ».',
      sourceRef: 'أَوْرَدَهُ ابْنُ السُّنِّيِّ',
      practiceTip:
          'اصْمُتِي لِعَشْرِ ثَوَانٍ وَأَنْتِ تُرَدِّدِينَهَا، ثُمَّ تَكَلَّمِي بِمَا يُرْضِي اللَّهَ وَيَحْفَظُ كَرَامَتَكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_angry_3',
      category: DhikrCategory.feelings,
      emotionTag: 'angry',
      arabicText:
          'اللَّهُمَّ رَبَّ النَّبِيِّ مُحَمَّدٍ اغْفِرْ لِي ذَنْبِي وَأَذْهِبْ غَيْظَ قَلْبِي وَأَعِذْنِي مِنْ مُضِلَّاتِ الْفِتَنِ',
      englishText:
          'O Allah, Lord of the Prophet Muhammad, forgive my sin, remove the anger of my heart, and protect me from the misleading trials',
      frenchText:
          'Ô Allah ! Seigneur du Prophète Muhammad, pardonne mon péché, dissipe la colère de mon cœur et protège-moi des épreuves qui égarent',
      phoneticText: 'Allāhumma rabba an-nabiyyi Muḥammad ighfir lī dhanbī wa-adhhib ghayẓa qalbī wa-a‘idhnī min muḍillāti al-fitan',
      virtue:
          'دُعَاءٌ خَاصٌّ أَهْدَاهُ النَّبِيُّ ﷺ لِزَوْجِهِ أُمِّ سَلَمَةَ رَضِيَ اللَّهُ عَنْهَا؛ يُعِينُكِ عَلَى حِفْظِ لُطْفِكِ وَسَلَامَتِكِ النَّفْسِيَّةِ حِينَ يَشْتَدُّ الِانْفِعَالُ.',
      sourceText:
          'عَنْ أُمِّ سَلَمَةَ رَضِيَ اللَّهُ عَنْهَا قَالَتْ: يَا رَسُولَ اللَّهِ عَلِّمْنِي دَعْوَةً أَدْعُو بِهَا لِنَفْسِي، قَالَ: «قُولِي: اللَّهُمَّ رَبَّ النَّبِيِّ مُحَمَّدٍ اغْفِرْ لِي ذَنْبِي، وَأَذْهِبْ غَيْظَ قَلْبِي، وَأَعِذْنِي مِنْ مُضِلَّاتِ الْفِتَنِ».',
      sourceRef: 'رَوَاهُ أَحْمَدُ',
      practiceTip:
          'تَذَكَّرِي أَنَّهَا دَعْوَةٌ خَاصَّةٌ عَلَّمَهَا النَّبِيُّ ﷺ لِأُمِّ سَلَمَةَ؛ رَدِّدِيهَا بِرِفْقٍ لِتَسْكُنَ نَفْسُكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_angry_4',
      category: DhikrCategory.feelings,
      emotionTag: 'angry',
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ كَلِمَةَ الْحَقِّ فِي الْغَضَبِ وَالرِّضَا',
      englishText:
          'O Allah, I ask You for the word of truth in anger and in pleasure',
      frenchText:
          'Ô Allah ! Je Te demande la parole de vérité dans la colère comme dans la satisfaction',
      phoneticText: 'Allāhumma innī as’aluka kalimata al-ḥaqqi fī al-ghaḍabi wa-r-riḍā',
      virtue:
          'يُرَبِّي فِيكِ قُوَّةَ الْحِكْمَةِ وَالْعَدْلِ؛ حَتَّى لَا يُنْطِقَكِ الْغَضَبُ بِظُلْمٍ وَلَا يُجَارِيكِ الرِّضَا عَلَى بَاطِلٍ، فَيَبْقَى قَوْلُكِ نَقِيًّا مُتَّزِنًا.',
      sourceText:
          'عَنْ عَمَّارِ بْنِ يَاسِرٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ كَانَ يَدْعُو بِهَذِهِ الدَّعَوَاتِ: «... وَأَسْأَلُكَ كَلِمَةَ الْحَقِّ فِي الرِّضَا وَالْغَضَبِ».',
      sourceRef: 'رَوَاهُ النَّسَائِيُّ وَأَحْمَدُ',
      practiceTip:
          'قَبْلَ مُحَادَثَةٍ صَعْبَةٍ أَوْ مُعَاتَبَةٍ، قُولِيهَا لِتُقَوِّيَ فِي قَلْبِكِ الْعَدْلَ وَاللُّطْفَ وَالصِّدْقَ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_angry_5',
      category: DhikrCategory.feelings,
      emotionTag: 'angry',
      arabicText:
          'اللَّهُمَّ قِنِي شَرَّ نَفْسِي، وَاعْزِمْ لِي عَلَى أَرْشَدِ أَمْرِي',
      englishText:
          'O Allah, protect me from the evil of myself and confirm for me the most guided course of my affairs',
      frenchText:
          'Ô Allah ! Protège-moi contre mon propre mal, et affermis-moi pour suivre la voie la plus droite',
      phoneticText: 'Allāhumma qinī sharra nafsī, wa-a‘zim lī ‘alā arshadi amrī',
      virtue:
          'وَقْفَةُ شَجَاعَةٍ أَمَامَ النَّفْسِ حِينَ تَثُورُ؛ تَطْلُبِينَ مِنَ اللَّهِ أَنْ يَرْشُدَكِ إِلَى أَحْكَمِ تَصَرُّفٍ يَحْفَظُ قَلْبَكِ وَعَلَاقَاتِكِ.',
      sourceText:
          'عَنْ حُصَيْنِ بْنِ عُبَيْدٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ قَالَ لَهُ حِينَ أَسْلَمَ: «قُلِ: اللَّهُمَّ قِنِي شَرَّ نَفْسِي، وَاعْزِمْ لِي عَلَى أَرْشَدِ أَمْرِي».',
      sourceRef: 'رَوَاهُ أَحْمَدُ',
      practiceTip:
          'اخْتَارِي خُطْوَةً وَاحِدَةً حَكِيمَةً وَهَادِئَةً بَعْدَ قَوْلِهَا بَدَلًا مِنَ الرَّدِّ الْفَوْرِيِّ تَحْتَ الِانْفِعَالِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_angry_6',
      category: DhikrCategory.feelings,
      emotionTag: 'angry',
      arabicText:
          'رَبِّ أَعُوذُ بِكَ مِنْ هَمَزَاتِ الشَّيَاطِينِ، وَأَعُوذُ بِكَ رَبِّ أَنْ يَحْضُرُونِ',
      englishText:
          'My Lord, I seek refuge in You from the incitements of the devils, and I seek refuge in You, my Lord, lest they be present with me',
      frenchText:
          'Seigneur ! Je cherche protection auprès de Toi contre les excitations des démons, et je cherche protection auprès de Toi, Seigneur, contre leur présence auprès de moi',
      phoneticText:
          'Rabbi a‘ūdhu bika min hamazāti ash-shayāṭīn, wa-a‘ūdhu bika rabbi an yaḥḍurūn',
      virtue:
          'تَقْطَعُ وَسْوَسَةَ الشَّيْطَانِ الَّتِي تُؤَجِّجُ الْغَضَبَ وَتُعَظِّمُ الْخِلَافَ، فَتَحْفَظِينَ حِلْمَكِ وَكَلِمَاتِكِ.',
      sourceText:
          'أَمَرَ اللَّهُ نَبِيَّهُ ﷺ أَنْ يَقُولَ: {وَقُلْ رَبِّ أَعُوذُ بِكَ مِنْ هَمَزَاتِ الشَّيَاطِينِ * وَأَعُوذُ بِكَ رَبِّ أَنْ يَحْضُرُونِ}.',
      sourceRef: 'سُورَةُ الْمُؤْمِنُونَ: 97–98',
      practiceTip:
          'قُولِيهَا عِنْدَ أَوَّلِ شُعُورٍ بِالِاسْتِفْزَازِ قَبْلَ أَنْ يَتَصَاعَدَ الْغَضَبُ فِي صَدْرِكِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_angry_7',
      category: DhikrCategory.feelings,
      emotionTag: 'angry',
      arabicText:
          'اللَّهُمَّ آتِ نَفْسِي تَقْوَاهَا، وَزَكِّهَا أَنْتَ خَيْرُ مَنْ زَكَّاهَا، أَنْتَ وَلِيُّهَا وَمَوْلَاهَا',
      englishText:
          'O Allah, grant my soul its piety and purify it, for You are the best of those who purify it. You are its Guardian and its Master',
      frenchText:
          'Ô Allah ! Accorde à mon âme sa piété et purifie-la, car Tu es le meilleur à pouvoir la purifier. Tu es son Protecteur et son Maître',
      phoneticText:
          'Allāhumma āti nafsī taqwāhā, wa-zakkihā anta khayru man zakkāhā, anta waliyyuhā wa-mawlāhā',
      virtue:
          'تُرَبِّي النَّفْسَ عَلَى السَّكِينَةِ وَضَبْطِ الِانْفِعَالِ؛ فَتَسْأَلِينَ اللَّهَ تَزْكِيَةً تُخَمِّدُ حِدَّةَ الطَّبْعِ وَتُبْدِلُهَا رِفْقًا.',
      sourceText:
          'عَنْ زَيْدِ بْنِ أَرْقَمَ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ كَانَ يَقُولُ: «اللَّهُمَّ آتِ نَفْسِي تَقْوَاهَا، وَزَكِّهَا أَنْتَ خَيْرُ مَنْ زَكَّاهَا، أَنْتَ وَلِيُّهَا وَمَوْلَاهَا».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'رَدِّدِيهَا بَعْدَ هُدُوءِ الْمَوْقِفِ لِتُطَهِّرِي قَلْبَكِ مِنْ بَقَايَا الْغَيْظِ وَالْعَتَبِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_angry_8',
      category: DhikrCategory.feelings,
      emotionTag: 'angry',
      arabicText:
          'اللَّهُمَّ اهْدِنِي لِأَحْسَنِ الْأَخْلَاقِ لَا يَهْدِي لِأَحْسَنِهَا إِلَّا أَنْتَ، وَاصْرِفْ عَنِّي سَيِّئَهَا لَا يَصْرِفُ عَنِّي سَيِّئَهَا إِلَّا أَنْتَ',
      englishText:
          'O Allah, guide me to the best of manners, for none can guide to the best of them except You; and turn away from me bad manners, for none can turn them away except You',
      frenchText:
          'Ô Allah ! Guide-moi vers les meilleurs comportements, car nul ne guide vers les meilleurs si ce n’est Toi ; et écarte de moi les mauvais, car nul ne les écarte si ce n’est Toi',
      phoneticText:
          'Allāhumma ihdinī li-aḥsani al-akhlāqi lā yahdī li-aḥsanihā illā ant, wa-ṣrif ‘annī sayyi’ahā lā yaṣrifu ‘annī sayyi’ahā illā ant',
      virtue:
          'تُذَكِّرُكِ بِأَنَّ الْحِلْمَ وَحُسْنَ الْخُلُقِ هِدَايَةٌ مِنَ اللَّهِ، فَتَطْلُبِينَ مِنْهُ عَوْنًا لِتَكُونِي أَرْفَقَ وَأَحْكَمَ عِنْدَ الْغَضَبِ.',
      sourceText:
          'عَنْ عَلِيِّ بْنِ أَبِي طَالِبٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ كَانَ يَقُولُ فِي دُعَاءِ اسْتِفْتَاحِ الصَّلَاةِ: «... وَاهْدِنِي لِأَحْسَنِ الْأَخْلَاقِ لَا يَهْدِي لِأَحْسَنِهَا إِلَّا أَنْتَ، وَاصْرِفْ عَنِّي سَيِّئَهَا لَا يَصْرِفُ عَنِّي سَيِّئَهَا إِلَّا أَنْتَ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'اسْتَشْعِرِي أَنَّ اللَّطْفَ عِنْدَ الْقُدْرَةِ عَلَى الْغَضَبِ صَدَقَةٌ وَعِزَّةٌ لِقَلْبِكِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // Lonely (وحيدة)
    Dhikr(
      id: 'feel_lonely_1',
      category: DhikrCategory.feelings,
      emotionTag: 'lonely',
      arabicText: 'رَبِّ لَا تَذَرْنِي فَرْدًا وَأَنْتَ خَيْرُ الْوَارِثِينَ',
      englishText:
          'My Lord, do not leave me alone [with no heir], while You are the best of inheritors',
      frenchText:
          'Seigneur ! Ne me laisse pas seul(e), alors que Tu es le meilleur des héritiers',
      phoneticText: 'Rabbi lā tadharnī fardan wa-anta khayru al-wārithīn',
      virtue:
          'يُعَلِّمُكِ أَنَّ الْأُنْسَ الْحَقِيقِيَّ يَبْدَأُ حِينَ تَشْكِينَ وَحْدَتَكِ لِلَّهِ؛ فَلَا تَبْقَى رُوحُكِ فَرْدًا مَعَ لُطْفِ خَالِقِهَا وَقُرْبِهِ.',
      sourceText:
          'دُعَاءُ نَبِيِّ اللَّهِ زَكَرِيَّا عَلَيْهِ السَّلَامُ فِي كِتَابِ اللَّهِ: {وَزَكَرِيَّا إِذْ نَادَى رَبَّهُ رَبِّ لَا تَذَرْنِي فَرْدًا وَأَنْتَ خَيْرُ الْوَارِثِينَ}، فَاسْتَجَابَ اللَّهُ لَهُ.',
      sourceRef: 'سُورَةُ الْأَنْبِيَاءِ: 89',
      practiceTip:
          'تَحَدَّثِي مَعَ اللَّهِ عَنْ شُعُورِ الْوَحْدَةِ بِصِدْقٍ كَمَا تَتَحَدَّثِينَ مَعَ أَقْرَبِ قَلْبٍ، ثُمَّ رَدِّدِي الْآيَةَ بِهُدُوءٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lonely_2',
      category: DhikrCategory.feelings,
      emotionTag: 'lonely',
      arabicText: 'رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ',
      englishText:
          'My Lord, indeed I am, for whatever good You would send down to me, in need',
      frenchText:
          'Seigneur ! J’ai vraiment besoin de tout bien que Tu feras descendre vers moi',
      phoneticText: 'Rabbi innī limā anzalta ilayya min khayrin faqīr',
      virtue:
          'يَمْلَأُ فَرَاغَ الْقَلْبِ رَجَاءً وَثِقَةً؛ تَعْتَرِفِينَ بِحَاجَتِكِ بِلُطْفٍ فَيَفْتَحُ اللَّهُ لَكِ أَبْوَابَ الْخَيْرِ وَالصُّحْبَةِ الطَّيِّبَةِ مِنْ حَيْثُ لَا تَحْتَسِبِينَ.',
      sourceText:
          'قَالَهَا مُوسَى عَلَيْهِ السَّلَامُ وَهُوَ غَرِيبٌ وَحِيدٌ فَأَوَى إِلَى الظِّلِّ: {رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ}، فَبَدَّلَ اللَّهُ وَحْدَتَهُ أَمْنًا وَأُسْرَةً.',
      sourceRef: 'سُورَةُ الْقَصَصِ: 24',
      practiceTip:
          'رَدِّدِيهَا كُلَّمَا أَحْسَسْتِ بِالْحَاجَةِ لِدِفْءٍ أَوْ سَنَدٍ؛ وَانْتَظِرِي فَضْلَ اللَّهِ بِحُسْنِ ظَنٍّ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lonely_3',
      category: DhikrCategory.feelings,
      emotionTag: 'lonely',
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ حُبَّكَ، وَحُبَّ مَنْ يُحِبُّكَ، وَالْعَمَلَ الَّذِي يُبَلِّغُنِي حُبَّكَ',
      englishText:
          'O Allah, I ask You for Your love, the love of those who love You, and the deed that will bring me Your love',
      frenchText:
          'Ô Allah ! Je Te demande Ton amour, l’amour de ceux qui T’aiment et l’œuvre qui me fait atteindre Ton amour',
      phoneticText:
          'Allāhumma innī as’aluka ḥubbaka, wa-ḥubba man yuḥibbuka, wa-l-‘amala alladhī yuballighunī ḥubbak',
      virtue:
          'يُعَوِّضُ قَلْبَكِ عَنْ جَفَاءِ الْخَلْقِ بِأُنْسِ الْخَالِقِ، وَيَجْمَعُكِ بِالْقُلُوبِ الصَّادِقَةِ الَّتِي تَأْخُذُ بِيَدِكِ إِلَى الْخَيْرِ.',
      sourceText:
          'عَنْ أَبِي الدَّرْدَاءِ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ كَانَ يَقُولُ فِي دُعَائِهِ: «اللَّهُمَّ إِنِّي أَسْأَلُكَ حُبَّكَ، وَحُبَّ مَنْ يُحِبُّكَ، وَالْعَمَلَ الَّذِي يُبَلِّغُنِي حُبَّكَ».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ',
      practiceTip:
          'قُولِيهَا وَانْوِي التَّقَرُّبَ بِعَمَلٍ صَالِحٍ صَغِيرٍ تُحِبِّينَهُ، فَيَأْنَسَ قَلْبُكِ بِمَحَبَّةِ اللَّهِ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lonely_4',
      category: DhikrCategory.feelings,
      emotionTag: 'lonely',
      arabicText: 'رَبِّ ابْنِ لِي عِنْدَكَ بَيْتًا فِي الْجَنَّةِ',
      englishText:
          'My Lord, build for me near You a house in Paradise',
      frenchText:
          'Seigneur ! Construis-moi auprès de Toi une demeure au Paradis',
      phoneticText: 'Rabbi ibni lī ‘indaka baytan fī al-jannah',
      virtue:
          'يَرْفَعُ نَظَرَ قَلْبِكِ مِنَ الْوَحْشَةِ الْعَابِرَةِ إِلَى الْجِوَارِ الْأَعْظَمِ؛ فَطَلَبَتْ «عِنْدَكَ» قَبْلَ «الْبَيْتِ» لِأَنَّ الْقُرْبَ مِنَ اللَّهِ هُوَ السَّكِينَةُ.',
      sourceText:
          'دُعَاءُ امْرَأَةِ فِرْعَوْنَ رَضِيَ اللَّهُ عَنْهَا حِينَ اسْتَأْنَسَتْ بِرَبِّهَا: {رَبِّ ابْنِ لِي عِنْدَكَ بَيْتًا فِي الْجَنَّةِ}.',
      sourceRef: 'سُورَةُ التَّحْرِيمِ: 11',
      practiceTip:
          'تَأَمَّلِي كَلِمَةَ «عِنْدَكَ» فِي هُدُوءٍ، وَاسْتَشْعِرِي أَنَّكِ قَرِيبَةٌ مِنْ رَحْمَتِهِ مَهْمَا خَلَا حَوْلَكِ الْمَكَانُ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lonely_5',
      category: DhikrCategory.feelings,
      emotionTag: 'lonely',
      arabicText:
          'رَبِّ أَنْزِلْنِي مُنْزَلًا مُبَارَكًا وَأَنْتَ خَيْرُ الْمُنْزِلِينَ',
      englishText:
          'My Lord, let me land at a blessed landing place, and You are the best to accommodate',
      frenchText:
          'Seigneur ! Fais-moi descendre en un lieu béni, car Tu es le meilleur pour accueillir',
      phoneticText:
          'Rabbi anzilnī munzalan mubārakan wa-anta khayru al-munzilīn',
      virtue:
          'تَبْعَثُ الدِّفْءَ فِي الْقَلْبِ عِنْدَ الْغُرْبَةِ أَوِ الِانْتِقَالِ أَوْ الشُّعُورِ بِالِانْعِزَالِ؛ فَأَيْنَمَا حَلَلْتِ كَانَتْ بَرَكَةُ اللَّهِ وَسَكِينَتُهُ رَفِيقَتَكِ.',
      sourceText:
          'قَالَ اللَّهُ تَعَالَى عَلَى لِسَانِ نُوحٍ عَلَيْهِ السَّلَامُ: {وَقُلْ رَبِّ أَنْزِلْنِي مُنْزَلًا مُبَارَكًا وَأَنْتَ خَيْرُ الْمُنْزِلِينَ}.',
      sourceRef: 'سُورَةُ الْمُؤْمِنُونَ: 29',
      practiceTip:
          'قُولِيهَا إِذَا أَحْسَسْتِ بِغُرْبَةٍ فِي مَكَانٍ جَدِيدٍ أَوْ بَيْنَ أُنَاسٍ لَا تَأْلَفِينَهُمْ بَعْدُ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lonely_6',
      category: DhikrCategory.feelings,
      emotionTag: 'lonely',
      arabicText:
          'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
      englishText:
          'Our Lord, grant us from among our spouses and offspring comfort to our eyes and make us a leader for the righteous',
      frenchText:
          'Seigneur ! Accorde-nous en nos époux et nos descendants la joie des yeux, et fais de nous un guide pour les pieux',
      phoneticText:
          'Rabbanā hab lanā min azwājinā wa-dhurriyyātinā qurrata a‘yunin wa-j‘alnā lil-muttaqīna imāmā',
      virtue:
          'تَمْلَأُ قَلْبَكِ رَجَاءً بِدِفْءِ الْمَوَدَّةِ وَالصُّحْبَةِ الصَّالِحَةِ؛ فَتَسْأَلِينَ اللَّهَ بَيْتًا وَأُسْرَةً تَسْكُنُ إِلَيْهَا عَيْنُكِ وَرُوحُكِ.',
      sourceText:
          'مِنْ دُعَاءِ عِبَادِ الرَّحْمَنِ فِي الْقُرْآنِ الْكَرِيمِ: {وَالَّذِينَ يَقُولُونَ رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا}.',
      sourceRef: 'سُورَةُ الْفُرْقَانِ: 74',
      practiceTip:
          'ادْعِي بِهَا بِيَقِينٍ لِنَفْسِكِ وَلِأَهْلِكِ، وَاسْأَلِي اللَّهَ الْمَوَدَّةَ وَالرَّحْمَةَ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_lonely_7',
      category: DhikrCategory.feelings,
      emotionTag: 'lonely',
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ لَذَّةَ النَّظَرِ إِلَى وَجْهِكَ، وَالشَّوْقَ إِلَى لِقَائِكَ، فِي غَيْرِ ضَرَّاءَ مُضِرَّةٍ، وَلَا فِتْنَةٍ مُضِلَّةٍ',
      englishText:
          'O Allah, I ask You for the delight of looking at Your Face and the longing to meet You, without any harmful distress or misleading trial',
      frenchText:
          'Ô Allah ! Je Te demande la délice de contempler Ton Visage et le désir ardent de Te rencontrer, sans épreuve nuisible ni tentation qui égare',
      phoneticText:
          'Allāhumma innī as’aluka ladhdhata an-naẓari ilā wajhik, wa-sh-shawqa ilā liqā’ik, fī ghayri ḍarrā’a muḍirrah, wa-lā fitnatin muḍillah',
      virtue:
          'تَسْمُو بِقَلْبِكِ فَوْقَ وَحْشَةِ الدُّنْيَا إِلَى أَعْظَمِ أُنْسٍ وَأَرْفَعِ شَوْقٍ؛ فَتَسْتَشْعِرِينَ أَنَّ أَقْرَبَ الْأُنْسِ هُوَ الشَّوْقُ إِلَى اللَّهِ.',
      sourceText:
          'عَنْ عَمَّارِ بْنِ يَاسِرٍ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ ﷺ كَانَ يَدْعُو: «... وَأَسْأَلُكَ لَذَّةَ النَّظَرِ إِلَى وَجْهِكَ، وَالشَّوْقَ إِلَى لِقَائِكَ، فِي غَيْرِ ضَرَّاءَ مُضِرَّةٍ، وَلَا فِتْنَةٍ مُضِلَّةٍ».',
      sourceRef: 'رَوَاهُ النَّسَائِيُّ وَأَحْمَدُ',
      practiceTip:
          'قُولِيهَا فِي سُجُودٍ هَادِئٍ وَأَنْتِ تَسْتَحْضِرِينَ كَرَمَ اللَّهِ وَقُرْبَهُ مِنْ قَلْبِكِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // Regret / Repentance (نادمة)
    Dhikr(
      id: 'feel_regret_1',
      category: DhikrCategory.feelings,
      emotionTag: 'regret',
      arabicText:
          'رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
      englishText:
          'Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy upon us, we will surely be among the losers',
      frenchText:
          'Seigneur ! Nous nous sommes fait tort à nous-mêmes. Et si Tu ne nous pardonnes pas et ne nous fais pas miséricorde, nous serons certainement du nombre des perdants',
      phoneticText:
          'Rabbanā ẓalamnā anfusanā wa-in lam taghfir lanā wa-tarḥamnā la-nakūnanna mina al-khāsirīn',
      virtue:
          'بَابُ الرُّجُوعِ الْأَوَّلُ فِي الْقُرْآنِ؛ يُطَهِّرُ نَدَمَكِ مِنَ الْيَأْسِ وَيُحَوِّلُهُ إِلَى تَوْبَةٍ صَادِقَةٍ مَقْبُولَةٍ بِإِذْنِ اللَّهِ.',
      sourceText:
          'كَلِمَاتُ التَّوْبَةِ الَّتِي دَعَا بِهَا آدَمُ وَحَوَّاءُ عَلَيْهِمَا السَّلَامُ: {قَالَا رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ}.',
      sourceRef: 'سُورَةُ الْأَعْرَافِ: 23',
      practiceTip:
          'بَعْدَ أَنْ تَقُولِيهَا بِصِدْقٍ، تَوَقَّفِي عَنْ لَوْمِ نَفْسِكِ؛ فَنَدَمُكِ الصَّادِقُ بِدَايَةُ رَحْمَةٍ لَا نِهَايَةُ طَرِيقٍ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_regret_2',
      category: DhikrCategory.feelings,
      emotionTag: 'regret',
      arabicText:
          'اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا، وَلَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ، فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ، وَارْحَمْنِي، إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ',
      englishText:
          'O Allah, I have greatly wronged myself, and none forgives sins except You. So grant me forgiveness from Yourself and have mercy on me; indeed You are the Forgiving, the Merciful',
      frenchText:
          'Ô Allah ! Je me suis fait un grand tort à moi-même, et nul ne pardonne les péchés si ce n’est Toi. Accorde-moi donc un pardon venant de Toi et fais-moi miséricorde, car Tu es le Pardonneur, le Miséricordieux',
      phoneticText:
          'Allāhumma innī ẓalamtu nafsī ẓulman kathīran, wa-lā yaghfiru adh-dhunūba illā ant, fa-ghfir lī maghfiratan min ‘indika wa-rḥamnī, innaka anta al-ghafūru ar-raḥīm',
      virtue:
          'يُعِيدُ لِقَلْبِكِ الثِّقَةَ فِي أَنَّ الْبَابَ مَفْتُوحٌ مَهْمَا كَثُرَ التَّقْصِيرُ؛ فَمَغْفِرَةُ اللَّهِ الْغَفُورِ الرَّحِيمِ تَسَعُ كُلَّ عَثْرَةٍ.',
      sourceText:
          'عَنْ أَبِي بَكْرٍ الصِّدِّيقِ رَضِيَ اللَّهُ عَنْهُ أَنَّهُ قَالَ لِرَسُولِ اللَّهِ ﷺ: عَلِّمْنِي دُعَاءً أَدْعُو بِهِ فِي صَلَاتِي، فَعَلَّمَهُ هَذَا الدُّعَاءَ.',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ وَمُسْلِمٌ',
      practiceTip:
          'قُولِيهَا قَبْلَ السَّلَامِ فِي صَلَاتِكِ أَوْ فِي سُجُودِكِ، بِقَلْبٍ مُنْكَسِرٍ مَمْلُوءٍ بِالْأَمَلِ فِي عَفْوِهِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_regret_3',
      category: DhikrCategory.feelings,
      emotionTag: 'regret',
      arabicText:
          'اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ، دِقَّهُ وَجِلَّهُ، وَأَوَّلَهُ وَآخِرَهُ، وَعَلَانِيَتَهُ وَسِرَّهُ',
      englishText:
          'O Allah, forgive all my sins, the small and the great, the first and the last, the open and the secret',
      frenchText:
          'Ô Allah ! Pardonne-moi tous mes péchés, petits et grands, premiers et derniers, apparents et cachés',
      phoneticText:
          'Allāhumma ighfir lī dhanbī kullahu, diqqahu wa-jillahu, wa-awwalahu wa-ākhirahu, wa-‘alāniyatahu wa-sirrah',
      virtue:
          'دُعَاءٌ شَامِلٌ يُطَهِّرُ الذَّاكِرَةَ مِنَ التَّفَاصِيلِ الَّتِي تُؤْلِمُكِ، صَغِيرِهَا وَكَبِيرِهَا، فَتَبْدَئِينَ صَفْحَةً بَيْضَاءَ نَقِيَّةً.',
      sourceText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ ﷺ كَانَ يَقُولُ فِي سُجُودِهِ: «اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ، دِقَّهُ وَجِلَّهُ، وَأَوَّلَهُ وَآخِرَهُ، وَعَلَانِيَتَهُ وَسِرَّهُ».',
      sourceRef: 'رَوَاهُ مُسْلِمٌ',
      practiceTip:
          'رَدِّدِيهَا فِي سُجُودِكِ الْقَادِمِ بِتَمَهُّلٍ، وَاشْعُرِي بِالْخِفَّةِ وَأَنْتِ تُسَلِّمِينَ كُلَّ مَا أَثْقَلَكِ إِلَيْهِ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_regret_4',
      category: DhikrCategory.feelings,
      emotionTag: 'regret',
      arabicText:
          'رَبِّ اغْفِرْ لِي وَتُبْ عَلَيَّ، إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ',
      englishText:
          'My Lord, forgive me and accept my repentance; indeed You are the Accepting of Repentance, the Merciful',
      frenchText:
          'Seigneur ! Pardonne-moi et accepte mon repentir, car Tu es Celui qui accepte le repentir, le Miséricordieux',
      phoneticText:
          'Rabbi ighfir lī wa-tub ‘alayya, innaka anta at-tawwābu ar-raḥīm',
      virtue:
          'يُعَوِّدُ قَلْبَكِ عَلَى سُرْعَةِ الرُّجُوعِ بِلَا تَرَدُّدٍ؛ فَكُلَّمَا عَثَرْتِ ذَكَرْتِ أَنَّ اللَّهَ هُوَ التَّوَّابُ الَّذِي يُحِبُّ عَوْدَتَكِ.',
      sourceText:
          'عَنِ ابْنِ عُمَرَ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: إِنْ كُنَّا لَنَعُدُّ لِرَسُولِ اللَّهِ ﷺ فِي الْمَجْلِسِ الْوَاحِدِ مِائَةَ مَرَّةٍ: «رَبِّ اغْفِرْ لِي وَتُبْ عَلَيَّ إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'رَدِّدِيهَا فِي مَجْلِسٍ هَادِئٍ وَأَنْتِ تَنْوِينَ خُطْوَةً وَاحِدَةً جَمِيلَةً تُقَرِّبُكِ مِنَ اللَّهِ الْيَوْمَ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_regret_5',
      category: DhikrCategory.feelings,
      emotionTag: 'regret',
      arabicText:
          'رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا وَثَبِّتْ أَقْدَامَنَا',
      englishText:
          'Our Lord, forgive us our sins and the excess committed in our affairs and plant firmly our feet',
      frenchText:
          'Seigneur ! Pardonne-nous nos péchés ainsi que nos excès dans nos comportements, et affermis nos pas',
      phoneticText:
          'Rabbanā ighfir lanā dhunūbanā wa-isrāfanā fī amrinā wa-thabbit aqdāmanā',
      virtue:
          'تَجْمَعُ بَيْنَ طَلَبِ مَحْوِ التَّقْصِيرِ الْمَاضِي وَطَلَبِ الثَّبَاتِ فِي الْقَادِمِ؛ فَلَا يُقَيِّدُكِ النَّدَمُ بَلْ يُقَوِّي خُطْوَتَكِ.',
      sourceText:
          'مِنْ دُعَاءِ عِبَادِ اللَّهِ الصَّابِرِينَ فِي الْقُرْآنِ: {رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا وَثَبِّتْ أَقْدَامَنَا وَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ}.',
      sourceRef: 'سُورَةُ آلِ عِمْرَانَ: 147',
      practiceTip:
          'بَعْدَ أَنْ تَسْأَلِي الْمَغْفِرَةَ، اسْأَلِي الثَّبَاتَ عَلَى خُطْوَةٍ جَدِيدَةٍ تَبْدَئِينَهَا الْيَوْمَ.',
      practiceIsSunnah: false,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_regret_6',
      category: DhikrCategory.feelings,
      emotionTag: 'regret',
      arabicText:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
      englishText:
          'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant, and I abide by Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favor upon me and I acknowledge my sin, so forgive me, for none forgives sins except You',
      frenchText:
          'Ô Allah ! Tu es mon Seigneur, il n’y a de divinité que Toi. C’est Toi qui m’as créé et je suis Ton serviteur. Je suis Ton engagement et Ta promesse autant que je le puis. Je me réfugie auprès de Toi contre le mal de ce que j’ai fait. Je reconnais Tes bienfaits envers moi et je reconnais mon péché. Pardonne-moi donc, car nul ne pardonne les péchés si ce n’est Toi',
      phoneticText:
          'Allāhumma anta rabbī lā ilāha illā ant, khalaqtanī wa-anā ‘abduk, wa-anā ‘alā ‘ahdika wa-wa‘dika mā astaṭa‘t, a‘ūdhu bika min sharri mā ṣana‘t, abū’u laka bi-ni‘matika ‘alayy, wa-abū’u bi-dhanbī fa-ghfir lī fa-innahu lā yaghfiru adh-dhunūba illā ant',
      virtue:
          'سَيِّدُ الِاسْتِغْفَارِ وَأَجْمَعُهُ لِمَعَانِي التَّوْبَةِ؛ يُطَهِّرُ نَدَمَكِ بِالِاعْتِرَافِ بِالنِّعْمَةِ وَالرَّجَاءِ الْوَاسِعِ فِي مَغْفِرَةِ الرَّبِّ الْكَرِيمِ.',
      sourceText:
          'عَنْ شَدَّادِ بْنِ أَوْسٍ رَضِيَ اللَّهُ عَنْهُ عَنِ النَّبِيِّ ﷺ: «سَيِّدُ الِاسْتِغْفَارِ أَنْ تَقُولَ: اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ... فَمَنْ قَالَهَا مِنَ النَّهَارِ مُوقِنًا بِهَا، فَمَاتَ مِنْ يَوْمِهِ قَبْلَ أَنْ يُمْسِيَ، فَهُوَ مِنْ أَهْلِ الْجَنَّةِ، وَمَنْ قَالَهَا مِنَ اللَّيْلِ وَهُوَ مُوقِنٌ بِهَا، فَمَاتَ قَبْلَ أَنْ يُصْبِحَ، فَهُوَ مِنْ أَهْلِ الْجَنَّةِ».',
      sourceRef: 'رَوَاهُ الْبُخَارِيُّ',
      practiceTip:
          'اقْرَئِيهَا بِقَلْبٍ مُوقِنٍ صَبَاحًا وَمَسَاءً وَكُلَّمَا أَثْقَلَكِ النَّدَمُ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'feel_regret_7',
      category: DhikrCategory.feelings,
      emotionTag: 'regret',
      arabicText: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
      englishText:
          'O Allah, indeed You are Pardoning and love to pardon, so pardon me',
      frenchText:
          'Ô Allah ! Tu es certes Celui qui efface les péchés et Tu aimes pardonner, alors pardonne-moi',
      phoneticText: 'Allāhumma innaka ‘afuwwun tuḥibbu al-‘afwa fa-‘fu ‘annī',
      virtue:
          'تُذَكِّرُكِ بِاسْمِ اللَّهِ الْعَفُوِّ الَّذِي لَا يَسْتُرُ الذَّنْبَ فَحَسْبُ، بَلْ يَمْحُو أَثَرَهُ وَيُحِبُّ أَنْ يَعْفُوَ عَنْ عِبَادِهِ.',
      sourceText:
          'عَنْ عَائِشَةَ رَضِيَ اللَّهُ عَنْهَا أَنَّهَا قَالَتْ: يَا رَسُولَ اللَّهِ، أَرَأَيْتَ إِنْ عَلِمْتُ أَيَّ لَيْلَةٍ لَيْلَةُ الْقَدْرِ مَا أَقُولُ فِيهَا؟ قَالَ: «قُولِي: اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي».',
      sourceRef: 'رَوَاهُ التِّرْمِذِيُّ وَابْنُ مَاجَهْ',
      practiceTip:
          'قُولِيهَا بِرَجَاءٍ هَادِئٍ حِينَ يُؤْلِمُكِ تَذَكُّرُ الزَّلَّةِ، فَاللَّهُ يُحِبُّ الْعَفْوَ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // --- أذكار الخروج من المنزل ---
    Dhikr(
      id: 'leaving_home_1',
      category: DhikrCategory.leavingHome,
      arabicText:
          'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      englishText:
          'In the name of Allah, I place my trust in Allah, there is no might nor power except with Allah',
      frenchText:
          'Au nom d\'Allah, je place ma confiance en Allah, il n\'y a de force et de puissance que par Allah',
      phoneticText: 'Bismillāh, tawakkaltu ‘alā Allāh, wa-lā ḥawla wa-lā quwwata illā billāh',
      virtue:
          'مَعَ كُلِّ خُطْوَةٍ خَارِجَ عَتَبَةِ بَيْتِكِ تُرَافِقُكِ ثَلَاثُ بَشَائِرَ: هِدَايَةُ الطَّرِيقِ، وَكِفَايَةُ الْهَمِّ، وَوِقَايَةُ الشَّرِّ، فَتَخْرُجِينَ مُطْمَئِنَّةً.',
      sourceText:
          'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ ﷺ: «إِذَا خَرَجَ الرَّجُلُ مِنْ بَيْتِهِ فَقَالَ: بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ، لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ، يُقَالُ حِينَئِذٍ: هُدِيتَ وَكُفِيتَ وَوُقِيتَ، فَتَتَنَحَّى لَهُ الشَّيَاطِينُ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'قُولِيهَا عِنْدَ عَتَبَةِ بَابِكِ قَبْلَ أَنْ تَخْرُجِي، وَتَوَكَّلِي عَلَى اللَّهِ فِي كُلِّ خُطْوَةٍ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
    Dhikr(
      id: 'leaving_home_2',
      category: DhikrCategory.leavingHome,
      arabicText:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أَضِلَّ، أَوْ أُضَلَّ، أَوْ أَزِلَّ، أَوْ أُزَلَّ، أَوْ أَظْلِمَ، أَوْ أُظْلَمَ، أَوْ أَجْهَلَ، أَوْ يُجْهَلَ عَلَيَّ',
      englishText:
          'O Allah, I seek refuge in You lest I stray or be led astray, or slip or be made to slip, or cause injustice or suffer injustice, or be ignorant or be treated with ignorance',
      frenchText:
          'Ô Allah ! Je me réfugie en Toi de ce que je m\'égare ou que je sois égaré, que je glisse ou que l\'on me fasse glisser, que je commette une injustice ou que j\'en subisse une, que je sois ignorant ou qu\'on le soit envers moi',
      phoneticText: 'Allāhumma innī a‘ūdhu bika an aḍilla aw uḍall, aw azilla aw uzall, aw aẓlima aw uẓlam, aw ajhala aw yujhala ‘alayy',
      virtue: 'يُعِدُّكِ لِلتَّعَامُلِ مَعَ النَّاسِ بِرُقِيٍّ وَتَوَازُنٍ؛ فَتَسْأَلِينَ السَّلَامَةَ مِنْ أَنْ تُؤْذِيَ أَحَدًا أَوْ يُؤْذِيَكِ أَحَدٌ فِي خُلُقِكِ وَخُطُوَاتِكِ.',
      sourceText:
          'عَنْ أُمِّ سَلَمَةَ رَضِيَ اللَّهُ عَنْهَا قَالَتْ: مَا خَرَجَ النَّبِيُّ ﷺ مِنْ بَيْتِي قَطُّ إِلَّا رَفَعَ طَرْفَهُ إِلَى السَّمَاءِ فَقَالَ: «اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أَضِلَّ أَوْ أُضَلَّ، أَوْ أَزِلَّ أَوْ أُزَلَّ، أَوْ أَظْلِمَ أَوْ أُظْلَمَ، أَوْ أَجْهَلَ أَوْ يُجْهَلَ عَلَيَّ».',
      sourceRef: 'رَوَاهُ أَبُو دَاوُدَ وَالتِّرْمِذِيُّ',
      practiceTip:
          'ارْفَعِي بَصَرَكِ إِلَى السَّمَاءِ وَقُولِيهَا عِنْدَ الْخُرُوجِ، نَاوِيَةً حُسْنَ الْخُلُقِ مَعَ كُلِّ مَنْ تَلْقِينَ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),

    // --- أذكار الدخول إلى المنزل ---
    Dhikr(
      id: 'entering_home',
      category: DhikrCategory.enteringHome,
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ الْمَوْلِجِ، وَخَيْرَ الْمَخْرَجِ، بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
      englishText:
          'In the name of Allah we enter, in the name of Allah we leave, and upon Allah our Lord we depend',
      frenchText:
          'Au nom d\'Allah nous entrons, au nom d\'Allah nous sortons, et en Allah notre Seigneur nous plaçons notre confiance',
      phoneticText: 'Allāhumma innī as’aluka khayra al-mawliji wa-khayra al-makhraj, bismillāhi walajnā, wa-bismillāhi kharajnā, wa-‘alā Allāhi rabbinā tawakkalnā',
      virtue:
          'يَجْعَلُ بَيْتَكِ وَاحَةً مِنَ الْبَرَكَةِ وَالْوُدِّ؛ تُدْخِلِينَ بِذِكْرِ اللَّهِ وَالسَّلَامِ السَّكِينَةَ إِلَى كُلِّ رُكْنٍ وَتَبْعُدُ عَنْهُ الْوَحْشَةُ وَالشِّقَاقُ.',
      sourceText:
          'عَنْ جَابِرِ بْنِ عَبْدِ اللَّهِ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: سَمِعْتُ النَّبِيَّ ﷺ يَقُولُ: «إِذَا دَخَلَ الرَّجُلُ بَيْتَهُ فَذَكَرَ اللَّهَ عِنْدَ دُخُولِهِ وَعِنْدَ طَعَامِهِ، قَالَ الشَّيْطَانُ: لَا مَبِيتَ لَكُمْ وَلَا عَشَاءَ». وَعَنْ أَبِي مَالِكٍ الْأَشْعَرِيِّ رَضِيَ اللَّهُ عَنْهُ دُعَاءُ الدُّخُولِ مَعَ السَّلَامِ عَلَى الْأَهْلِ.',
      sourceRef: 'رَوَاهُ مُسْلِمٌ وَأَبُو دَاوُدَ',
      practiceTip:
          'اذْكُرِي اللَّهَ عِنْدَ دُخُولِ بَيْتِكِ ثُمَّ أَلْقِي السَّلَامَ عَلَى أَهْلِكِ بِوَجْهٍ بَشُوشٍ وَلَوْ لَمْ يَكُنْ فِيهِ أَحَدٌ.',
      practiceIsSunnah: true,
      repetitions: 1,
    ),
  ];

  static List<Dhikr> getByCategory(DhikrCategory category) {
    if (category == DhikrCategory.morningShort) {
      return adhkars
          .where((d) => d.category == DhikrCategory.morning && d.isEssential)
          .toList();
    }
    if (category == DhikrCategory.eveningShort) {
      return adhkars
          .where((d) => d.category == DhikrCategory.evening && d.isEssential)
          .toList();
    }
    return adhkars.where((d) => d.category == category).toList();
  }

  static List<Dhikr> getByEmotion(String emotionTag) {
    return adhkars.where((d) => d.emotionTag == emotionTag).toList();
  }
}
