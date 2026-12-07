enum StorageLocation { pantry, fridge, freezer }

enum DateStatus { undated, past, soon, later }

const _millisecondsPerDay = Duration.millisecondsPerDay;

int calendarDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    _millisecondsPerDay;

DateTime dateFromDay(int day) =>
    DateTime.fromMillisecondsSinceEpoch(day * _millisecondsPerDay, isUtc: true);

final firstPackageDay = calendarDay(DateTime.utc(1900));
final lastPackageDay = calendarDay(DateTime.utc(2200, 12, 31));

class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.location,
    required this.dateDay,
    required this.revision,
  });

  final int id;
  final String name;
  final int quantity;
  final StorageLocation location;
  final int? dateDay;
  final int revision;

  DateStatus statusOn(int today) {
    final date = dateDay;
    if (date == null) return DateStatus.undated;
    if (date < today) return DateStatus.past;
    if (date <= today + 7) return DateStatus.soon;
    return DateStatus.later;
  }
}

class PantryDraft {
  const PantryDraft({
    required this.name,
    required this.quantity,
    required this.location,
    this.dateDay,
  });

  final String name;
  final int quantity;
  final StorageLocation location;
  final int? dateDay;

  static const maxQuantity = 9999;
  static final _controlCharacters = RegExp(r'[\x00-\x1f\x7f-\x9f]');

  static bool validName(String input) {
    final name = input.trim();
    return name.isNotEmpty &&
        name.runes.length <= 80 &&
        !_controlCharacters.hasMatch(name);
  }

  static int? parseQuantity(String input) {
    final text = input.trim();
    if (!RegExp(r'^[0-9]{1,4}$').hasMatch(text)) return null;
    final value = int.tryParse(text);
    return value != null && value >= 1 && value <= maxQuantity ? value : null;
  }

  bool get isValid {
    final date = dateDay;
    return validName(name) &&
        quantity >= 1 &&
        quantity <= maxQuantity &&
        (date == null || date >= firstPackageDay && date <= lastPackageDay);
  }
}
