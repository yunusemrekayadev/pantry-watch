import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_watch/features/pantry/domain/pantry_item.dart';

import 'support/test_app.dart';

Future<void> select(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('filters and searches the inventory on a narrow screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(365, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final today = calendarDay(testDate);
    final repository = FixturePantryRepository([
      PantryItem(
        id: 1,
        name: 'Yoğurt',
        quantity: 2,
        location: StorageLocation.fridge,
        dateDay: today + 2,
        revision: 0,
      ),
      const PantryItem(
        id: 2,
        name: 'Rice',
        quantity: 1,
        location: StorageLocation.pantry,
        dateDay: null,
        revision: 0,
      ),
    ]);
    await tester.pumpWidget(testApp(repository));
    await tester.pumpAndSettle();
    await select(tester, 'Within 7 days · 1');
    expect(find.text('Rice'), findsNothing);
    await tester.enterText(find.byType(TextField), 'yoğurt');
    await tester.pumpAndSettle();
    await select(tester, 'Yoğurt');
    expect(find.text('Fridge · 2 units'), findsOneWidget);
    expect(find.text('Mar 17, 2027'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('validates the add form and retains it after a write error', (
    tester,
  ) async {
    final repository = FixturePantryRepository([])..addFailed = true;
    await tester.pumpWidget(testApp(repository));
    await tester.pumpAndSettle();
    await select(tester, 'Add item');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '0');
    await select(tester, 'Save item');
    expect(find.textContaining('1–80 characters'), findsOneWidget);
    expect(find.textContaining('1 to 9,999'), findsOneWidget);
    await tester.enterText(fields.at(0), 'Tomatoes');
    await tester.enterText(fields.at(1), '3');
    await select(tester, 'Save item');
    expect(
      find.text('The inventory change could not be saved.'),
      findsOneWidget,
    );
    repository.addFailed = false;
    await select(tester, 'Save item');
    expect(repository.added?.name, 'Tomatoes');
    expect(repository.added?.quantity, 3);
    expect(repository.added?.dateDay, isNull);
    expect(find.text('Your inventory is empty'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('retries a failed read and applies Turkish and dark appearance', (
    tester,
  ) async {
    final repository = FixturePantryRepository([])..readFailed = true;
    await tester.pumpWidget(testApp(repository));
    await tester.pumpAndSettle();
    expect(find.text('Inventory could not be loaded.'), findsOneWidget);
    repository.readFailed = false;
    await select(tester, 'Try again');
    expect(find.text('Your inventory is empty'), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await select(tester, 'Dark');
    await select(tester, 'Türkçe');
    final title = find.text('Ayarlar');
    expect(title, findsOneWidget);
    expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
    await select(tester, 'English');
    await select(tester, 'Light');
    expect(
      Theme.of(tester.element(find.text('Appearance'))).brightness,
      Brightness.light,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
