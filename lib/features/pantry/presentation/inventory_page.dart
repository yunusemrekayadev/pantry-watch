import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
      value.toLowerCase().replaceAll('i\u0307', 'i').replaceAll('ı', 'i');

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final inventory = ref.watch(inventoryProvider);
    return PantryPage(
      title: s.appTitle,
      actions: [
        TextButton(
          onPressed: () => context.push('/settings'),
          child: Text(s.settings),
        ),
        const SizedBox(width: 8),
      ],
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.inventory,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.intro,
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
                const SizedBox(height: 17),
                FilledButton.icon(
                  onPressed: () => context.push('/new'),
                  icon: const Icon(Icons.add),
                  label: Text(s.add),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        ...inventory.when(
          loading: () => [const LinearProgressIndicator()],
          error: (_, _) => [const PantryReadError()],
          data: (items) {
            if (items.isEmpty) {
              return [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          color: colors.primary,
                          size: 30,
                        ),
                        const SizedBox(height: 10),
                        Text(s.empty, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text(s.emptyHelp),
                      ],
                    ),
                  ),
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
              Wrap(
                spacing: 8,
                runSpacing: 6,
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
                      label: Text('$label · $count'),
                      selected: _filter == status,
                      onSelected: (selected) =>
                          setState(() => _filter = selected ? status : null),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (query) =>
                    setState(() => _search = _fold(query.trim())),
                decoration: InputDecoration(
                  labelText: s.search,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 18),
              Text(s.rows, style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              if (visible.isEmpty) Text(s.noResults),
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

class _StockCard extends StatelessWidget {
  const _StockCard({required this.item, required this.today});
  final PantryItem item;
  final int today;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/item/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 5),
              Text(
                '${locationLabel(s, item.location)} · ${s.unitCount(item.quantity)}',
              ),
              const SizedBox(height: 9),
              Wrap(
                spacing: 10,
                runSpacing: 7,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DateBadge(item.statusOn(today)),
                  if (item.dateDay case final day?)
                    Text(
                      MaterialLocalizations.of(context)
                          .formatShortDate(dateFromDay(day)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
