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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final preferences = ref.watch(preferencesProvider);
    final controller = ref.read(preferencesProvider.notifier);
    return PantryPage(
      title: Text(s.settings),
      maxWidth: 580,
      children: [
        SectionCard(
          icon: Icons.palette_outlined,
          title: s.theme,
          subtitle: s.themeHelp,
          child: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              for (final (mode, label, icon) in [
                (ThemeMode.system, s.system, Icons.brightness_auto_outlined),
                (ThemeMode.light, s.light, Icons.light_mode_outlined),
                (ThemeMode.dark, s.dark, Icons.dark_mode_outlined),
              ])
                ButtonSegment(
                  value: mode,
                  icon: Icon(icon),
                  label: Text(label),
                ),
            ],
            selected: {preferences.theme},
            onSelectionChanged: _saving
                ? null
                : (selection) =>
                      _change(() => controller.setTheme(selection.single)),
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          icon: Icons.translate_rounded,
          title: s.language,
          subtitle: s.languageHelp,
          child: Column(
            children: [
              for (final (language, label, code) in [
                ('en', s.english, 'EN'),
                ('tr', s.turkish, 'TR'),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _LanguageTile(
                    code: code,
                    label: label,
                    selected: preferences.language == language,
                    onTap: _saving || preferences.language == language
                        ? null
                        : () => _change(() => controller.setLanguage(language)),
                  ),
                ),
            ],
          ),
        ),
        if (_saving) ...[
          const SizedBox(height: 14),
          const LinearProgressIndicator(),
        ],
        if (_failed) ...[
          const SizedBox(height: 14),
          StatusMessage(
            icon: Icons.error_outline_rounded,
            message: s.preferencesError,
            error: true,
          ),
        ],
        const SizedBox(height: 14),
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.55),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline_rounded, color: colors.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.privacyTitle, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        s.privacyBody,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Opacity(
            opacity: 0.8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PantryLogo(size: 22),
                const SizedBox(width: 8),
                Text(s.appTitle, style: theme.textTheme.labelLarge),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.code,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String code;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.primary
                        : colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    code,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: selected ? colors.onPrimary : colors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? colors.primary : colors.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
