import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/crops.dart';
import '../engine/layout_engine.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../data/zones.dart';
import '../widgets/advice_card.dart';
import '../widgets/crop_badge.dart';
import '../widgets/plan_view.dart';
import 'crop_detail_screen.dart';
import 'garden_form_screen.dart';
import 'journal_tab.dart';

/// Huerta abierta: pestañas Ficha, Plano y Cultivos.
class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key, required this.gardenId});

  final String gardenId;

  Future<void> _confirmDelete(BuildContext context) async {
    final state = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(S.t('delete_confirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.t('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.t('delete'))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.of(context).pop();
      await state.deleteGarden(gardenId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final g = state.gardenById(gardenId);
    if (g == null) return const Scaffold(body: SizedBox.shrink());

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(g.name),
          actions: [
            IconButton(
              tooltip: S.t('edit'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => GardenFormScreen(garden: g))),
            ),
            IconButton(
              tooltip: S.t('delete'),
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context),
            ),
          ],
          bottom: TabBar(tabs: [
            Tab(text: S.t('tab_info')),
            Tab(text: S.t('tab_plan')),
            Tab(text: S.t('tab_crops')),
            Tab(text: S.t('tab_journal')),
          ]),
        ),
        body: TabBarView(
          children: [
            _InfoTab(garden: g),
            _PlanTab(gardenId: gardenId),
            _CropsTab(zone: g.zone),
            JournalTab(gardenId: gardenId),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Ficha

class _InfoTab extends StatelessWidget {
  const _InfoTab({required this.garden});

  final Garden garden;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final profile = state.profile;
    final photo = profile?.photoPath;
    final hasPhoto = photo != null && File(photo).existsSync();
    final dims = GardenDims(
      lengthM: garden.lengthM,
      widthM: garden.widthM,
      paths: garden.paths,
      pathWidthCm: garden.pathWidthCm,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(S.t('location')),
            subtitle: Text(garden.locationText.isEmpty
                ? '—'
                : garden.locationText),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.thermostat),
            title: Text(S.t('zone')),
            subtitle: Text(zoneById(garden.zone).name(state.lang)),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.straighten),
            title: Text(S.t('measures')),
            subtitle: Text(
                '${garden.lengthM} × ${garden.widthM} m · ${garden.paths} ${S.t('paths').toLowerCase()} · ${dims.beds} ${S.t('beds')}'),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.t('members'),
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Row(children: [
                  CircleAvatar(
                    backgroundImage:
                        hasPhoto ? FileImage(File(photo)) : null,
                    child: hasPhoto
                        ? null
                        : Text((profile?.name ?? '?').substring(0, 1)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile?.name ?? ''),
                        Text(S.t('you_admin'),
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ]),
                const Divider(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.share_outlined, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(S.t('share_soon'))),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- Plano

class _PlanTab extends StatefulWidget {
  const _PlanTab({required this.gardenId});

  final String gardenId;

  @override
  State<_PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends State<_PlanTab> {
  final _len = TextEditingController();
  final _wid = TextEditingController();
  final _pw = TextEditingController();
  bool _init = false;

  static String _fmt(num v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final g = AppScope.of(context).gardenById(widget.gardenId);
      if (g != null) {
        _len.text = _fmt(g.lengthM);
        _wid.text = _fmt(g.widthM);
        _pw.text = _fmt(g.pathWidthCm);
      }
      _init = true;
    }
  }

  @override
  void dispose() {
    _len.dispose();
    _wid.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _update(void Function(Garden g) change) async {
    if (!mounted) return;
    final state = AppScope.of(context);
    final current = state.gardenById(widget.gardenId);
    if (current == null) return;
    final g = current.copy();
    change(g);
    await state.saveGarden(g);
  }

  static double? _parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  GardenDims _dims(Garden g) => GardenDims(
        lengthM: g.lengthM,
        widthM: g.widthM,
        paths: g.paths,
        pathWidthCm: g.pathWidthCm,
      );

  Future<void> _addCrops(Garden g) async {
    final available = kCrops.where((c) => !g.items.containsKey(c.id)).toList();
    if (available.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('all_added'))));
      return;
    }
    final picked = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _CropPicker(available: available),
    );
    if (picked == null || picked.isEmpty) return;

    await _update((g) {
      final dims = _dims(g);
      final used = LayoutEngine.plan(dims, g.items,
              spacing: g.spacing, rows: g.rows, gaps: g.gaps)
          .usedM2;
      final counts = LayoutEngine.suggestCounts(
        dims,
        picked,
        availableM2: g.items.isEmpty ? null : dims.usableAreaM2 - used,
        spacing: g.spacing,
      );
      g.items.addAll(counts);
    });
  }

  Future<void> _propose() => _update((g) {
        g.items = LayoutEngine.suggestCounts(
          _dims(g),
          g.items.keys.toList(),
          spacing: g.spacing,
        );
      });

  Future<void> _editRows(Garden g, Crop c) async {
    final res = await showDialog<_RowsResult>(
      context: context,
      builder: (_) => _RowsDialog(
        crop: c,
        beds: g.paths + 1,
        selected: (g.rows[c.id] ?? const <int>[]).toSet(),
        gapCm: g.gaps[c.id] ?? 0,
        lang: AppScope.of(context).lang,
      ),
    );
    if (res == null) return;
    await _update((g) {
      if (res.rows.isEmpty) {
        g.rows.remove(c.id);
        g.gaps.remove(c.id);
      } else {
        g.rows[c.id] = res.rows;
        if (res.gapCm > 0) {
          g.gaps[c.id] = res.gapCm;
        } else {
          g.gaps.remove(c.id);
        }
      }
    });
  }

  Future<void> _editSpacing(Garden g, Crop c) async {
    final cur = Spacing.of(c, g.spacing);
    final result = await showDialog<List<int>?>(
      context: context,
      builder: (ctx) => _SpacingDialog(crop: c, current: cur, lang: S.lang),
    );
    if (result == null) return;
    await _update((g) {
      if (result.isEmpty ||
          (result[0] == c.plantCm && result[1] == c.rowCm)) {
        g.spacing.remove(c.id); // vuelve al recomendado
      } else {
        g.spacing[c.id] = result;
      }
    });
  }

  String _rowsText(Garden g, Crop c) {
    final beds = g.paths + 1;
    final r = ((g.rows[c.id] ?? const <int>[]).where((b) => b >= 0 && b < beds))
        .toSet()
        .toList()
      ..sort();
    if (r.isEmpty) return S.t('rows_auto');
    final txt = '${S.t('row_label')} ${r.map((b) => b + 1).join(', ')}';
    final gap = g.gaps[c.id] ?? 0;
    return gap > 0 ? '$txt · +$gap cm' : txt;
  }

  int _step(Crop c) => c.defaultCount >= 30 ? 5 : (c.defaultCount >= 10 ? 2 : 1);

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final g = state.gardenById(widget.gardenId);
    if (g == null) return const SizedBox.shrink();
    final dims = _dims(g);
    final result = LayoutEngine.plan(dims, g.items,
        spacing: g.spacing, rows: g.rows, gaps: g.gaps);
    final lang = state.lang;
    final theme = Theme.of(context);

    final crops = kCrops.where((c) => g.items.containsKey(c.id)).toList()
      ..sort((a, b) => a.name(lang).compareTo(b.name(lang)));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // --- Medidas
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.t('measures'), style: theme.textTheme.titleSmall),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _len,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: S.t('length_m'),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) {
                        final x = _parse(v);
                        if (x != null && x > 0) _update((g) => g.lengthM = x);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _wid,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: S.t('width_m'),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) {
                        final x = _parse(v);
                        if (x != null && x > 0) _update((g) => g.widthM = x);
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: Row(children: [
                      Text(S.t('paths')),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: g.paths > 0
                            ? () => _update((g) => g.paths = g.paths - 1)
                            : null,
                      ),
                      Text('${g.paths}', style: theme.textTheme.titleMedium),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: g.paths < 12
                            ? () => _update((g) => g.paths = g.paths + 1)
                            : null,
                      ),
                    ]),
                  ),
                  SizedBox(
                    width: 130,
                    child: TextField(
                      controller: _pw,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: S.t('path_width_cm'),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) {
                        final x = int.tryParse(v.trim());
                        if (x != null && x >= 10 && x <= 150) {
                          _update((g) => g.pathWidthCm = x);
                        }
                      },
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // --- Resumen de superficie
        if (dims.valid)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Chip(
                  label: Text(
                      '${dims.beds} ${S.t('beds')} · ${(dims.bedWidthM * 100).round()} cm')),
              Chip(
                  label: Text(
                      '${S.t('usable_area')} ${dims.usableAreaM2.toStringAsFixed(1)} m²')),
              Chip(
                  label: Text(
                      '${S.t('used_area')} ${result.usedM2.toStringAsFixed(1)} m²')),
              Chip(
                  label: Text(
                      '${S.t('free_area')} ${result.freeM2.toStringAsFixed(1)} m²')),
            ],
          ),
        const SizedBox(height: 8),

        // --- Dibujo
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: PlanView(
              dims: dims,
              result: result,
              spacing: g.spacing,
              onCropTap: (id) {
                final c = cropById(id);
                if (c == null) return;
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => CropDetailScreen(crop: c, zone: g.zone)));
              },
            ),
          ),
        ),
        if (result.segments.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(S.t('tap_hint'), style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: 8),
        AdviceCard(garden: g, result: result, lang: lang),

        // --- Acciones
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(S.t('add_crops')),
              onPressed: () => _addCrops(g),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.auto_fix_high),
              label: Text(S.t('propose')),
              onPressed: g.items.isEmpty ? null : _propose,
            ),
          ),
        ]),
        const SizedBox(height: 12),

        // --- Cultivos elegidos
        if (crops.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(S.t('no_crops_yet'), textAlign: TextAlign.center),
          )
        else
          for (final c in crops)
            _CropRow(
              key: ValueKey(c.id),
              crop: c,
              count: g.items[c.id] ?? 0,
              unplaced: result.unplaced[c.id] ?? 0,
              spacing: Spacing.of(c, g.spacing),
              customSpacing: g.spacing.containsKey(c.id),
              step: _step(c),
              lang: lang,
              onChanged: (n) => _update((g) => g.items[c.id] = n),
              onRemove: () => _update((g) {
                g.items.remove(c.id);
                g.spacing.remove(c.id);
                g.rows.remove(c.id);
                g.gaps.remove(c.id);
              }),
              onEditSpacing: () => _editSpacing(g, c),
              rowsText: _rowsText(g, c),
              onEditRows: () => _editRows(g, c),
              onOpen: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CropDetailScreen(crop: c, zone: g.zone))),
            ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Selector de cultivos con buscador.
