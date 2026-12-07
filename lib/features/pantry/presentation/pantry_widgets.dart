import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

String statusLabel(AppLocalizations strings, DateStatus status) =>
    switch (status) {
      DateStatus.past => strings.past,
      DateStatus.soon => strings.soon,
      DateStatus.later => strings.later,
      DateStatus.undated => strings.undated,
    };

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
    super.key,
  });
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            children: children,
          ),
        ),
      ),
    ),
  );
}

class PantryReadError extends ConsumerWidget {
  const PantryReadError({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(context.strings.readError),
      TextButton(
        onPressed: () => ref.invalidate(inventoryProvider),
        child: Text(context.strings.retry),
      ),
    ],
  );
}

class MissingItem extends StatelessWidget {
  const MissingItem({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(context.strings.missing),
      TextButton(
        onPressed: () => context.go('/'),
        child: Text(context.strings.back),
      ),
    ],
  );
}

class DateBadge extends StatelessWidget {
  const DateBadge(this.status, {super.key});
  final DateStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      DateStatus.past => (scheme.errorContainer, scheme.onErrorContainer),
      DateStatus.soon => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      DateStatus.later || DateStatus.undated => (
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Text(
          statusLabel(context.strings, status),
          style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
