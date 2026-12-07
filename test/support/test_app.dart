import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantry_watch/features/pantry/domain/pantry_item.dart';
import 'package:pantry_watch/features/pantry/domain/pantry_repository.dart';
import 'package:pantry_watch/features/pantry/presentation/pantry_providers.dart';
import 'package:pantry_watch/pantry_app.dart';

final testDate = DateTime(2027, 3, 15, 12);

Widget testApp(PantryRepository repository) => ProviderScope(
  overrides: [
    pantryRepositoryProvider.overrideWithValue(repository),
    clockProvider.overrideWithValue(() => testDate),
  ],
  child: const PantryApp(),
);

class FixturePantryRepository implements PantryRepository {
  FixturePantryRepository(this.items);
  final List<PantryItem> items;
  bool readFailed = false;
  bool addFailed = false;
  PantryDraft? added;

  @override
  Stream<PantryResult<List<PantryItem>>> watch() async* {
    yield readFailed
        ? const PantryFailure(PantryIssue.storage)
        : PantrySuccess(items);
  }

  @override
  Future<PantryResult<int>> add(PantryDraft draft) async {
    if (addFailed) return const PantryFailure(PantryIssue.storage);
    added = draft;
    return const PantrySuccess(1);
  }

  @override
  Future<PantryResult<void>> edit(
    PantryItem original,
    PantryDraft draft,
  ) async => const PantryFailure(PantryIssue.changed);

  @override
  Future<PantryResult<int>> useOne(int id) async =>
      const PantryFailure(PantryIssue.missing);

  @override
  Future<PantryResult<void>> remove(PantryItem item) async =>
      const PantryFailure(PantryIssue.storage);
}
