import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/drift_pantry_repository.dart';
import '../data/pantry_database.dart';
import '../domain/pantry_item.dart';
import '../domain/pantry_repository.dart';

final pantryRepositoryProvider = Provider<PantryRepository>((ref) {
  final database = PantryDatabase.local();
  ref.onDispose(() => unawaited(database.close()));
  return DriftPantryRepository(database);
});

final inventoryProvider = StreamProvider<List<PantryItem>>(
  (ref) => ref
      .watch(pantryRepositoryProvider)
      .watch()
      .map(
        (event) => switch (event) {
          PantrySuccess(:final value) => value,
          PantryFailure(:final issue) => throw PantryException(issue),
        },
      ),
  retry: (_, _) => null,
);

final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);
final todayProvider = Provider<int>((ref) {
  final now = ref.watch(clockProvider)();
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(tomorrow.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return calendarDay(now);
});