class _CropPicker extends StatefulWidget {
  const _CropPicker({required this.available});

  final List<Crop> available;

  @override
  State<_CropPicker> createState() => _CropPickerState();
}

class _CropPickerState extends State<_CropPicker> {
  final _selected = <String>{};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final lang = S.lang;
    final q = _query.trim().toLowerCase();
    final list = widget.available
        .where((c) => q.isEmpty || c.name(lang).toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => a.name(lang).compareTo(b.name(lang)));

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(S.t('pick_crops'),
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: S.t('search'),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              const SizedBox(height: 4),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in list)
                      CheckboxListTile(
                        value: _selected.contains(c.id),
                        secondary: CropBadge(crop: c),
                        title: Text(c.name(lang)),
                        subtitle: Text('${c.plantCm} × ${c.rowCm} cm'),
                        onChanged: (v) => setState(() {
                          if (v == true) {
                            _selected.add(c.id);
                          } else {
                            _selected.remove(c.id);
                          }
                        }),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _selected.isEmpty
                        ? null
                        : () => Navigator.pop(context, _selected.toList()),
                    child: Text('${S.t('add')} (${_selected.length})'),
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

/// Diálogo para cambiar el marco de plantación de un cultivo.
class _SpacingDialog extends StatefulWidget {
  const _SpacingDialog({
    required this.crop,
    required this.current,
    required this.lang,
  });

  final Crop crop;
  final Spacing current;
  final String lang;

  @override
  State<_SpacingDialog> createState() => _SpacingDialogState();
}

class _SpacingDialogState extends State<_SpacingDialog> {
  late final TextEditingController _plant =
      TextEditingController(text: '${widget.current.plantCm}');
  late final TextEditingController _row =
      TextEditingController(text: '${widget.current.rowCm}');

  @override
  void dispose() {
    _plant.dispose();
    _row.dispose();
    super.dispose();
  }

  static bool _ok(int? v) => v != null && v >= 2 && v <= 300;

  @override
  Widget build(BuildContext context) {
    final c = widget.crop;
    final p = int.tryParse(_plant.text.trim());
    final r = int.tryParse(_row.text.trim());
    return AlertDialog(
      title: Text('${S.t('spacing')} · ${c.name(widget.lang)}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${S.t('recommended')}: ${c.plantCm} × ${c.rowCm} cm'),
          const SizedBox(height: 12),
          TextField(
            controller: _plant,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '${S.t('between_plants')} (cm)',
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _row,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '${S.t('between_rows')} (cm)',
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, <int>[]),
          child: Text(S.t('restore')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(S.t('cancel')),
        ),
        FilledButton(
          onPressed: (_ok(p) && _ok(r)) ? () => Navigator.pop(context, [p!, r!]) : null,
          child: Text(S.t('save')),
        ),
      ],
    );
  }
}

class _RowsResult {
  const _RowsResult(this.rows, this.gapCm);
  final List<int> rows;
  final int gapCm;
}

/// Diálogo para elegir en qué filas va un cultivo y el hueco previo.
class _RowsDialog extends StatefulWidget {
  const _RowsDialog({
    required this.crop,
    required this.beds,
    required this.selected,
    required this.gapCm,
    required this.lang,
  });

