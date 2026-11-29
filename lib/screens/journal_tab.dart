import 'package:flutter/material.dart';

import '../data/crops.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/crop_badge.dart';
import 'crop_detail_screen.dart';

String _typeLabel(String type) => S.t('type_$type');

IconData _typeIcon(String type) {
  switch (type) {
    case EntryType.sown:
      return Icons.grain;
    case EntryType.planted:
      return Icons.park_outlined;
    case EntryType.harvested:
      return Icons.shopping_basket_outlined;
    default:
      return Icons.notes;
  }
}

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Cuaderno de huerta: anotaciones con fecha real de siembra, plantación,
/// cosecha y notas. Alimenta los avisos de rotación.
class JournalTab extends StatelessWidget {
  const JournalTab({super.key, required this.gardenId});

  final String gardenId;

  Future<void> _save(BuildContext context, void Function(Garden g) change) async {
    final state = AppScope.of(context);
    final current = state.gardenById(gardenId);
    if (current == null) return;
    final g = current.copy();
    change(g);
    await state.saveGarden(g);
  }

  Future<void> _add(BuildContext context, Garden g) async {
    final entry = await showDialog<JournalEntry>(
      context: context,
      builder: (ctx) => _EntryDialog(garden: g),
    );
    if (entry == null || !context.mounted) return;
    await _save(context, (g) => g.journal.add(entry));
  }

  Future<void> _delete(BuildContext context, JournalEntry e) async {
    final messenger = ScaffoldMessenger.of(context);
    await _save(context, (g) => g.journal.removeWhere((x) => x.id == e.id));
    messenger.showSnackBar(SnackBar(
      content: Text(S.t('entry_deleted')),
      action: SnackBarAction(
        label: S.t('undo'),
        onPressed: () {
          if (context.mounted) _save(context, (g) => g.journal.add(e));
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final lang = state.lang;
    final g = state.gardenById(gardenId);
    if (g == null) return const SizedBox.shrink();
    final theme = Theme.of(context);

    final entries = [...g.journal]..sort((a, b) {
        final c = b.date.compareTo(a.date);
        return c != 0 ? c : b.id.compareTo(a.id);
      });

    final children = <Widget>[
      FilledButton.icon(
        icon: const Icon(Icons.add),
        label: Text(S.t('journal_add')),
        onPressed: () => _add(context, g),
      ),
      const SizedBox(height: 8),
    ];

    if (entries.isEmpty) {
      children.add(Padding(
        padding: const EdgeInsets.all(24),
        child: Text(S.t('journal_empty'), textAlign: TextAlign.center),
      ));
    } else {
      int? year;
      for (final e in entries) {
        if (e.year != year) {
          year = e.year;
          children.add(Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
            child: Text('$year', style: theme.textTheme.titleMedium),
          ));
        }
        final crop = e.cropId == null ? null : cropById(e.cropId!);
        children.add(Card(
          child: ListTile(
            leading: crop != null
                ? CropBadge(crop: crop)
                : CircleAvatar(child: Icon(_typeIcon(e.type))),
            title: Text(
              crop != null
                  ? '${crop.name(lang)} · ${_typeLabel(e.type)}'
                  : _typeLabel(e.type),
            ),
            subtitle: Text(
              e.note.isEmpty
                  ? formatDate(e.dateTime)
                  : '${formatDate(e.dateTime)}\n${e.note}',
            ),
            isThreeLine: e.note.isNotEmpty,
            onTap: crop == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => CropDetailScreen(crop: crop, zone: g.zone))),
            trailing: IconButton(
              tooltip: S.t('delete'),
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, e),
            ),
          ),
        ));
      }
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: children,
    );
  }
}

class _EntryDialog extends StatefulWidget {
  const _EntryDialog({required this.garden});

  final Garden garden;

  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  String _type = EntryType.sown;
  String? _cropId;
  DateTime _date = DateTime.now();
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.lang;
    final inGarden = widget.garden.items.keys.toSet();
    final crops = [...kCrops]..sort((a, b) {
        // Primero los cultivos de esta huerta, después el resto.
        final ia = inGarden.contains(a.id) ? 0 : 1;
        final ib = inGarden.contains(b.id) ? 0 : 1;
        if (ia != ib) return ia - ib;
        return a.name(lang).compareTo(b.name(lang));
      });
    final needsCrop = _type != EntryType.note;
    final valid = !needsCrop || _cropId != null;

    return AlertDialog(
      title: Text(S.t('journal_add')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              children: [
                for (final t in EntryType.all)
                  ChoiceChip(
                    label: Text(_typeLabel(t)),
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _cropId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: S.t('crop'),
                hintText: needsCrop ? S.t('choose_crop') : null,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                for (final c in crops)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text('${c.emoji}  ${c.name(lang)}'),
                  ),
              ],
              onChanged: (v) => setState(() => _cropId = v),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.event),
              label: Text('${S.t('date')}: ${formatDate(_date)}'),
              onPressed: _pickDate,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: S.t('note_optional'),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(S.t('cancel')),
        ),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(
                    context,
                    JournalEntry(
                      id: AppState.newId(),
                      type: _type,
                      date: JournalEntry.formatDate(_date),
                      cropId: _cropId,
                      note: _note.text.trim(),
                    ),
                  )
              : null,
          child: Text(S.t('save')),
        ),
      ],
    );
  }
}
