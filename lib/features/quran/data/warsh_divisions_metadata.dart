// بيانات تقسيم مصحف ورش عن نافع (30 جزءاً، 60 حزباً، 240 ربعاً/نصفاً)
// المصدر الموثّق: quran-center/quran-meta (src/lists/WarshLists.ts — warsh-boundaries.json).
// ملاحظة: لا يحتوي المصدر الموثّق على قائمة أثمان مستقلة لورش، لذا لا نختلق مواقع غير موثّقة.
class WarshDivisionsMetadata {
  WarshDivisionsMetadata._();

  /// بدايات الأجزاء الـ 30 برقم السورة والآية الموافق لترقيم ورش.
  static const List<({int surah, int verse})> juzStarts = [
    (surah: 1, verse: 1), (surah: 2, verse: 141), (surah: 2, verse: 251), (surah: 3, verse: 91), (surah: 4, verse: 24),
    (surah: 4, verse: 147), (surah: 5, verse: 84), (surah: 6, verse: 112), (surah: 7, verse: 87), (surah: 8, verse: 41),
    (surah: 9, verse: 94), (surah: 11, verse: 6), (surah: 12, verse: 53), (surah: 15, verse: 1), (surah: 17, verse: 1),
    (surah: 18, verse: 74), (surah: 21, verse: 1), (surah: 23, verse: 1), (surah: 25, verse: 21), (surah: 27, verse: 58),
    (surah: 29, verse: 46), (surah: 33, verse: 31), (surah: 36, verse: 27), (surah: 39, verse: 31), (surah: 41, verse: 46),
    (surah: 46, verse: 1), (surah: 51, verse: 31), (surah: 58, verse: 1), (surah: 67, verse: 1), (surah: 78, verse: 1),
  ];