  final Crop crop;
  final int beds;
  final Set<int> selected;
  final int gapCm;
  final String lang;

  @override
  State<_RowsDialog> createState() => _RowsDialogState();
}

class _RowsDialogState extends State<_RowsDialog> {
  late final Set<int> _sel = {
    for (final b in widget.selected)
      if (b >= 0 && b < widget.beds) b,
  };
  late final TextEditingController _gap =
      TextEditingController(text: widget.gapCm > 0 ? '${widget.gapCm}' : '');

  @override
  void dispose() {
    _gap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gap = int.tryParse(_gap.text.trim()) ?? 0;
    return AlertDialog(
      title: Text(S.tf('rows_title', {'crop': widget.crop.name(widget.lang)})),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t('rows_hint')),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (var b = 0; b < widget.beds; b++)
                  FilterChip(
                    label: Text(S.tf('row_n', {'n': '${b + 1}'})),
                    selected: _sel.contains(b),
                    onSelected: (v) => setState(() {
                      if (v) {
                        _sel.add(b);
                      } else {
                        _sel.remove(b);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _gap,
              enabled: _sel.isNotEmpty,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: S.t('gap_before'),
                helperText: S.t('gap_hint'),
                helperMaxLines: 2,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, const _RowsResult([], 0)),
          child: Text(S.t('rows_auto_btn')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(S.t('cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _RowsResult(_sel.toList()..sort(), gap > 5000 ? 5000 : gap),
          ),
          child: Text(S.t('save')),
        ),
      ],
    );
  }
}

class _CropRow extends StatefulWidget {
  const _CropRow({
    super.key,
    required this.crop,
    required this.count,
    required this.unplaced,
    required this.spacing,
    required this.customSpacing,
    required this.step,
    required this.lang,
    required this.onChanged,
    required this.onRemove,
    required this.onEditSpacing,
    required this.rowsText,
    required this.onEditRows,
    required this.onOpen,
  });

  final Crop crop;
  final int count;
  final int unplaced;
  final Spacing spacing;
  final bool customSpacing;
  final int step;
  final String lang;
  final void Function(int) onChanged;
  final VoidCallback onRemove;
  final VoidCallback onEditSpacing;
  final String rowsText;
  final VoidCallback onEditRows;
  final VoidCallback onOpen;

  @override
  State<_CropRow> createState() => _CropRowState();
}

class _CropRowState extends State<_CropRow> {
  late final TextEditingController _ctrl =
      TextEditingController(text: '${widget.count}');
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      // Al salir del campo, si el texto no es válido se vuelve al valor actual.
      if (!_focus.hasFocus) _resync();
    });
  }

