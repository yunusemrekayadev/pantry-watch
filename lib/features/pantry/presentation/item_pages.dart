import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/pantry_item.dart';
import '../domain/pantry_repository.dart';
import 'pantry_providers.dart';
import 'pantry_widgets.dart';

class ItemRoute extends ConsumerWidget {
  const ItemRoute({required this.id, this.editing = false, super.key});
  final int? id;
  final bool editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = editing ? context.strings.edit : context.strings.details;
    return ref
        .watch(inventoryProvider)
        .when(
          loading: () => PantryPage(
            title: Text(title),
            children: const [LinearProgressIndicator()],
          ),
          error: (_, _) => PantryPage(
            title: Text(title),
            children: const [PantryReadError()],
          ),
          data: (items) {
            final item = items.where((entry) => entry.id == id).firstOrNull;
            if (item == null) {
              return PantryPage(
                title: Text(title),
                children: const [MissingItem()],
              );
            }
            return editing ? ItemForm(original: item) : _ItemDetail(item: item);
          },
        );
  }
}

class ItemForm extends ConsumerStatefulWidget {
  const ItemForm({this.original, super.key});
  final PantryItem? original;

  @override
  ConsumerState<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends ConsumerState<ItemForm> {
  final _form = GlobalKey<FormState>();
  late final PantryItem? _original = widget.original;
  late final _name = TextEditingController(text: _original?.name);
  late final _quantity = TextEditingController(
    text: '${_original?.quantity ?? 1}',
  );
  late StorageLocation _location =
      _original?.location ?? StorageLocation.pantry;
  late int? _day = _original?.dateDay;
  bool _saving = false;
  PantryIssue? _issue;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = ref
        .read(todayProvider)
        .clamp(firstPackageDay, lastPackageDay);
    final picked = await showDatePicker(
      context: context,
      initialDate: dateFromDay(_day ?? today),
      firstDate: dateFromDay(firstPackageDay),
      lastDate: dateFromDay(lastPackageDay),
    );
    if (mounted && picked != null) setState(() => _day = calendarDay(picked));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _issue = null;
    });
    final draft = PantryDraft(
      name: _name.text,
      quantity: PantryDraft.parseQuantity(_quantity.text)!,
      location: _location,
      dateDay: _day,
    );
    final repository = ref.read(pantryRepositoryProvider);
    final original = _original;
    final PantryResult<void> result = original == null
        ? await repository.add(draft)
        : await repository.edit(original, draft);
    if (!mounted) return;
    if (result case PantryFailure(:final issue)) {
      setState(() {
        _saving = false;
        _issue = issue;
      });
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final day = _day;
    return PantryPage(
      title: Text(_original == null ? s.add : s.edit),
      maxWidth: 620,
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                icon: Icons.shopping_basket_outlined,
                title: s.sectionItem,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _name,
                      enabled: !_saving,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: s.name,
                        prefixIcon: const Icon(Icons.label_outline_rounded),
                      ),
                      validator: (text) => PantryDraft.validName(text ?? '')
                          ? null
                          : s.nameError,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _quantity,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: s.quantity,
                        prefixIcon: const Icon(Icons.numbers_rounded),
                      ),
                      validator: (text) =>
                          PantryDraft.parseQuantity(text ?? '') == null
                          ? s.quantityError
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SectionCard(
                icon: Icons.place_outlined,
                title: s.sectionStorage,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<StorageLocation>(
                      initialValue: _location,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(16),
                      decoration: InputDecoration(
                        labelText: s.location,
                        prefixIcon: Icon(
                          locationIcon(_location),
                          color: locationColor(context, _location),
                        ),
                      ),
                      items: [
                        for (final location in StorageLocation.values)
                          DropdownMenuItem(
                            value: location,
                            child: Text(locationLabel(s, location)),
                          ),
                      ],
                      onChanged: _saving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _location = value);
                              }
                            },
                    ),
                    const SizedBox(height: 14),
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: s.packageDate,
                        prefixIcon: const Icon(Icons.event_outlined),
                        contentPadding: const EdgeInsets.fromLTRB(
                          12,
                          10,
                          8,
                          10,
                        ),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                            ),
                            onPressed: _saving ? null : _pickDate,
                            icon: const Icon(
                              Icons.calendar_month_rounded,
                              size: 18,
                            ),
                            label: Text(
                              day == null
                                  ? s.chooseDate
                                  : MaterialLocalizations.of(context)
                                        .formatShortDate(dateFromDay(day)),
                            ),
                          ),
                          if (day != null)
                            TextButton.icon(
                              onPressed: _saving
                                  ? null
                                  : () => setState(() => _day = null),
                              icon: const Icon(Icons.close_rounded, size: 18),
                              label: Text(s.clearDate),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_saving) ...[
                const SizedBox(height: 14),
                const LinearProgressIndicator(),
              ],
              if (_issue case final issue?) ...[
                const SizedBox(height: 14),
                StatusMessage(
                  icon: Icons.error_outline_rounded,
                  message: issueLabel(s, issue),
                  error: true,
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(s.save),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ItemDetail extends ConsumerStatefulWidget {
  const _ItemDetail({required this.item});
  final PantryItem item;

  @override
  ConsumerState<_ItemDetail> createState() => _ItemDetailState();
}

class _ItemDetailState extends ConsumerState<_ItemDetail> {
  bool _busy = false;
  PantryIssue? _issue;

  Future<void> _useOne() async {
    setState(() {
      _busy = true;
      _issue = null;
    });
    final result = await ref
        .read(pantryRepositoryProvider)
        .useOne(widget.item.id);
    if (!mounted) return;
    if (result is PantrySuccess<int> && result.value == 0) {
      context.go('/');
      return;
    }
    setState(() {
      _busy = false;
      _issue = result is PantryFailure<int> ? result.issue : null;
    });
  }

  Future<void> _remove() async {
    final s = context.strings;
    final original = widget.item;
    setState(() {
      _busy = true;
      _issue = null;
    });
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: Text(s.delete),
        content: Text(s.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.remove),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirm != true) {
      setState(() => _busy = false);
      return;
    }
    final result = await ref.read(pantryRepositoryProvider).remove(original);
    if (!mounted) return;
    if (result is PantrySuccess<void>) {
      context.go('/');
      return;
    }
    setState(() {
      _busy = false;
      _issue = (result as PantryFailure<void>).issue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final item = widget.item;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = item.statusOn(ref.watch(todayProvider));
    final accent = locationColor(context, item.location);
    final date = item.dateDay;
    return PantryPage(
      title: Text(s.details),
      maxWidth: 620,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: 0.20),
                      accent.withValues(alpha: 0.04),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    LocationAvatar(item.location, size: 64),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: theme.textTheme.headlineSmall),
                          const SizedBox(height: 4),
                          Text(
                            '${locationLabel(s, item.location)} · ${s.unitCount(item.quantity)}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 10),
                          DateBadge(status),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Fact(
                        icon: Icons.layers_outlined,
                        label: s.remaining,
                        value: '${item.quantity}',
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: _Fact(
                        icon: Icons.event_outlined,
                        label: s.dateLabel,
                        value: date == null
                            ? s.notSet
                            : MaterialLocalizations.of(context)
                                  .formatShortDate(dateFromDay(date)),
                        color: statusColor(context, status),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _busy ? null : _useOne,
          icon: const Icon(Icons.remove_circle_outline_rounded),
          label: Text(s.useOne),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => context.push('/item/${item.id}/edit'),
                icon: const Icon(Icons.edit_outlined),
                label: Text(s.editAction),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.error.withValues(alpha: 0.4)),
                ),
                onPressed: _busy ? null : _remove,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(s.delete),
              ),
            ),
          ],
        ),
        if (_issue case final issue?) ...[
          const SizedBox(height: 14),
          StatusMessage(
            icon: Icons.error_outline_rounded,
            message: issueLabel(s, issue),
            error: true,
          ),
        ],
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: colors.onSurfaceVariant),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color ?? colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
