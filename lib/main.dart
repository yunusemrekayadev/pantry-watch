import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/preferences.dart';
import 'pantry_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = SharedPreferencesAsync();
  final preferences = await PantryPreferences.load(storage);
  runApp(
    ProviderScope(
      overrides: [
        initialPreferencesProvider.overrideWithValue(preferences),
        preferencesStorageProvider.overrideWithValue(storage),
      ],
      child: const PantryApp(),
    ),
  );
}