  @override
  void didUpdateWidget(covariant _CropRow old) {
    super.didUpdateWidget(old);
    // Los botones + / − (u otros cambios) actualizan el campo, pero no
    // pisamos lo que la persona está escribiendo.
    if (!_focus.hasFocus) _resync();
  }

  void _resync() {
    final shown = int.tryParse(_ctrl.text.trim());
    if (shown != widget.count) _ctrl.text = '${widget.count}';
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(int n) {
    final v = n < 1 ? 1 : (n > 99999 ? 99999 : n);
    _ctrl.text = '$v';
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final crop = widget.crop;
    final area = widget.count * widget.spacing.areaM2;
    return Card(
      child: InkWell(
        onTap: widget.onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                CropBadge(crop: crop, radius: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(crop.name(widget.lang),
                      style: theme.textTheme.titleSmall),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: widget.count > 1
                      ? () => _set(widget.count - widget.step)
                      : null,
                ),
                SizedBox(
                  width: 56,
                  child: TextField(
                    controller: _ctrl,
                    focusNode: _focus,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    ),
                    onChanged: (v) {
                      final n = int.tryParse(v);
                      if (n != null && n >= 1) widget.onChanged(n);
                    },
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _set(widget.count + widget.step),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: S.t('remove'),
                  icon: const Icon(Icons.close),
                  onPressed: widget.onRemove,
                ),
              ]),
              Padding(
                padding: const EdgeInsets.only(left: 42, top: 2),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    InkWell(
                      onTap: widget.onEditSpacing,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(
                            '${widget.spacing.plantCm} × ${widget.spacing.rowCm} cm',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: widget.customSpacing
                                  ? theme.colorScheme.primary
                                  : null,
                              fontWeight: widget.customSpacing
                                  ? FontWeight.bold
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.edit_outlined,
                              size: 14, color: theme.colorScheme.primary),
                        ]),
                      ),
                    ),
                    InkWell(
                      onTap: widget.onEditRows,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.view_stream_outlined,
                              size: 14, color: theme.colorScheme.primary),
                          const SizedBox(width: 4),
                          Text(
                            widget.rowsText,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold),
                          ),
                        ]),
                      ),
                    ),
                    Text(
                      '${area.toStringAsFixed(2)} m²'
                      '${widget.customSpacing ? ' · ${S.t('recommended')}: ${crop.plantCm}×${crop.rowCm}' : ''}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (widget.unplaced > 0)
                      Text(
                        '${widget.unplaced} ${S.t('plants')}: ${S.t('unplaced')}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.error),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Cultivos

class _CropsTab extends StatelessWidget {
  const _CropsTab({required this.zone});

  final String zone;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final lang = state.lang;
    final crops = [...kCrops]
      ..sort((a, b) => a.name(lang).compareTo(b.name(lang)));
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(S.t('crops_hint'),
              style: Theme.of(context).textTheme.bodySmall),
        ),
        for (final c in crops)
          Card(
            child: ListTile(
              leading: CropBadge(crop: c),
              title: Text(c.name(lang)),
              subtitle: Text(
                  '${c.plantCm} × ${c.rowCm} cm · ${S.t('water')}: ${S.t('water_${c.water}')}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CropDetailScreen(crop: c, zone: zone))),
            ),
          ),
      ],
    );
  }
}
