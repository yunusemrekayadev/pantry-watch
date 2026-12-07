import 'pantry_item.dart';

enum PantryIssue { invalidInput, missing, changed, storage }

sealed class PantryResult<T> {
  const PantryResult();
}

final class PantrySuccess<T> extends PantryResult<T> {
  const PantrySuccess(this.value);
  final T value;
}

final class PantryFailure<T> extends PantryResult<T> {
  const PantryFailure(this.issue);
  final PantryIssue issue;
}

class PantryException implements Exception {
  const PantryException(this.issue);
  final PantryIssue issue;
}

abstract interface class PantryRepository {
  Stream<PantryResult<List<PantryItem>>> watch();
  Future<PantryResult<int>> add(PantryDraft draft);
  Future<PantryResult<void>> edit(PantryItem original, PantryDraft draft);
  Future<PantryResult<int>> useOne(int id);
  Future<PantryResult<void>> remove(PantryItem item);
}
