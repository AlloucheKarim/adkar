import 'package:adhkars_app/core/theme_service.dart';
import 'package:adhkars_app/features/hifz/data/hifz_local_store.dart';
import 'package:adhkars_app/features/hifz/domain/hifz_models.dart';
import 'package:adhkars_app/features/hifz/presentation/screens/hifz_home_screen.dart';
import 'package:adhkars_app/features/hifz/presentation/screens/hifz_wizard_screen.dart';
import 'package:adhkars_app/features/hifz/services/hifz_schedule_generator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    // Initialise le singleton hors FakeAsync pour éviter l'alerte de timer périodique.
    ThemeService();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('HifzHomeScreen renders empty state cleanly in RTL on small screen (day & night)', (tester) async {
    tester.view.physicalSize = const Size(360, 690);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: HifzHomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('رِحْلَتِي مَعَ الْقُرْآنِ'), findsOneWidget);
    expect(find.text('إنشاء خطة حفظ جديدة'), findsOneWidget);

    // Basculer en mode sombre et vérifier l'absence de débordement
    ThemeService().toggle();
    await tester.pumpAndSettle();
    expect(find.text('رِحْلَتِي مَعَ الْقُرْآنِ'), findsOneWidget);
  });

  testWidgets('HifzWizardScreen navigates through 4 steps cleanly on 360px screen', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: HifzWizardScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('ماذا تريدين أن تحفظي؟'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.textContaining('ما مقدار حفظكِ؟'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.textContaining('نظّمي أسبوعكِ'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.textContaining('خطتكِ جاهزة'), findsOneWidget);
    expect(find.text('بسم الله، أبدأ رحلتي'), findsOneWidget);
  });

  testWidgets('HifzHomeScreen renders 3 simplified tabs cleanly with an active plan on 360px (day & night)', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const target = HifzTarget(
      scope: HifzTargetScope.surahRange,
      startChapterId: 67,
      startVerse: 1,
      endChapterId: 67,
      endVerse: 30,
    );
    final sched = HifzSchedule(
      frequency: HifzFrequency.daily,
      quantity: 5,
      unit: HifzUnit.ayah,
      startDateIso: todayIso(),
    );
    final preview = HifzScheduleGenerator.generate(
      planId: 'p_mulk',
      target: target,
      schedule: sched,
    );
    final plan = HifzPlan(
      id: 'p_mulk',
      name: 'سورة الملك',
      target: target,
      schedule: sched,
      sessions: preview.sessions,
      createdAtIso: todayIso(),
      updatedAtIso: todayIso(),
    );
    await HifzLocalStore().save([plan], selectedPlanId: plan.id);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: HifzHomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('الخريطة'), findsOneWidget);
    expect(find.text('تقدّمي'), findsOneWidget);
    expect(find.textContaining('تاريخ الإتمام المتوقع:'), findsOneWidget);
    expect(find.text('تمّ الحفظ'), findsOneWidget);
    expect(find.text('حفظتُ أكثر'), findsNothing);

    await tester.tap(find.text('الخريطة'));
    await tester.pumpAndSettle();
    expect(find.text('القائمة'), findsOneWidget);

    await tester.tap(find.text('تقدّمي'));
    await tester.pumpAndSettle();
    expect(find.text('مشاركة إنجازي'), findsOneWidget);
    expect(find.text('تسجيل محفوظي السابق'), findsNothing);
  });
}
