import '../../quran/data/medina_pages.dart';
import '../data/quran_hafs_metadata.dart';
import '../domain/hifz_models.dart';

/// وحدة خام واحدة (قائمة مقاطع مرتّبة) تمثّل حصة حفظ يومية أو أسبوعية كاملة.
class HifzCalculatedChunk {
  final List<HifzPortion> portions;
  final bool hasFragment;

  const HifzCalculatedChunk({
    required this.portions,
    this.hasFragment = false,
  });

  int get totalVerses => portions.fold(0, (a, p) => a + p.verseCount);
  int get totalWords => portions.fold(0, (a, p) => a + p.wordCount);
}

class HifzCalculationResult {
  final List<({int startGlobal, int endGlobal})> scopeRanges;
  final List<HifzCalculatedChunk> chunks;
  final int totalUniqueAyahs;
  final int totalWords;
  final String? layoutNoteAr;

  const HifzCalculationResult({
    required this.scopeRanges,
    required this.chunks,
    required this.totalUniqueAyahs,
    required this.totalWords,
    this.layoutNoteAr,
  });
}

/// محرك حساب خطط الحفظ المستقل عن الواجهة — يعتمد على حدود المصحف الحقيقية الموثّقة فقط.
class HifzPlanCalculator {
  HifzPlanCalculator._();

  static List<int>? _pageStartGlobalsCache;

  static List<int> get _pageStartGlobals {
    final cached = _pageStartGlobalsCache;
    if (cached != null) return cached;
    final built = MedinaPages.starts
        .map((r) => QuranHafsMetadata.toGlobalAyahId(r.chapterId, r.verse))
        .toList(growable: false);
    _pageStartGlobalsCache = built;
    return built;
  }

