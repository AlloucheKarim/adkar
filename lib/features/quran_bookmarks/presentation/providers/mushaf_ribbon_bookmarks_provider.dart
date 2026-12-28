import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/mushaf_ribbon_bookmark.dart';

/// مزوّد شرائط الفواصل الحريرية الملونة والمسمّاة للمصحف (محفوظة محليًا عبر SharedPreferences).
class MushafRibbonBookmarksNotifier
    extends Notifier<MushafRibbonBookmarksState> {
  static const String _prefKey = 'mushaf_silk_ribbon_bookmarks_v1';

  @override
  MushafRibbonBookmarksState build() {
    Future.microtask(_load);
    return MushafRibbonBookmarksState(
      ribbons: MushafRibbonBookmark.defaults(),
      loaded: false,
    );
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefKey);
      if (raw == null || raw.isEmpty) {
        final defaults = MushafRibbonBookmark.defaults();
        state = MushafRibbonBookmarksState(ribbons: defaults, loaded: true);
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final list = decoded
            .whereType<Map>()
            .map(
              (m) => MushafRibbonBookmark.fromJson(
                Map<String, dynamic>.from(m),
              ),
            )
            .where((r) => r.id.isNotEmpty)
            .toList(growable: false);
        state = MushafRibbonBookmarksState(
          ribbons: list.isNotEmpty ? list : MushafRibbonBookmark.defaults(),
          loaded: true,
        );
      } else {
        state = MushafRibbonBookmarksState(
          ribbons: MushafRibbonBookmark.defaults(),
          loaded: true,
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('MushafRibbons load error: $e');
      state = MushafRibbonBookmarksState(
        ribbons: MushafRibbonBookmark.defaults(),
        loaded: true,
      );
    }
  }

  Future<void> _persist(List<MushafRibbonBookmark> next) async {
    state = MushafRibbonBookmarksState(ribbons: next, loaded: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefKey,
        jsonEncode(next.map((r) => r.toJson()).toList(growable: false)),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('MushafRibbons save error: $e');
    }
  }

  /// وضع أو نقل شريط فاصل إلى الصفحة / السورة / الآية الحالية.
  Future<void> placeRibbon({
    required String ribbonId,
    required int pageNumber,
    required int chapterId,
    String? verseKey,
    String? note,
  }) async {
    final now = DateTime.now();
    final next = state.ribbons.map((r) {
      if (r.id != ribbonId) return r;
      return r.copyWith(
        pageNumber: pageNumber.clamp(1, 604),
        chapterId: chapterId,
        verseKey: verseKey,
        note: note ?? r.note,
        updatedAt: now,
      );
    }).toList(growable: false);
    await _persist(next);
  }

  /// إزالة الشريط عن الصفحة مع إبقائه متاحًا للاستخدام لاحقًا.
  Future<void> unplaceRibbon(String ribbonId) async {
    final now = DateTime.now();
    final next = state.ribbons.map((r) {
      if (r.id != ribbonId) return r;
      return r.copyWith(clearPlacement: true, updatedAt: now);
    }).toList(growable: false);
    await _persist(next);
  }

  /// إنشاء شريط فاصل جديد مخصّص ووضعه مباشرةً على الصفحة الحالية إن طُلِب.
  Future<MushafRibbonBookmark> createRibbon({
    required String name,
    required String colorHex,
    int? pageNumber,
    int? chapterId,
    String? verseKey,
    String? note,
  }) async {
    final ribbon = MushafRibbonBookmark(
      id: 'ribbon_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'فاصل جديد' : name.trim(),
      colorHex: colorHex,
      pageNumber: pageNumber?.clamp(1, 604),
      chapterId: chapterId,
      verseKey: verseKey,
      note: (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      updatedAt: DateTime.now(),
    );
    await _persist([...state.ribbons, ribbon]);
    return ribbon;
  }

  /// تعديل اسم شريط أو لونه أو ملاحظته.
  Future<void> updateRibbon({
    required String ribbonId,
    String? name,
    String? colorHex,
    String? note,
    bool clearNote = false,
  }) async {
    final now = DateTime.now();
    final next = state.ribbons.map((r) {
      if (r.id != ribbonId) return r;
      return r.copyWith(
        name: (name?.trim().isNotEmpty == true) ? name!.trim() : r.name,
        colorHex: colorHex ?? r.colorHex,
        note: clearNote ? null : (note != null ? (note.trim().isEmpty ? null : note.trim()) : r.note),
        clearNote: clearNote || (note != null && note.trim().isEmpty),
        updatedAt: now,
      );
    }).toList(growable: false);
    await _persist(next);
  }

  /// حذف شريط فاصل نهائيًا.
  Future<void> deleteRibbon(String ribbonId) async {
    final next =
        state.ribbons.where((r) => r.id != ribbonId).toList(growable: false);
    await _persist(next);
  }
}

final mushafRibbonBookmarksProvider = NotifierProvider<
    MushafRibbonBookmarksNotifier, MushafRibbonBookmarksState>(
  MushafRibbonBookmarksNotifier.new,
);
