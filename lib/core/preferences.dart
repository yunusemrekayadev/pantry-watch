import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PantryPreferences {
  const PantryPreferences({
    this.theme = ThemeMode.system,
    this.language = 'en',
  });
  final ThemeMode theme;
  final String language;

  static Future<PantryPreferences> load(SharedPreferencesAsync storage) async {
    try {
      final theme = await storage.getString('appearance');
      final language = await storage.getString('language');
      return PantryPreferences(
        theme:
            ThemeMode.values
                .where((value) => value.name == theme)
                .firstOrNull ??
            ThemeMode.system,
        language: language == 'tr' ? 'tr' : 'en',
      );
    } on Exception {
      return const PantryPreferences();
    }
  }
}

final initialPreferencesProvider = Provider((_) => const PantryPreferences());
final preferencesStorageProvider = Provider<SharedPreferencesAsync?>(
  (_) => null,
);
final preferencesProvider =
    NotifierProvider<PreferencesController, PantryPreferences>(
      PreferencesController.new,
    );

class PreferencesController extends Notifier<PantryPreferences> {
  @override
  PantryPreferences build() => ref.watch(initialPreferencesProvider);

  Future<bool> setTheme(ThemeMode theme) async {
    try {
      await ref
          .read(preferencesStorageProvider)
          ?.setString('appearance', theme.name);
      if (ref.mounted) {
        state = PantryPreferences(theme: theme, language: state.language);
      }
      return true;
    } on Exception {
      return false;
    }
  }

  Future<bool> setLanguage(String language) async {
    if (language != 'en' && language != 'tr') return false;
    try {
      await ref
          .read(preferencesStorageProvider)
          ?.setString('language', language);
      if (ref.mounted) {
        state = PantryPreferences(theme: state.theme, language: language);
      }
      return true;
    } on Exception {
      return false;
    }
  }
}