  /// رقم الصفحة الحقيقي (1..604) لآية عالمية واحدة.
  static int pageForGlobalAyah(int globalId) {
    final safe = globalId.clamp(1, QuranHafsMetadata.totalAyahs);
    final starts = _pageStartGlobals;
    var lo = 0;
    var hi = starts.length - 1;
    var ans = 0;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (starts[mid] <= safe) {
        ans = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return ans + 1;
  }

  /// يُرجع نطاقات الآيات العالمية المرتّبة بدقة دون تكرار أو حذف.
  /// عند العكس (`reverse`) يُعكس ترتيب السور فقط دون عكس ترتيب الآيات داخل كل سورة.
  static List<({int startGlobal, int endGlobal})> resolveScopeRanges(
    HifzTarget target,
  ) {
    final raw = <({int startGlobal, int endGlobal})>[];
    final seenAyahs = <int>{};

    void addRawRange(int startGlobal, int endGlobal) {
      final s = startGlobal.clamp(1, QuranHafsMetadata.totalAyahs);
      final e = endGlobal.clamp(s, QuranHafsMetadata.totalAyahs);
      raw.add((startGlobal: s, endGlobal: e));
    }

    switch (target.scope) {
      case HifzTargetScope.fullQuran:
        addRawRange(1, QuranHafsMetadata.totalAyahs);
      case HifzTargetScope.surahRange:
        final sc = target.startChapterId.clamp(1, 114);
        final ec = target.endChapterId.clamp(1, 114);
        final sv = target.startVerse
            .clamp(1, QuranHafsMetadata.surahById(sc).versesCount);
        final ev = target.endVerse
            .clamp(1, QuranHafsMetadata.surahById(ec).versesCount);
        final g1 = QuranHafsMetadata.toGlobalAyahId(sc, sv);
        final g2 = QuranHafsMetadata.toGlobalAyahId(ec, ev);
        if (g1 <= g2) {
          addRawRange(g1, g2);
        } else {
          // إذا اختارت المستخدِمة من سورة متأخرة إلى متقدمة (مثلاً الناس إلى النبأ)
          // نأخذ النطاق الحقيقي ثم نعكس ترتيب السور فقط مع بقاء آيات كل سورة مرتّبة.
          addRawRange(g2, g1);
          final split = _splitBySurah(raw);
          return split.reversed.toList(growable: false);
        }
      case HifzTargetScope.selectedSurahs:
        final ids = target.selectedSurahIds.isEmpty
            ? const <int>[]
            : target.selectedSurahIds.toSet().toList();
        if (target.direction == HifzDirection.custom &&
            target.customSurahOrder.isNotEmpty) {
          final ordered = <int>[];
          for (final id in target.customSurahOrder) {
            if (ids.contains(id) && !ordered.contains(id)) ordered.add(id);
          }
          for (final id in ids..sort()) {
            if (!ordered.contains(id)) ordered.add(id);
          }
          for (final id in ordered) {
            final r = QuranHafsMetadata.globalRangeForSurah(id);
            addRawRange(r.startGlobal, r.endGlobal);
          }
          return raw;
        }
        ids.sort();
        for (final id in ids) {
          final r = QuranHafsMetadata.globalRangeForSurah(id);
          addRawRange(r.startGlobal, r.endGlobal);
        }
      case HifzTargetScope.juzList:
        final juzs = target.selectedJuzIds.toSet().toList()..sort();
        for (final j in juzs) {
          final r = QuranHafsMetadata.globalRangeForJuz(j);
          addRawRange(r.startGlobal, r.endGlobal);
        }
      case HifzTargetScope.hizbList:
        final hizbs = target.selectedHizbIds.toSet().toList()..sort();
        for (final h in hizbs) {
          final r = QuranHafsMetadata.globalRangeForHizb(h);
          addRawRange(r.startGlobal, r.endGlobal);
        }
    }

    // إزالة أي تداخل محتمل مع الحفاظ على الترتيب
    final deduped = <({int startGlobal, int endGlobal})>[];
    for (final r in raw) {
      int? runStart;
      var runEnd = r.startGlobal;
      for (var g = r.startGlobal; g <= r.endGlobal; g++) {
        if (seenAyahs.add(g)) {
          if (runStart == null) {
            runStart = g;
            runEnd = g;
          } else if (g == runEnd + 1) {
            runEnd = g;
          } else {
            deduped.add((startGlobal: runStart, endGlobal: runEnd));
            runStart = g;
            runEnd = g;
          }
        }
      }
      if (runStart != null) {
        deduped.add((startGlobal: runStart, endGlobal: runEnd));
      }
    }

    if (target.direction == HifzDirection.reverse) {
      final bySurah = _splitBySurah(deduped);
      return bySurah.reversed.toList(growable: false);
    }

    if (target.direction == HifzDirection.custom &&
        target.customSurahOrder.isNotEmpty) {
      final bySurah = _splitBySurah(deduped);
      final map = <int, List<({int startGlobal, int endGlobal})>>{};
      for (final r in bySurah) {
        final sid = QuranHafsMetadata.fromGlobalAyahId(r.startGlobal).chapterId;
        map.putIfAbsent(sid, () => []).add(r);
      }
      final out = <({int startGlobal, int endGlobal})>[];
      for (final sid in target.customSurahOrder) {
        final items = map.remove(sid);
        if (items != null) out.addAll(items);
      }
      final remainingKeys = map.keys.toList()..sort();
      for (final sid in remainingKeys) {
        out.addAll(map[sid]!);
      }
      return out;
    }

    return deduped;
  }

  /// يُقسّم أي نطاق إلى مقاطع سورية منفصلة (كل مقطع داخل سورة واحدة).
  static List<({int startGlobal, int endGlobal})> _splitBySurah(
    List<({int startGlobal, int endGlobal})> ranges,
  ) {
    final result = <({int startGlobal, int endGlobal})>[];
    for (final r in ranges) {
      var cursor = r.startGlobal;
      while (cursor <= r.endGlobal) {
        final ref = QuranHafsMetadata.fromGlobalAyahId(cursor);
        final sMeta = QuranHafsMetadata.surahById(ref.chapterId);
        final surahEnd = sMeta.firstGlobalAyah + sMeta.versesCount - 1;
        final segEnd = r.endGlobal < surahEnd ? r.endGlobal : surahEnd;
        result.add((startGlobal: cursor, endGlobal: segEnd));
        cursor = segEnd + 1;
      }
    }
    return result;
  }

  /// يحوّل نطاقًا عالميًا إلى قائمة `HifzPortion` مقسمة حسب حدود السور.
  static List<HifzPortion> portionsFromRange(
    int startGlobal,
    int endGlobal, {
    bool isFragment = false,
    String? unitLabelAr,
  }) {
    final split = _splitBySurah([(startGlobal: startGlobal, endGlobal: endGlobal)]);
    return split.map((seg) {
      final startRef = QuranHafsMetadata.fromGlobalAyahId(seg.startGlobal);
      final endRef = QuranHafsMetadata.fromGlobalAyahId(seg.endGlobal);
      return HifzPortion(
        chapterId: startRef.chapterId,
        startVerse: startRef.verse,
        endVerse: endRef.verse,
        startGlobal: seg.startGlobal,
        endGlobal: seg.endGlobal,
        startPage: pageForGlobalAyah(seg.startGlobal),
        endPage: pageForGlobalAyah(seg.endGlobal),
        wordCount: QuranHafsMetadata.wordCountRange(seg.startGlobal, seg.endGlobal),
        isFragment: isFragment,
        unitLabelAr: unitLabelAr,
      );
    }).toList(growable: false);
  }

  /// قائمة الحدود القانونية لوحدة معيّنة (فقط للوحدات المبنية على تقسيمات ثابتة).
  static List<({int startGlobal, int endGlobal, String label})> _canonicalUnitsFor(
    HifzUnit unit,
  ) {
    final out = <({int startGlobal, int endGlobal, String label})>[];
    switch (unit) {
      case HifzUnit.thumun:
        for (var i = 1; i <= QuranHafsMetadata.totalThumun; i++) {
          final r = QuranHafsMetadata.globalRangeForThumun(i);
          out.add((startGlobal: r.startGlobal, endGlobal: r.endGlobal, label: 'ثمن $i'));
        }
      case HifzUnit.rub:
        for (var i = 1; i <= QuranHafsMetadata.totalRub; i++) {
          final r = QuranHafsMetadata.globalRangeForRub(i);
          out.add((startGlobal: r.startGlobal, endGlobal: r.endGlobal, label: 'ربع $i'));
        }
      case HifzUnit.halfHizb:
        for (var i = 0; i < QuranHafsMetadata.totalHalfHizb; i++) {
          final r1 = QuranHafsMetadata.globalRangeForRub(i * 2 + 1);
          final r2 = QuranHafsMetadata.globalRangeForRub(i * 2 + 2);
          out.add((
            startGlobal: r1.startGlobal,
            endGlobal: r2.endGlobal,
            label: 'نصف حزب ${i + 1}',
          ));
        }
      case HifzUnit.hizb:
        for (var i = 1; i <= QuranHafsMetadata.totalHizb; i++) {
          final r = QuranHafsMetadata.globalRangeForHizb(i);
          out.add((startGlobal: r.startGlobal, endGlobal: r.endGlobal, label: 'حزب $i'));
        }
      case HifzUnit.juz:
        for (var i = 1; i <= QuranHafsMetadata.totalJuz; i++) {
          final r = QuranHafsMetadata.globalRangeForJuz(i);
          out.add((startGlobal: r.startGlobal, endGlobal: r.endGlobal, label: 'جزء $i'));
        }
      case HifzUnit.page:
        final starts = _pageStartGlobals;
        for (var i = 0; i < starts.length; i++) {
          final s = starts[i];
          final e = i == starts.length - 1
              ? QuranHafsMetadata.totalAyahs
              : starts[i + 1] - 1;
          out.add((startGlobal: s, endGlobal: e, label: 'صفحة ${i + 1}'));
        }
      case HifzUnit.ayah:
      case HifzUnit.line:
      case HifzUnit.halfPage:
        break;
    }
    return out;
  }

  /// يحسب جميع المقاطع المرتّبة (حصص كاملة) لهدف ووتيرة محددَين.
  static HifzCalculationResult calculate({
    required HifzTarget target,
    required HifzSchedule schedule,
  }) {
    final scopeRanges = resolveScopeRanges(target);
    if (scopeRanges.isEmpty) {
      return const HifzCalculationResult(
        scopeRanges: [],
        chunks: [],
        totalUniqueAyahs: 0,
        totalWords: 0,
      );
    }

    final totalAyahs = scopeRanges.fold<int>(
      0,
      (acc, r) => acc + (r.endGlobal - r.startGlobal + 1),
    );
    final totalWords = scopeRanges.fold<int>(
      0,
      (acc, r) => acc + QuranHafsMetadata.wordCountRange(r.startGlobal, r.endGlobal),
    );

    final qty = schedule.quantity.clamp(1, 300);
    final unit = schedule.unit;
    final chunks = <HifzCalculatedChunk>[];
    String? layoutNote;

    if (unit == HifzUnit.thumun) {
      layoutNote =
          'حدود الأثمان (480) معتمدة من المصحف المثمّن المغاربي ومطابَقة نصيًّا لترقيم حفص.';
    } else if (unit == HifzUnit.line || unit == HifzUnit.halfPage) {
      layoutNote =
          'تقدير الأسطر وأنصاف الصفحات يعتمد على تخطيط مصحف المدينة (15 سطرًا/صفحة) دون قطع الآيات.';
    }

    if (unit == HifzUnit.ayah) {
      // تجميع exact `qty` آية مع احترام ترتيب السور المخصّص/المعكوس
      var currentPortions = <HifzPortion>[];
      var currentCount = 0;

      void flush() {
        if (currentPortions.isNotEmpty) {
          chunks.add(HifzCalculatedChunk(portions: currentPortions));
          currentPortions = <HifzPortion>[];
          currentCount = 0;
        }
      }

      for (final r in scopeRanges) {
        var cursor = r.startGlobal;
        while (cursor <= r.endGlobal) {
          final needed = qty - currentCount;
          final available = r.endGlobal - cursor + 1;
          final take = needed < available ? needed : available;
          currentPortions.addAll(
            portionsFromRange(cursor, cursor + take - 1),
          );
          currentCount += take;
          cursor += take;
          if (currentCount >= qty) flush();
        }
      }
      flush();
    } else if (unit == HifzUnit.line || unit == HifzUnit.halfPage) {
      // تقسيم متوازن حسب عدد الكلمات لكل صفحة حقيقية دون قطع أي آية
      // (متوسط الصفحة ~15 سطرًا في مصحف المدينة)
      final targetLines = unit == HifzUnit.halfPage ? (qty * 7.5) : qty.toDouble();
      final pageFraction = (targetLines / 15.0).clamp(0.05, 20.0);

      for (final r in scopeRanges) {
        final avgWordsPerPage = 136.0; // متوسط كلمات مصحف المدينة (82008 / 604 ≈ 135.8)
        final targetWords = (avgWordsPerPage * pageFraction).round().clamp(1, 5000);
        var cursor = r.startGlobal;
        while (cursor <= r.endGlobal) {
          var accWords = 0;
          final start = cursor;
          while (cursor <= r.endGlobal) {
            final wc = QuranHafsMetadata.wordCountOf(cursor);
            if (cursor > start && accWords + wc > targetWords * 1.18) {
              break;
            }
            accWords += wc;
            cursor++;
            if (accWords >= targetWords) break;
          }
          chunks.add(
            HifzCalculatedChunk(
              portions: portionsFromRange(
                start,
                cursor - 1,
                unitLabelAr: unit.labelForCount(qty),
              ),
            ),
          );
        }
      }
    } else {
      // وحدات معيارية حقيقية: thumun, rub, halfHizb, hizb, juz, page
      final canonical = _canonicalUnitsFor(unit);
      final clippedUnits = <({List<HifzPortion> portions, bool isFragment})>[];

      for (final r in scopeRanges) {
        for (final u in canonical) {
          if (u.endGlobal < r.startGlobal) continue;
          if (u.startGlobal > r.endGlobal) break;
          final segStart =
              u.startGlobal > r.startGlobal ? u.startGlobal : r.startGlobal;
          final segEnd =
              u.endGlobal < r.endGlobal ? u.endGlobal : r.endGlobal;
          final isPartial = segStart != u.startGlobal || segEnd != u.endGlobal;
          clippedUnits.add((
            portions: portionsFromRange(
              segStart,
              segEnd,
              isFragment: isPartial,
              unitLabelAr: isPartial ? '${u.label} (جزء)' : u.label,
            ),
            isFragment: isPartial,
          ));
        }
      }

      // تجميع `qty` وحدة حقيقية لكل حصة
      for (var i = 0; i < clippedUnits.length; i += qty) {
        final end =
            (i + qty) < clippedUnits.length ? (i + qty) : clippedUnits.length;
        final batch = clippedUnits.sublist(i, end);
        final portions = <HifzPortion>[];
        var anyFrag = false;
        for (final b in batch) {
          portions.addAll(b.portions);
          if (b.isFragment) anyFrag = true;
        }
        chunks.add(
          HifzCalculatedChunk(
            portions: portions,
            hasFragment: anyFrag || batch.length < qty,
          ),
        );
      }
    }

    return HifzCalculationResult(
      scopeRanges: scopeRanges,
      chunks: chunks,
      totalUniqueAyahs: totalAyahs,
      totalWords: totalWords,
      layoutNoteAr: layoutNote,
    );
  }

  /// توزيع حصة أسبوعية واحدة على أيام الحفظ المتاحة في الأسبوع بتوازن حسب عدد الكلمات.
  /// - لا يُكرّر ولا يُسقط أي آية.
  /// - إذا كان عدد الآيات أقل من أيام الحفظ، تعود فقط الأيام التي تحتوي على آيات جديدة
  ///   ويُحوَّل الباقي في مولّد الجدول إلى جلسات تثبيت وتكرار.
  static List<List<HifzPortion>> splitChunkAcrossDays(
    HifzCalculatedChunk chunk,
    int availableDays,
  ) {
    final days = availableDays.clamp(1, 7);
    if (days == 1 || chunk.portions.isEmpty) {
      return [chunk.portions];
    }

    // استخراج الآيات المرتّبة مع الحفاظ على ترتيب المقاطع (بما في ذلك العكس أو المخصّص)
    final ayahs = <({int globalId, int wordCount})>[];
    for (final p in chunk.portions) {
      for (var g = p.startGlobal; g <= p.endGlobal; g++) {
        ayahs.add((globalId: g, wordCount: QuranHafsMetadata.wordCountOf(g)));
      }
    }
    if (ayahs.isEmpty) return const [];

    final effectiveDays = ayahs.length < days ? ayahs.length : days;
    final totalWords = ayahs.fold<int>(0, (acc, a) => acc + a.wordCount);
    final result = <List<HifzPortion>>[];

    var cursor = 0;
    var remainingWords = totalWords;

    for (var d = 0; d < effectiveDays; d++) {
      final daysLeft = effectiveDays - d;
      final ayahsLeft = ayahs.length - cursor;
      if (daysLeft == 1 || ayahsLeft <= 1) {
        result.add(_portionsFromOrderedAyahs(ayahs.sublist(cursor)));
        break;
      }

      final idealWords = remainingWords / daysLeft;
      final maxTake = ayahsLeft - (daysLeft - 1);
      var take = 1;
      var acc = ayahs[cursor].wordCount;

      while (take < maxTake) {
        final nextWc = ayahs[cursor + take].wordCount;
        final diffWith = (acc + nextWc - idealWords).abs();
        final diffWithout = (acc - idealWords).abs();
        if (diffWith <= diffWithout) {
          acc += nextWc;
          take++;
        } else {
          break;
        }
      }

      result.add(
        _portionsFromOrderedAyahs(ayahs.sublist(cursor, cursor + take)),
      );
      cursor += take;
      remainingWords -= acc;
    }

    return result;
  }

  /// يبني مقاطع متصلة داخل نفس السورة مع الحفاظ الكامل على الترتيب الممرّر.
  static List<HifzPortion> _portionsFromOrderedAyahs(
    List<({int globalId, int wordCount})> ayahs,
  ) {
    if (ayahs.isEmpty) return const [];
    final out = <HifzPortion>[];
    var runStart = ayahs.first.globalId;
    var runEnd = runStart;
    var runChapter = QuranHafsMetadata.fromGlobalAyahId(runStart).chapterId;

    void flush() {
      final sr = QuranHafsMetadata.fromGlobalAyahId(runStart);
      final er = QuranHafsMetadata.fromGlobalAyahId(runEnd);
      out.add(
        HifzPortion(
          chapterId: sr.chapterId,
          startVerse: sr.verse,
          endVerse: er.verse,
          startGlobal: runStart,
          endGlobal: runEnd,
          startPage: pageForGlobalAyah(runStart),
          endPage: pageForGlobalAyah(runEnd),
          wordCount: QuranHafsMetadata.wordCountRange(runStart, runEnd),
        ),
      );
    }

    for (var i = 1; i < ayahs.length; i++) {
      final g = ayahs[i].globalId;
      final ch = QuranHafsMetadata.fromGlobalAyahId(g).chapterId;
      if (ch == runChapter && g == runEnd + 1) {
        runEnd = g;
      } else {
        flush();
        runStart = g;
        runEnd = g;
        runChapter = ch;
      }
    }
    flush();
    return out;
  }
}
