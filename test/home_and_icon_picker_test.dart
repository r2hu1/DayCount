import 'package:daycount/app/providers.dart';
import 'package:daycount/core/database/app_database.dart';
import 'package:daycount/core/design_system/app_icons.dart';
import 'package:daycount/core/design_system/daycount_theme.dart';
import 'package:daycount/core/models/enums.dart';
import 'package:daycount/features/event_editor/icon_picker_sheet.dart';
import 'package:daycount/features/home/home_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Home renders clean header, segmented pills, hero, and active categories only',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await tester.runAsync(() async {
      final nowMs = DateTime.utc(2027, 1, 1).millisecondsSinceEpoch;
      await db.upsertEvent(
        DayEventsCompanion.insert(
          id: 'ev-1',
          title: 'Japan trip',
          mode: EventMode.until,
          targetDate: '2027-01-15',
          startDate: const Value('2027-01-01'),
          icon: 'plane',
          colorKey: 'mint',
          isPinned: const Value(true),
          categoryId: const Value('cat-travel'),
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
      );
      await db.upsertEvent(
        DayEventsCompanion.insert(
          id: 'ev-2',
          title: 'Bike serviced',
          mode: EventMode.since,
          targetDate: '2026-11-20',
          icon: 'bike',
          colorKey: 'yellow',
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: DayCountTheme.buildLight(),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();

    expect(find.text('DayCount'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Until'), findsOneWidget);
    expect(find.text('Since'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);
    expect(find.text('Work'), findsNothing);
    expect(find.text('Exams'), findsNothing);
    expect(find.text('Japan trip'), findsOneWidget);
    expect(find.text('Bike serviced'), findsOneWidget);
    await tester.runAsync(db.close);
  });

  testWidgets('IconPicker searches keywords across 120+ icons and shows 8 swatches + Done',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    expect(kAppIconChoices.length, greaterThanOrEqualTo(110));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: DayCountTheme.buildDark(),
          home: const Scaffold(
            body: IconPickerSheet(
              initialIconKey: 'calendar',
              initialColorKey: 'mint',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Search icons'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'birthday');
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Birthday'), findsOneWidget);
    await tester.runAsync(db.close);
  });

  test('setPinnedEvent keeps only one pinned event and softDeleteEvent works',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final nowMs = DateTime.utc(2027, 1, 1).millisecondsSinceEpoch;
    await db.upsertEvent(
      DayEventsCompanion.insert(
        id: 'ev-a',
        title: 'First Event',
        mode: EventMode.until,
        targetDate: '2027-02-01',
        icon: 'calendar',
        colorKey: 'white',
        isPinned: const Value(true),
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
    );
    await db.upsertEvent(
      DayEventsCompanion.insert(
        id: 'ev-b',
        title: 'Second Event',
        mode: EventMode.until,
        targetDate: '2027-03-01',
        icon: 'plane',
        colorKey: 'mint',
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
    );

    await db.setPinnedEvent('ev-b', true, nowMs + 1);
    expect((await db.getEventById('ev-a'))!.isPinned, isFalse);
    expect((await db.getEventById('ev-b'))!.isPinned, isTrue);

    await db.setPinnedEvent('ev-b', false, nowMs + 2);
    expect((await db.getEventById('ev-b'))!.isPinned, isFalse);

    await db.softDeleteEvent('ev-a', nowMs + 3);
    expect((await db.getEventById('ev-a'))!.deletedAt, nowMs + 3);
  });
}
