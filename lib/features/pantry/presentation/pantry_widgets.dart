import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/pantry_item.dart';
import '../domain/pantry_repository.dart';
import 'pantry_providers.dart';

extension LocalizedPantry on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this)!;
}

String locationLabel(AppLocalizations strings, StorageLocation location) =>
    switch (location) {
      StorageLocation.pantry => strings.pantry,
      StorageLocation.fridge => strings.fridge,
      StorageLocation.freezer => strings.freezer,
    };

IconData locationIcon(StorageLocation location) => switch (location) {
  StorageLocation.pantry => Icons.shelves,
  StorageLocation.fridge => Icons.kitchen_outlined,
  StorageLocation.freezer => Icons.ac_unit_rounded,
};

Color locationColor(BuildContext context, StorageLocation location) {
  final palette = context.palette;
  return switch (location) {
    StorageLocation.pantry => palette.pantry,
    StorageLocation.fridge => palette.fridge,
    StorageLocation.freezer => palette.freezer,
  };
}

String statusLabel(AppLocalizations strings, DateStatus status) =>
    switch (status) {
      DateStatus.past => strings.past,
      DateStatus.soon => strings.soon,
      DateStatus.later => strings.later,
      DateStatus.undated => strings.undated,
    };

IconData statusIcon(DateStatus status) => switch (status) {
  DateStatus.past => Icons.error_outline_rounded,
  DateStatus.soon => Icons.schedule_rounded,
  DateStatus.later => Icons.check_circle_outline_rounded,
  DateStatus.undated => Icons.event_busy_outlined,
};

Color statusColor(BuildContext context, DateStatus status) {
  final palette = context.palette;
  return switch (status) {
    DateStatus.past => palette.past,
    DateStatus.soon => palette.soon,
    DateStatus.later => palette.fresh,
    DateStatus.undated => Theme.of(context).colorScheme.onSurfaceVariant,
  };
}

String issueLabel(AppLocalizations strings, PantryIssue issue) =>
    switch (issue) {
      PantryIssue.invalidInput => strings.invalidInput,
      PantryIssue.missing => strings.missing,
      PantryIssue.changed => strings.changed,
      PantryIssue.storage => strings.saveError,
    };

class PantryPage extends StatelessWidget {
  const PantryPage({
    required this.title,
    required this.children,
    this.actions,
    this.maxWidth = 1060,
    this.floatingActionButton,
    super.key,
  });
  final Widget title;
  final List<Widget> children;
  final List<Widget>? actions;
  final double maxWidth;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: title, actions: actions),
    floatingActionButton: floatingActionButton,
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              floatingActionButton == null ? 32 : 104,
            ),
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// The app mark: a rounded tile with the brand gradient.
class PantryLogo extends StatelessWidget {
  const PantryLogo({this.size = 36, super.key});
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: palette.hero,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(Icons.eco_rounded, size: size * 0.58, color: palette.onHero),
    );
  }
}

class StatusMessage extends StatelessWidget {
  const StatusMessage({
    required this.icon,
    required this.message,
    this.action,
    this.error = false,
    super.key,
  });
  final IconData icon;
  final String message;
  final Widget? action;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = error ? colors.errorContainer : colors.primaryContainer;
    final foreground = error
        ? colors.onErrorContainer
        : colors.onPrimaryContainer;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: TextStyle(color: foreground)),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

class PantryReadError extends ConsumerWidget {
  const PantryReadError({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => StatusMessage(
    icon: Icons.cloud_off_rounded,
    message: context.strings.readError,
    error: true,
    action: TextButton(
      onPressed: () => ref.invalidate(inventoryProvider),
      child: Text(context.strings.retry),
    ),
  );
}

class MissingItem extends StatelessWidget {
  const MissingItem({super.key});

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.search_off_rounded,
    title: context.strings.missing,
    action: FilledButton.tonalIcon(
      onPressed: () => context.go('/'),
      icon: const Icon(Icons.arrow_back_rounded),
      label: Text(context.strings.back),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    this.body,
    this.action,
    super.key,
  });
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: colors.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (body case final body?) ...[
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (action case final action?) ...[
              const SizedBox(height: 18),
              action,
            ],
          ],
        ),
      ),
    );
  }
}

/// A card with an icon heading that groups related content.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
    super.key,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 20, color: colors.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      if (subtitle case final subtitle?)
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class LocationAvatar extends StatelessWidget {
  const LocationAvatar(this.location, {this.size = 48, super.key});
  final StorageLocation location;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = locationColor(context, location);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(locationIcon(location), color: color, size: size * 0.5),
    );
  }
}

class DateBadge extends StatelessWidget {
  const DateBadge(this.status, {super.key});
  final DateStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(context, status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(statusIcon(status), size: 15, color: color),
            const SizedBox(width: 5),
            Text(
              statusLabel(context.strings, status),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
