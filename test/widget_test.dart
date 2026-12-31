import 'package:adhkars_app/core/theme_service.dart';
import 'package:adhkars_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    ThemeService();
  });

  testWidgets('App splash smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AdhkarsApp()));
    expect(find.text('رُفْقَةٌ هَادِئَةٌ لِلْقَلْبِ'), findsOneWidget);
    // Advance past the splash navigation timer so no pending timer remains.
    await tester.pump(const Duration(seconds: 3));
  });
}
