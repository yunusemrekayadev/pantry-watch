import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/preferences.dart';
import 'pantry_widgets.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _change(Future<bool> Function() write) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final success = await write();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = !success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final heading = Theme.of(context).textTheme.titleLarge;
    final preferences = ref.watch(preferencesProvider);
    final controller = ref.read(preferencesProvider.notifier);
    return PantryPage(
      title: s.settings,
      maxWidth: 580,
      children: [
        Text(s.theme, style: heading),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (mode, label) in [
              (ThemeMode.system, s.system),
              (ThemeMode.light, s.light),
              (ThemeMode.dark, s.dark),
            ])
              ChoiceChip(
                label: Text(label),
                selected: preferences.theme == mode,
                onSelected: _saving
                    ? null
                    : (selected) {
                        if (selected) _change(() => controller.setTheme(mode));
                      },
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(s.language, style: heading),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (language, label) in [
              ('en', s.english),
              ('tr', s.turkish),
            ])
              ChoiceChip(
                label: Text(label),
                selected: preferences.language == language,
                onSelected: _saving
                    ? null
                    : (selected) {
                        if (selected) {
                          _change(() => controller.setLanguage(language));
                        }
                      },
              ),
          ],
        ),
        if (_saving) const LinearProgressIndicator(),
        if (_failed)
          Semantics(liveRegion: true, child: Text(s.preferencesError)),
      ],
    );
  }
}
