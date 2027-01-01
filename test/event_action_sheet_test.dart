import 'package:daycount/app/providers.dart';
import 'package:daycount/core/database/app_database.dart';
import 'package:daycount/core/design_system/daycount_theme.dart';
import 'package:daycount/core/models/app_settings.dart';
import 'package:daycount/core/models/enums.dart';
import 'package:daycount/features/home/event_action_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('EventActionSheet shows quick actions, Reset for Since, and inline delete confirm',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final nowMs = DateTime.utc(2027, 1, 1).millisecondsSinceEpoch;
    final sinceEvent = DayEvent(
      id: 'ev-since',
      title: 'Bike service',
      mode: EventMode.since,
      sinceFlavor: SinceFlavor.maintenance,
      targetDate: '2026-11-20',
      includesTime: false,
      repeatFrequency: RepeatFrequency.none,
      pastBehavior: PastBehavior.countUp,
      displayUnit: DisplayUnit.days,
      icon: 'wrench',
      isMaterialSymbol: false,
      colorKey: 'mint',
      notes: '',
      isPinned: false,
      sortOrder: 0,
      isArchived: false,
      reminderOffsets: '[]',
      reminderHour: 9,
      reminderMinute: 0,
      createdAt: nowMs,
      updatedAt: nowMs,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: DayCountTheme.buildLight(),
          home: Scaffold(
            body: EventActionSheet(
              event: sinceEvent,
              settings: const AppSettings(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bike service'), findsOneWidget);
    expect(find.text('Pin'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Duplicate'), findsOneWidget);
    expect(find.text('Reset counter'), findsOneWidget);
    expect(find.text('Delete event'), findsOneWidget);

    await tester.tap(find.text('Delete event'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Bike service?'), findsOneWidget);
    expect(find.text('It moves to Recently deleted for 30 days.'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    await tester.runAsync(db.close);
  });
}
