import 'package:adhkars_app/features/quran/presentation/widgets/tajweed_text_parser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TajweedTextParser', () {
    test('preserves exact Arabic characters and diacritics while coloring rules', () {
      const html =
          '<tajweed class="ham_wasl">ٱ</tajweed>لْحَمْدُ لِلَّهِ '
          '<tajweed class="ghunnah">نّ</tajweed> '
          '<tajweed class="qalaqah">قْ</tajweed>'
          '<span class="end">٢</span>';

      final spans = TajweedTextParser.buildSpans(
        html,
        baseStyle: const TextStyle(color: Colors.black),
        isNightMode: false,
      );

      final combined = spans
          .whereType<TextSpan>()
          .map((s) => s.text ?? '')
          .join();

      expect(combined, equals('ٱلْحَمْدُ لِلَّهِ نّ قْ'));
      expect(spans.length, greaterThanOrEqualTo(4));

      // Vérifie que la règle ghunnah reçoit bien une couleur distincte
      final ghunnahSpan = spans.whereType<TextSpan>().firstWhere(
            (s) => s.text == 'نّ',
          );
      expect(
        ghunnahSpan.style?.color,
        equals(TajweedTextParser.colorForRule('ghunnah', isNightMode: false)),
      );
    });

    test('provides lighter accessible colors in night mode', () {
      final dayColor =
          TajweedTextParser.colorForRule('madda_necessary', isNightMode: false);
      final nightColor =
          TajweedTextParser.colorForRule('madda_necessary', isNightMode: true);
      expect(dayColor, isNot(equals(nightColor)));
    });

    test('handles nested v4 rule tags like custom-alef-maksora without leaking markup', () {
      const sample1 =
          'ذ<rule class=madda_normal>َ<rule class=custom-alef-maksora>ٰ</rule></rule>لِكَ';
      const sample2 =
          'فَ<rule class=ham_wasl>ٱ</rule>لۡمُغِير<rule class=madda_normal>َ<rule class=custom-alef-maksora>ٰ</rule></rule>تِ';

      final spans1 = TajweedTextParser.buildSpans(
        sample1,
        baseStyle: const TextStyle(color: Colors.black),
        isNightMode: false,
      );
      final text1 = spans1.whereType<TextSpan>().map((s) => s.text ?? '').join();
      expect(text1, equals('ذَٰلِكَ'));
      expect(text1.contains('<'), isFalse);
      expect(text1.contains('>'), isFalse);
      // custom-alef-maksora inherits parent madda_normal color and stays attached to its base letter
      final daggerSpan = spans1.whereType<TextSpan>().firstWhere(
            (s) => (s.text ?? '').contains('ٰ'),
          );
      expect(
        daggerSpan.style?.color,
        equals(TajweedTextParser.colorForRule('madda_normal', isNightMode: false)),
      );

      final spans2 = TajweedTextParser.buildSpans(
        sample2,
        baseStyle: const TextStyle(color: Colors.black),
        isNightMode: false,
      );
      final text2 = spans2.whereType<TextSpan>().map((s) => s.text ?? '').join();
      expect(text2, equals('فَٱلۡمُغِيرَٰتِ'));
      expect(text2.contains('<'), isFalse);
    });

    test('keeps trailing combining marks attached to their base letter (e.g. 111:5 مَّسَدِۭ)', () {
      const sample = '<rule class=idgham_ghunnah>م</rule>َّسَ<rule class=qalaqah>د</rule>ِۭ';
      final spans = TajweedTextParser.buildSpans(
        sample,
        baseStyle: const TextStyle(color: Colors.black),
        isNightMode: true,
      );
      final combined = spans.whereType<TextSpan>().map((s) => s.text ?? '').join();
      expect(combined, equals('مَّسَدِۭ'));
      // The dal and its kasra + small low meem stay inside the same TextSpan
      expect(spans.whereType<TextSpan>().last.text, equals('دِۭ'));
    });
  });
}
