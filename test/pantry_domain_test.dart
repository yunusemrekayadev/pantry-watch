import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_watch/features/pantry/domain/pantry_item.dart';

void main() {
  test('date status includes today and the seventh day', () {
    DateStatus classify(int? day) => PantryItem(
      id: 1,
      name: 'Oats',
      quantity: 3,
      location: StorageLocation.pantry,
      dateDay: day,
      revision: 0,
    ).statusOn(100);
    expect(
      [
        classify(99),
        classify(100),
        classify(107),
        classify(108),
        classify(null),
      ],
      [
        DateStatus.past,
        DateStatus.soon,
        DateStatus.soon,
        DateStatus.later,
        DateStatus.undated,
      ],
    );
  });

  test('calendar dates cross a leap day independently of time of day', () {
    final day = calendarDay(DateTime(2028, 2, 28, 23, 59));
    expect(calendarDay(DateTime(2028, 2, 29)), day + 1);
    expect(dateFromDay(day + 2), DateTime.utc(2028, 3, 1));
  });

  test('validates names, decimal quantities, and the supported date range', () {
    expect(PantryDraft.validName('  '), isFalse);
    expect(PantryDraft.validName('Yoğurt'), isTrue);
    expect(PantryDraft.validName('text\u0000'), isFalse);
    expect(PantryDraft.validName('a' * 81), isFalse);
    for (final text in ['0', '-1', '10000', '1.1', '0x10', '+4', '']) {
      expect(PantryDraft.parseQuantity(text), isNull);
    }
    expect(PantryDraft.parseQuantity(' 9999 '), 9999);
    expect(
      PantryDraft(
        name: 'Rice',
        quantity: 2,
        location: StorageLocation.pantry,
        dateDay: firstPackageDay - 1,
      ).isValid,
      isFalse,
    );
    expect(
      PantryDraft(
        name: 'Rice',
        quantity: 2,
        location: StorageLocation.pantry,
        dateDay: lastPackageDay,
      ).isValid,
      isTrue,
    );
  });
}
