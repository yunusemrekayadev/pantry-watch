import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pantry_watch/features/pantry/data/drift_pantry_repository.dart';
import 'package:pantry_watch/features/pantry/data/pantry_database.dart';
import 'package:pantry_watch/features/pantry/domain/pantry_item.dart';
import 'package:pantry_watch/features/pantry/domain/pantry_repository.dart';
import 'package:pantry_watch/main.dart' as app;
import 'package:path/path.dart' as path;

import '../test/support/test_app.dart';

Future<void> waitFor(WidgetTester tester, Finder target) async {
  final wait = Stopwatch()..start();
  while (target.evaluate().isEmpty &&
      wait.elapsed < const Duration(seconds: 12)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      165,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
  }
  await tester.ensureVisible(target);
  await waitFor(tester, target.hitTestable());
  await tester.tap(target.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('starts the installed app and loads native inventory', (
    tester,
  ) async {
    await app.main();
    await waitFor(tester, find.text('Pantry Watch'));
    await waitFor(tester, find.text('Add item'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
    'adds dated stock, consumes a unit, edits it, and reopens the database',
    (tester) async {
      final temp = await Directory.systemTemp.createTemp('pantry-flow-');
      Future<PantryDatabase> open() async => PantryDatabase(
        NativeDatabase(File(path.join(temp.path, 'stock.sqlite'))),
      );
      var database = await open();
      addTearDown(() async {
        await database.close();
        await temp.delete(recursive: true);
      });
      await tester.pumpWidget(testApp(DriftPantryRepository(database)));
      await waitFor(tester, find.text('Your inventory is empty'));
      await tap(tester, 'Add item');
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Frozen peas');
      await tester.enterText(fields.at(1), '3');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap(tester, 'Pantry');
      await tap(tester, 'Freezer');
      await tap(tester, 'Choose date');
      await tap(tester, 'OK');
      await tap(tester, 'Save item');
      await waitFor(tester, find.text('All items · 1'));
      await tap(tester, 'Frozen peas');
      await waitFor(tester, find.text('Freezer · 3 units'));
      await tap(tester, 'Use one');
      await waitFor(tester, find.text('Freezer · 2 units'));
      await tap(tester, 'Edit');
      await tap(tester, 'Clear date');
      await tap(tester, 'Save item');
      await waitFor(tester, find.text('No date'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await waitFor(tester, find.text('Pantry Watch'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      await database.close();
      database = await open();
      final reopened = DriftPantryRepository(database);
      final stock =
          await reopened.watch().first as PantrySuccess<List<PantryItem>>;
      expect(stock.value.single.name, 'Frozen peas');
      expect(stock.value.single.quantity, 2);
      expect(stock.value.single.dateDay, isNull);
      await tester.pumpWidget(testApp(reopened));
      await waitFor(tester, find.text('All items · 1'));
      await tap(tester, 'Frozen peas');
      await waitFor(tester, find.text('Freezer · 2 units'));
      await tap(tester, 'Remove item');
      await tap(tester, 'Remove');
      await waitFor(tester, find.text('Your inventory is empty'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
