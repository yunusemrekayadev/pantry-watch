import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../domain/pantry_item.dart';
import 'pantry_providers.dart';
import 'pantry_widgets.dart';

class InventoryPage extends ConsumerStatefulWidget {
  const InventoryPage({super.key});

  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage> {
  DateStatus? _filter;
  String _search = '';

  String _fold(String value) =>
      value.toLowerCase().replaceAll('i̇', 'i').replaceAll('ı', 'i');

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final inventory = ref.watch(inventoryProvider);
    final items = inventory.value ?? const <PantryItem>[];
    return PantryPage(
      title: Row(
        children: [
          const PantryLogo(size: 34),
          const SizedBox(width: 12),
          Flexible(child: Text(s.appTitle, overflow: TextOverflow.ellipsis)),
        ],
      ),
      actions: [
        IconButton.filledTonal(
          tooltip: s.settings,
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.tune_rounded),
        ),
        const SizedBox(width: 12),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(s.add),
      ),
      children: [
        _InventoryHero(items: items, today: today),
        const SizedBox(height: 20),
        ...inventory.when(
          loading: () => [const LinearProgressIndicator()],
          error: (_, _) => [const PantryReadError()],
          data: (items) {
            if (items.isEmpty) {
              return [
                EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: s.empty,
                  body: s.emptyHelp,
                ),
              ];
            }
            final groups = <DateStatus, int>{};
            final visible = <PantryItem>[];
            for (final item in items) {
              final status = item.statusOn(today);
              groups.update(status, (count) => count + 1, ifAbsent: () => 1);
              if ((_filter == null || _filter == status) &&
                  _fold(item.name).contains(_search)) {
                visible.add(item);
              }
            }
            return [
              TextField(
                onChanged: (query) =>
                    setState(() => _search = _fold(query.trim())),
                decoration: InputDecoration(
                  hintText: s.search,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(
                      color: theme.colorScheme.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (status, label, count) in [
                    (null, s.all, items.length),
                    for (final status in [
                      DateStatus.soon,
                      DateStatus.past,
                      DateStatus.undated,
                    ])
                      (status, statusLabel(s, status), groups[status] ?? 0),
                  ])
                    ChoiceChip(
                      avatar: Icon(
                        status == null
                            ? Icons.apps_rounded
                            : statusIcon(status),
                        size: 18,
                        color: _filter == status
                            ? theme.colorScheme.onPrimaryContainer
                            : status == null
                            ? theme.colorScheme.onSurfaceVariant
                            : statusColor(context, status),
                      ),
                      label: Text('$label · $count'),
                      selected: _filter == status,
                      onSelected: (selected) =>
                          setState(() => _filter = selected ? status : null),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Text(s.rows, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              if (visible.isEmpty)
                EmptyState(icon: Icons.search_off_rounded, title: s.noResults),
              LayoutBuilder(
                builder: (context, limits) {
                  final columns = limits.maxWidth >= 720 ? 2 : 1;
                  const spacing = 12.0;
                  final width =
                      (limits.maxWidth - (columns - 1) * spacing) / columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final item in visible)
                        SizedBox(
                          width: width,
                          child: _StockCard(item: item, today: today),
                        ),
                    ],
                  );
                },
              ),
            ];
          },
        ),
      ],
    );
  }
}

class _InventoryHero extends StatelessWidget {
  const _InventoryHero({required this.items, required this.today});
  final List<PantryItem> items;
  final int today;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final palette = context.palette;
    var units = 0;
    var soon = 0;
    var past = 0;
    for (final item in items) {
      units += item.quantity;
      switch (item.statusOn(today)) {
        case DateStatus.soon:
          soon++;
        case DateStatus.past:
          past++;
        case DateStatus.later || DateStatus.undated:
          break;
      }
    }
    return Container(
      decoration: BoxDecoration(
        gradient: palette.hero,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.inventory,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: palette.onHero,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            s.intro,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: palette.onHero.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, limits) {
              final columns = limits.maxWidth >= 520 ? 4 : 2;
              const spacing = 10.0;
              final width =
                  (limits.maxWidth - (columns - 1) * spacing) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final (icon, value, label) in [
                    (Icons.inventory_2_outlined, items.length, s.statItems),
                    (Icons.layers_outlined, units, s.statUnits),
                    (Icons.schedule_rounded, soon, s.statSoon),
                    (Icons.error_outline_rounded, past, s.statPast),
                  ])
                    SizedBox(
                      width: width,
                      child: _HeroStat(icon: icon, value: value, label: label),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final onHero = context.palette.onHero;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: onHero.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: onHero.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(icon, color: onHero, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: onHero.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard({required this.item, required this.today});
  final PantryItem item;
  final int today;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final status = item.statusOn(today);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/item/${item.id}'),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: statusColor(context, status)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                  child: Row(
                    children: [
                      LocationAvatar(item.location),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              '${locationLabel(s, item.location)} · ${s.unitCount(item.quantity)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                DateBadge(status),
                                if (item.dateDay case final day?)
                                  Text(
                                    MaterialLocalizations.of(context)
                                        .formatShortDate(dateFromDay(day)),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