  /// رقم الصفحة الأول لكل جزء (1..30) في حزمة warsh_v30_604.
  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  /// بدايات الأرباع الـ 240 (Index % 4 == 0: حزب، 1: ربع، 2: نصف حزب، 3: ثلاثة أرباع حزب).
  static const List<({int surah, int verse})> rubStarts = [
    (surah: 1, verse: 1), (surah: 2, verse: 25), (surah: 2, verse: 41), (surah: 2, verse: 59), (surah: 2, verse: 75),
    (surah: 2, verse: 91), (surah: 2, verse: 105), (surah: 2, verse: 123), (surah: 2, verse: 141), (surah: 2, verse: 157),
    (surah: 2, verse: 176), (surah: 2, verse: 188), (surah: 2, verse: 201), (surah: 2, verse: 217), (surah: 2, verse: 231),
    (surah: 2, verse: 241), (surah: 2, verse: 251), (surah: 2, verse: 262), (surah: 2, verse: 271), (surah: 2, verse: 282),
    (surah: 3, verse: 15), (surah: 3, verse: 33), (surah: 3, verse: 51), (surah: 3, verse: 74), (surah: 3, verse: 91),
    (surah: 3, verse: 113), (surah: 3, verse: 133), (surah: 3, verse: 153), (surah: 3, verse: 171), (surah: 3, verse: 186),
    (surah: 4, verse: 6), (surah: 4, verse: 13), (surah: 4, verse: 24), (surah: 4, verse: 36), (surah: 4, verse: 57),
    (surah: 4, verse: 73), (surah: 4, verse: 86), (surah: 4, verse: 99), (surah: 4, verse: 113), (surah: 4, verse: 129),
    (surah: 4, verse: 147), (surah: 4, verse: 165), (surah: 5, verse: 4), (surah: 5, verse: 13), (surah: 5, verse: 25),
    (surah: 5, verse: 43), (surah: 5, verse: 51), (surah: 5, verse: 69), (surah: 5, verse: 84), (surah: 5, verse: 99),
    (surah: 5, verse: 113), (surah: 6, verse: 14), (surah: 6, verse: 37), (surah: 6, verse: 60), (surah: 6, verse: 81),
    (surah: 6, verse: 96), (surah: 6, verse: 112), (surah: 6, verse: 128), (surah: 6, verse: 141), (surah: 6, verse: 152),
    (surah: 7, verse: 4), (surah: 7, verse: 30), (surah: 7, verse: 46), (surah: 7, verse: 68), (surah: 7, verse: 87),
    (surah: 7, verse: 116), (surah: 7, verse: 142), (surah: 7, verse: 156), (surah: 7, verse: 171), (surah: 7, verse: 188),
    (surah: 8, verse: 5), (surah: 8, verse: 22), (surah: 8, verse: 41), (surah: 8, verse: 61), (surah: 9, verse: 5),
    (surah: 9, verse: 19), (surah: 9, verse: 34), (surah: 9, verse: 46), (surah: 9, verse: 61), (surah: 9, verse: 76),
    (surah: 9, verse: 94), (surah: 9, verse: 112), (surah: 9, verse: 124), (surah: 10, verse: 11), (surah: 10, verse: 26),
    (surah: 10, verse: 49), (surah: 10, verse: 71), (surah: 10, verse: 93), (surah: 11, verse: 6), (surah: 11, verse: 24),
    (surah: 11, verse: 41), (surah: 11, verse: 61), (surah: 11, verse: 83), (surah: 11, verse: 105), (surah: 12, verse: 10),
    (surah: 12, verse: 33), (surah: 12, verse: 53), (surah: 12, verse: 77), (surah: 12, verse: 101), (surah: 13, verse: 5),
    (surah: 13, verse: 21), (surah: 13, verse: 36), (surah: 14, verse: 13), (surah: 14, verse: 30), (surah: 15, verse: 1),
    (surah: 15, verse: 49), (surah: 16, verse: 1), (surah: 16, verse: 30), (surah: 16, verse: 51), (surah: 16, verse: 71),
    (surah: 16, verse: 90), (surah: 16, verse: 111), (surah: 17, verse: 1), (surah: 17, verse: 23), (surah: 17, verse: 50),
    (surah: 17, verse: 70), (surah: 17, verse: 99), (surah: 18, verse: 17), (surah: 18, verse: 30), (surah: 18, verse: 49),
    (surah: 18, verse: 74), (surah: 18, verse: 98), (surah: 19, verse: 21), (surah: 19, verse: 59), (surah: 20, verse: 1),
    (surah: 20, verse: 54), (surah: 20, verse: 81), (surah: 20, verse: 108), (surah: 21, verse: 1), (surah: 21, verse: 30),
    (surah: 21, verse: 51), (surah: 21, verse: 86), (surah: 22, verse: 1), (surah: 22, verse: 19), (surah: 22, verse: 36),
    (surah: 22, verse: 58), (surah: 23, verse: 1), (surah: 23, verse: 39), (surah: 23, verse: 76), (surah: 23, verse: 116),
    (surah: 24, verse: 21), (surah: 24, verse: 35), (surah: 24, verse: 51), (surah: 24, verse: 61), (surah: 25, verse: 21),
    (surah: 25, verse: 45), (surah: 26, verse: 1), (surah: 26, verse: 50), (surah: 26, verse: 111), (surah: 26, verse: 181),
    (surah: 27, verse: 6), (surah: 27, verse: 27), (surah: 27, verse: 58), (surah: 27, verse: 84), (surah: 28, verse: 11),
    (surah: 28, verse: 29), (surah: 28, verse: 51), (surah: 28, verse: 76), (surah: 29, verse: 7), (surah: 29, verse: 25),
    (surah: 29, verse: 46), (surah: 30, verse: 8), (surah: 30, verse: 29), (surah: 30, verse: 53), (surah: 31, verse: 21),
    (surah: 32, verse: 11), (surah: 33, verse: 1), (surah: 33, verse: 18), (surah: 33, verse: 31), (surah: 33, verse: 49),
    (surah: 33, verse: 60), (surah: 34, verse: 10), (surah: 34, verse: 24), (surah: 34, verse: 46), (surah: 35, verse: 15),
    (surah: 35, verse: 41), (surah: 36, verse: 27), (surah: 36, verse: 59), (surah: 37, verse: 22), (surah: 37, verse: 83),
    (surah: 37, verse: 145), (surah: 38, verse: 20), (surah: 38, verse: 51), (surah: 39, verse: 9), (surah: 39, verse: 31),
    (surah: 39, verse: 51), (surah: 40, verse: 1), (surah: 40, verse: 21), (surah: 40, verse: 41), (surah: 40, verse: 66),
    (surah: 41, verse: 8), (surah: 41, verse: 24), (surah: 41, verse: 46), (surah: 42, verse: 11), (surah: 42, verse: 25),
    (surah: 42, verse: 48), (surah: 43, verse: 23), (surah: 43, verse: 63), (surah: 44, verse: 24), (surah: 45, verse: 13),
    (surah: 46, verse: 1), (surah: 46, verse: 20), (surah: 47, verse: 11), (surah: 47, verse: 34), (surah: 48, verse: 18),
    (surah: 49, verse: 1), (surah: 49, verse: 14), (surah: 50, verse: 27), (surah: 51, verse: 31), (surah: 52, verse: 22),
    (surah: 53, verse: 26), (surah: 54, verse: 10), (surah: 55, verse: 1), (surah: 56, verse: 1), (surah: 56, verse: 78),
    (surah: 57, verse: 15), (surah: 58, verse: 1), (surah: 58, verse: 14), (surah: 59, verse: 11), (surah: 60, verse: 7),
    (surah: 62, verse: 1), (surah: 63, verse: 9), (surah: 65, verse: 1), (surah: 66, verse: 1), (surah: 67, verse: 1),
    (surah: 68, verse: 19), (surah: 69, verse: 18), (surah: 70, verse: 40), (surah: 72, verse: 1), (surah: 73, verse: 18),
    (surah: 75, verse: 1), (surah: 76, verse: 19), (surah: 78, verse: 1), (surah: 79, verse: 41), (surah: 82, verse: 1),
    (surah: 84, verse: 16), (surah: 87, verse: 1), (surah: 90, verse: 1), (surah: 94, verse: 1), (surah: 100, verse: 9),
  ];

