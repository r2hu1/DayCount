import 'package:daycount/app/providers.dart';
import 'package:daycount/core/database/app_database.dart';
import 'package:daycount/core/design_system/daycount_theme.dart';
import 'package:daycount/features/onboarding/onboarding_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Onboarding screen 4 renders phone mockup in light mode with reduce motion',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: DayCountTheme.buildLight(),
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(412, 915),
              disableAnimations: true,
            ),
            child: OnboardingScreen(initialPage: 3),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your dates, on your home screen'), findsOneWidget);
    expect(find.text('Japan trip'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('Bike service'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('Exam'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    await tester.runAsync(db.close);
  });

  testWidgets('Onboarding screen 4 renders cleanly in dark mode at 200% font scale',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: DayCountTheme.buildDark(),
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(412, 915),
              textScaler: TextScaler.linear(2.0),
              disableAnimations: true,
            ),
            child: OnboardingScreen(initialPage: 3),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your dates, on your home screen'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    await tester.runAsync(db.close);
  });
}
