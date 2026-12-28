// Script utilitaire de préparation du bundle de production pour « آية ورسالة ».
// Usage : dart run tool/prepare_ayah_messages_prod.dart
//
// - Lit `assets/data/quran/ayah_messages_ar.json` SANS JAMAIS le modifier.
// - Exporte UNIQUEMENT les entrées ayant `reviewStatus == 'approved'` vers
//   `assets/data/quran/ayah_messages_ar_approved.json`.
// - Affiche un résumé clair (total, approuvés, ignorés).
import 'dart:convert';
import 'dart:io';

void main() {
  const inputPath = 'assets/data/quran/ayah_messages_ar.json';
  const outputPath = 'assets/data/quran/ayah_messages_ar_approved.json';

  final inputFile = File(inputPath);
  if (!inputFile.existsSync()) {
    stderr.writeln('Fichier introuvable : $inputPath');
    exitCode = 1;
    return;
  }

  final raw = inputFile.readAsStringSync();
  final decoded = jsonDecode(raw);
  if (decoded is! List) {
    stderr.writeln('Format JSON inattendu (liste attendue).');
    exitCode = 1;
    return;
  }

  final approved = <Map<String, dynamic>>[];
  for (final item in decoded) {
    if (item is Map && item['reviewStatus'] == 'approved') {
      approved.add(Map<String, dynamic>.from(item));
    }
  }

  final outputFile = File(outputPath);
  outputFile.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(approved),
  );

  stdout.writeln(
    'Export terminé : ${approved.length} / ${decoded.length} messages '
    'approuvés écrits dans $outputPath '
    '(${decoded.length - approved.length} en attente exclus).',
  );
  if (approved.isEmpty) {
    stdout.writeln(
      'Rappel : tant que 0 message est approuvé, la production affichera '
      'un état vide sécurisé.',
    );
  }
}
