import 'package:daycount/app/providers.dart';
import 'package:daycount/core/database/app_database.dart';
import 'package:daycount/core/design_system/daycount_theme.dart';
import 'package:daycount/features/onboarding/onboarding_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Onboarding screen 1 renders Tear-off headline and Skip/Continue',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: DayCountTheme.buildLight(),
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Every date that matters, in one place.'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('Onboarding screen 5 shows two labeled groups, Custom date, and disabled CTA',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: DayCountTheme.buildDark(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(412, 915), disableAnimations: true),
            child: OnboardingScreen(initialPage: 4),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('What do you want to count?'), findsOneWidget);
    expect(find.text('Counting down to'), findsOneWidget);
    expect(find.text('Counting up since'), findsOneWidget);
    expect(find.text('Custom date'), findsOneWidget);
    expect(find.text('Choose at least one'), findsOneWidget);

    await tester.tap(find.text('Exam'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with 1'), findsOneWidget);

    await tester.ensureVisible(find.text('Bike service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bike service'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with 2'), findsOneWidget);
    await tester.runAsync(db.close);
  });
}
