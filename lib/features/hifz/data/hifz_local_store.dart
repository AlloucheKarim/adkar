import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/hifz_models.dart';

/// التخزين المحلي الآمن لخطط الحفظ (`SharedPreferences` — يعمل دون إنترنت على جميع المنصات).
class HifzLocalStore {
  static const String _kPlansKey = 'hifz_plans_v1';
  static const String _kSelectedPlanKey = 'hifz_selected_plan_id_v1';

  Future<
      ({
        List<HifzPlan> plans,
        String? selectedPlanId,
      })> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPlansKey);
    final selectedId = prefs.getString(_kSelectedPlanKey);

    if (raw == null || raw.isEmpty) {
      return (
        plans: const <HifzPlan>[],
        selectedPlanId: null,
      );
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return (
          plans: const <HifzPlan>[],
          selectedPlanId: null,
        );
      }
      final plans = decoded
          .whereType<Map>()
          .map((m) => HifzPlan.fromJson(Map<String, dynamic>.from(m)))
          .where((p) => p.id.isNotEmpty)
          .toList(growable: false);
      final validSelected = plans.any((p) => p.id == selectedId)
          ? selectedId
          : (plans.isNotEmpty ? plans.first.id : null);
      return (
        plans: plans,
        selectedPlanId: validSelected,
      );
    } catch (_) {
      return (
        plans: const <HifzPlan>[],
        selectedPlanId: null,
      );
    }
  }

  Future<void> save(
    List<HifzPlan> plans, {
    String? selectedPlanId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(plans.map((p) => p.toJson()).toList());
    await prefs.setString(_kPlansKey, encoded);
    if (selectedPlanId != null && selectedPlanId.isNotEmpty) {
      await prefs.setString(_kSelectedPlanKey, selectedPlanId);
    } else {
      await prefs.remove(_kSelectedPlanKey);
    }
  }
}
