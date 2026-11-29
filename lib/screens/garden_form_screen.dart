import 'package:flutter/material.dart';

import '../data/locations.dart';
import '../data/zones.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'garden_screen.dart';

const String _otherKey = '__other__';

/// Alta y edición de la ficha general de una huerta.
class GardenFormScreen extends StatefulWidget {
  const GardenFormScreen({super.key, this.garden});

  final Garden? garden;

  @override
  State<GardenFormScreen> createState() => _GardenFormScreenState();
}

class _GardenFormScreenState extends State<GardenFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _provinceText = TextEditingController();
  final _townText = TextEditingController();

  String _country = kCountries.first;
  String? _province; // solo España
  String? _town; // solo España: pueblo de la lista o _otherKey
  String _zone = 'litoral';
  bool _zoneTouched = false; // si la persona la cambia, no la pisamos

  @override
  void initState() {
    super.initState();
    final g = widget.garden;
    if (g != null) {
      _name.text = g.name;
      _zone = g.zone;
      _zoneTouched = true;
      _country = kCountries.contains(g.country) ? g.country : kCountries.first;
      if (_country == 'España' && kSpainProvinces.containsKey(g.province)) {
        _province = g.province;
        final towns = kSpainProvinces[g.province]!;
        if (towns.contains(g.town)) {
          _town = g.town;
        } else if (g.town.isNotEmpty) {
          _town = _otherKey;
          _townText.text = g.town;
        }
      } else {
        _provinceText.text = g.province;
        _townText.text = g.town;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _provinceText.dispose();
    _townText.dispose();
    super.dispose();
  }

  String _countryLabel(String c) => S.lang == 'eu' ? (kCountryEu[c] ?? c) : c;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final state = AppScope.of(context);

    String province;
    String town;
    if (_country == 'España') {
      province = _province ?? '';
      town = _town == _otherKey ? _townText.text.trim() : (_town ?? '');
    } else {
      province = _provinceText.text.trim();
      town = _townText.text.trim();
    }

    final existing = widget.garden;
    final Garden g;
    if (existing != null) {
      g = existing.copy()
        ..name = _name.text.trim()
        ..country = _country
        ..province = province
        ..town = town
        ..zone = _zone;
    } else {
      g = Garden(
        id: AppState.newId(),
        name: _name.text.trim(),
        country: _country,
        province: province,
        town: town,
        zone: _zone,
      );
    }
    await state.saveGarden(g);
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (existing == null) {
      nav.pushReplacement(
          MaterialPageRoute(builder: (_) => GardenScreen(gardenId: g.id)));
    } else {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final isSpain = _country == 'España';
    final towns = _province != null ? kSpainProvinces[_province]! : <String>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.garden == null
            ? S.t('new_garden')
            : S.t('edit_garden')),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: S.t('garden_name'),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('name_required')
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _country,
                decoration: InputDecoration(
                  labelText: S.t('country'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final c in kCountries)
                    DropdownMenuItem(value: c, child: Text(_countryLabel(c))),
                ],
                onChanged: (v) => setState(() {
                  _country = v ?? _country;
                  _province = null;
                  _town = null;
                }),
              ),
              const SizedBox(height: 16),
              if (isSpain) ...[
                DropdownButtonFormField<String>(
                  value: _province,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: S.t('province'),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final p in kSpainProvinces.keys)
                      DropdownMenuItem(value: p, child: Text(p)),
                  ],
                  onChanged: (v) => setState(() {
                    _province = v;
                    _town = null;
                    if (v != null && !_zoneTouched) {
                      _zone = Zones.suggestForProvince(v);
                    }
                  }),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _town,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: S.t('town'),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final t in towns)
                      DropdownMenuItem(value: t, child: Text(t)),
                    if (_province != null)
                      DropdownMenuItem(
                          value: _otherKey, child: Text(S.t('other'))),
                  ],
                  onChanged: _province == null
                      ? null
                      : (v) => setState(() => _town = v),
                ),
                if (_town == _otherKey) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _townText,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: S.t('write_town'),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? S.t('write_town')
                        : null,
                  ),
                ],
              ] else ...[
                TextFormField(
                  controller: _provinceText,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: S.t('write_province'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _townText,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: S.t('write_town'),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _zone,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: S.t('zone'),
                  helperText: S.t('zone_hint'),
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final z in kZones)
                    DropdownMenuItem(value: z.id, child: Text(z.name(S.lang))),
                ],
                onChanged: (v) => setState(() {
                  _zone = v ?? _zone;
                  _zoneTouched = true;
                }),
              ),
              const SizedBox(height: 4),
              Text(zoneById(_zone).desc(S.lang),
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 24),
              FilledButton(onPressed: _save, child: Text(S.t('save'))),
            ],
          ),
        ),
      ),
    );
  }
}
