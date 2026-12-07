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
            title: title,
            children: const [LinearProgressIndicator()],
          ),
          error: (_, _) =>
              PantryPage(title: title, children: const [PantryReadError()]),
          data: (items) {
            final item = items.where((entry) => entry.id == id).firstOrNull;
            if (item == null) {
              return PantryPage(title: title, children: const [MissingItem()]);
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
    return PantryPage(
      title: _original == null ? s.add : s.edit,
      maxWidth: 620,
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: s.name),
                validator: (text) =>
                    PantryDraft.validName(text ?? '') ? null : s.nameError,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _quantity,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: s.quantity),
                validator: (text) =>
                    PantryDraft.parseQuantity(text ?? '') == null
                    ? s.quantityError
                    : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<StorageLocation>(
                initialValue: _location,
                isExpanded: true,
                decoration: InputDecoration(labelText: s.location),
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
                        if (value != null) setState(() => _location = value);
                      },
              ),
              const SizedBox(height: 15),
              InputDecorator(
                decoration: InputDecoration(labelText: s.packageDate),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: _saving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        _day == null
                            ? s.chooseDate
                            : MaterialLocalizations.of(context)
                                  .formatShortDate(dateFromDay(_day!)),
                      ),
                    ),
                    if (_day != null)
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() => _day = null),
                        child: Text(s.clearDate),
                      ),
                  ],
                ),
              ),
              if (_saving) const LinearProgressIndicator(),
              if (_issue case final issue?) ...[
                const SizedBox(height: 12),
                Semantics(liveRegion: true, child: Text(issueLabel(s, issue))),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(s.save),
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
        title: Text(s.delete),
        content: Text(s.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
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
    return PantryPage(
      title: s.details,
      maxWidth: 620,
      children: [
        Text(item.name, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          '${locationLabel(s, item.location)} · ${s.unitCount(item.quantity)}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 7,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DateBadge(item.statusOn(ref.watch(todayProvider))),
            if (item.dateDay case final day?)
              Text(
                MaterialLocalizations.of(context)
                    .formatShortDate(dateFromDay(day)),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : _useOne,
              icon: const Icon(Icons.remove),
              label: Text(s.useOne),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => context.push('/item/${item.id}/edit'),
              child: Text(s.editAction),
            ),
            TextButton(
              onPressed: _busy ? null : _remove,
              child: Text(s.delete),
            ),
          ],
        ),
        if (_issue case final issue?) ...[
          const SizedBox(height: 12),
          Semantics(liveRegion: true, child: Text(issueLabel(s, issue))),
        ],
      ],
    );
  }
}
