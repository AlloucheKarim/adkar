import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/models/ayah_message.dart';

/// Source d'assets locaux pour « آية ورسالة ».
///
/// SÉCURITÉ ÉDITORIALE :
/// - En mode debug (`kDebugMode`) : charge le fichier de brouillons
///   `assets/data/quran/ayah_messages_ar.json` permettant de prévisualiser
///   les 365 messages `pending_review` pour relecture.
/// - En mode release / production (`!kDebugMode`) : charge EXCLUSIVEMENT
///   `assets/data/quran/ayah_messages_ar_approved.json` et filtre strictement
///   `reviewStatus == 'approved'`. Un message `pending_review` n'est JAMAIS
///   affiché en production.
/// - Ne modifie JAMAIS les statuts ni le contenu éditorial.
class AyahMessagesAssetDataSource {
  static const String debugAssetPath = 'assets/data/quran/ayah_messages_ar.json';
  static const String productionAssetPath =
      'assets/data/quran/ayah_messages_ar_approved.json';

  final AssetBundle _bundle;
  final bool? _isDebugOverride;
  final String? _rawJsonOverride;

  AyahMessagesAssetDataSource({
    AssetBundle? bundle,
    bool? isDebugOverride,
    String? rawJsonOverride,
  })  : _bundle = bundle ?? rootBundle,
        _isDebugOverride = isDebugOverride,
        _rawJsonOverride = rawJsonOverride;

  bool get isDebugMode => _isDebugOverride ?? kDebugMode;

  String get activeAssetPath =>
      isDebugMode ? debugAssetPath : productionAssetPath;

  /// Charge la liste des messages actifs selon l'environnement.
  /// Retourne une liste vide si le fichier de production est absent ou ne
  /// contient aucun message `approved` (aucun plantage).
  Future<List<AyahMessage>> loadMessages() async {
    String raw;
    if (_rawJsonOverride != null) {
      raw = _rawJsonOverride;
    } else {
      try {
        raw = await _bundle.loadString(activeAssetPath);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('AyahMessagesAssetDataSource load failed ($activeAssetPath): $e');
        }
        return const [];
      }
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];

    final parsed = <AyahMessage>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        parsed.add(AyahMessage.fromJson(item));
      } else if (item is Map) {
        parsed.add(AyahMessage.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    if (isDebugMode) {
      return List<AyahMessage>.unmodifiable(parsed);
    }

    // Filtrage strict en production : seuls les messages approuvés passent.
    return List<AyahMessage>.unmodifiable(
      parsed.where((m) => m.isApproved),
    );
  }
}
