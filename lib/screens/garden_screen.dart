import 'dart:io';

import 'package:flutter/material.dart';

import '../data/crops.dart';
import '../engine/layout_engine.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/plan_view.dart';
import 'crop_detail_screen.dart';
import 'garden_form_screen.dart';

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
      length: 3,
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
          ]),
        ),
        body: TabBarView(
          children: [
            _InfoTab(garden: g),
            _PlanTab(gardenId: gardenId),
            const _CropsTab(),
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
                        hasPhoto ? FileImage(File(photo!)) : null,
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

  static double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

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
    final lang = S.lang;
    final picked = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final selected = <String>{};
        return StatefulBuilder(builder: (ctx, setSheet) {
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(S.t('pick_crops'),
                        style: Theme.of(ctx).textTheme.titleMedium),
                  ),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final c in available)
                          CheckboxListTile(
                            value: selected.contains(c.id),
                            secondary: CircleAvatar(
                                radius: 12, backgroundColor: Color(c.color)),
                            title: Text(c.name(lang)),
                            subtitle: Text('${c.plantCm} × ${c.rowCm} cm'),
                            onChanged: (v) => setSheet(() {
                              if (v == true) {
                                selected.add(c.id);
                              } else {
                                selected.remove(c.id);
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
                        onPressed: selected.isEmpty
                            ? null
                            : () => Navigator.pop(ctx, selected.toList()),
                        child: Text(S.t('add')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
    if (picked == null || picked.isEmpty) return;

    await _update((g) {
      final dims = _dims(g);
      final used = LayoutEngine.plan(dims, g.items).usedM2;
      final counts = LayoutEngine.suggestCounts(
        dims,
        picked,
        availableM2: g.items.isEmpty ? null : dims.usableAreaM2 - used,
      );
      g.items.addAll(counts);
    });
  }

  Future<void> _propose() => _update((g) {
        g.items = LayoutEngine.suggestCounts(_dims(g), g.items.keys.toList());
      });

  int _step(Crop c) => c.defaultCount >= 30 ? 5 : (c.defaultCount >= 10 ? 2 : 1);

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final g = state.gardenById(widget.gardenId);
    if (g == null) return const SizedBox.shrink();
    final dims = _dims(g);
    final result = LayoutEngine.plan(dims, g.items);
    final lang = state.lang;
    final theme = Theme.of(context);

    final crops = kCrops.where((c) => g.items.containsKey(c.id)).toList();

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
              Chip(label: Text('${dims.beds} ${S.t('beds')} · ${(dims.bedWidthM * 100).round()} cm')),
              Chip(label: Text('${S.t('usable_area')} ${dims.usableAreaM2.toStringAsFixed(1)} m²')),
              Chip(label: Text('${S.t('used_area')} ${result.usedM2.toStringAsFixed(1)} m²')),
              Chip(label: Text('${S.t('free_area')} ${result.freeM2.toStringAsFixed(1)} m²')),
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
              onCropTap: (id) {
                final c = cropById(id);
                if (c == null) return;
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => CropDetailScreen(crop: c)));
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
              crop: c,
              count: g.items[c.id] ?? 0,
              unplaced: result.unplaced[c.id] ?? 0,
              step: _step(c),
              lang: lang,
              onChanged: (n) => _update((g) => g.items[c.id] = n),
              onRemove: () => _update((g) => g.items.remove(c.id)),
              onOpen: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CropDetailScreen(crop: c))),
            ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _CropRow extends StatelessWidget {
  const _CropRow({
    required this.crop,
    required this.count,
    required this.unplaced,
    required this.step,
    required this.lang,
    required this.onChanged,
    required this.onRemove,
    required this.onOpen,
  });

  final Crop crop;
  final int count;
  final int unplaced;
  final int step;
  final String lang;
  final void Function(int) onChanged;
  final VoidCallback onRemove;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final area = count * crop.areaM2;
    return Card(
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(children: [
            CircleAvatar(radius: 12, backgroundColor: Color(crop.color)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(crop.name(lang), style: theme.textTheme.titleSmall),
                  Text(
                    '${area.toStringAsFixed(2)} m² · ${crop.plantCm}×${crop.rowCm} cm',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (unplaced > 0)
                    Text(
                      '$unplaced ${S.t('plants')}: ${S.t('unplaced')}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.error),
                    ),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: count > 1
                  ? () => onChanged(count - step < 1 ? 1 : count - step)
                  : null,
            ),
            SizedBox(
              width: 34,
              child: Text('$count',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => onChanged(count + step),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: S.t('remove'),
              icon: const Icon(Icons.close),
              onPressed: onRemove,
            ),
          ]),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Cultivos

class _CropsTab extends StatelessWidget {
  const _CropsTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final lang = state.lang;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(S.t('crops_hint'),
              style: Theme.of(context).textTheme.bodySmall),
        ),
        for (final c in kCrops)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  radius: 14, backgroundColor: Color(c.color)),
              title: Text(c.name(lang)),
              subtitle: Text(
                  '${c.plantCm} × ${c.rowCm} cm · ${S.t('water')}: ${S.t('water_${c.water}')}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CropDetailScreen(crop: c))),
            ),
          ),
      ],
    );
  }
}