  /// رقم الصفحة لكل ربع من الأرباع الـ 240 في حزمة warsh_v30_604.
  static const List<int> rubStartPages = [
    1, 5, 7, 9, 11, 14, 17, 19, 22, 24, 27, 29,
    32, 34, 37, 39, 42, 44, 46, 49, 51, 54, 56, 59,
    62, 64, 67, 69, 72, 74, 77, 79, 82, 84, 87, 89,
    92, 94, 97, 99, 102, 104, 107, 109, 111, 114, 116, 119,
    121, 124, 126, 129, 132, 134, 137, 140, 142, 144, 146, 148,
    151, 154, 156, 159, 162, 164, 167, 170, 173, 175, 177, 179,
    182, 184, 187, 189, 192, 194, 196, 199, 201, 204, 207, 209,
    212, 214, 217, 219, 222, 224, 226, 228, 231, 233, 236, 239,
    242, 244, 247, 249, 252, 254, 256, 259, 262, 264, 267, 270,
    272, 274, 277, 280, 282, 284, 287, 289, 292, 295, 297, 299,
    302, 304, 306, 309, 312, 315, 317, 319, 322, 324, 326, 329,
    332, 334, 336, 339, 342, 344, 347, 349, 352, 354, 356, 359,
    362, 364, 367, 369, 371, 374, 377, 379, 382, 384, 386, 389,
    392, 394, 397, 399, 402, 405, 407, 410, 413, 415, 418, 420,
    422, 424, 426, 429, 431, 433, 436, 439, 442, 444, 446, 449,
    451, 454, 456, 459, 462, 464, 467, 469, 472, 474, 477, 479,
    482, 484, 486, 488, 491, 494, 497, 500, 502, 505, 507, 510,
    513, 515, 517, 519, 522, 524, 526, 529, 531, 534, 536, 539,
    542, 544, 547, 550, 553, 555, 558, 560, 562, 565, 567, 569,
    572, 575, 577, 579, 582, 584, 587, 589, 591, 594, 596, 600,
  ];

  static ({int juz, int hizb, int rubGlobal}) divisionsForVerse(int surah, int verse) {
    final target = surah * 1000 + verse;
    var juz = 1;
    for (var i = 0; i < juzStarts.length; i++) {
      final r = juzStarts[i];
      if (r.surah * 1000 + r.verse <= target) juz = i + 1;
    }
    var rubGlobal = 1;
    for (var i = 0; i < rubStarts.length; i++) {
      final r = rubStarts[i];
      if (r.surah * 1000 + r.verse <= target) rubGlobal = i + 1;
    }
    final hizb = (((rubGlobal - 1) ~/ 4) + 1).clamp(1, 60);
    return (juz: juz.clamp(1, 30), hizb: hizb, rubGlobal: rubGlobal.clamp(1, 240));
  }

  static ({int juz, int hizb, int rubGlobal}) divisionsForPage(int pageNumber) {
    final p = pageNumber.clamp(1, 604);
    var juz = 1;
    for (var i = 0; i < juzStartPages.length; i++) {
      if (juzStartPages[i] <= p) juz = i + 1;
    }
    var rubGlobal = 1;
    for (var i = 0; i < rubStartPages.length; i++) {
      if (rubStartPages[i] <= p) rubGlobal = i + 1;
    }
    final hizb = (((rubGlobal - 1) ~/ 4) + 1).clamp(1, 60);
    return (juz: juz.clamp(1, 30), hizb: hizb, rubGlobal: rubGlobal.clamp(1, 240));
  }
}
