import 'package:flutter/material.dart';

import '../data/companions.dart';
import '../data/crops.dart';
import '../data/zones.dart';
import '../engine/rotation.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';

/// Ficha de consejos de un cultivo. [zone] ajusta las fechas de siembra y
/// cosecha a la zona climática de la huerta desde la que se abre.
class CropDetailScreen extends StatelessWidget {
  const CropDetailScreen({super.key, required this.crop, this.zone = 'litoral'});

  final Crop crop;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final lang = state.lang;
    final color = Color(crop.color);
    final theme = Theme.of(context);
    final z = zoneById(zone);

    List<Crop> named(Set<String> ids) {
      final list = <Crop>[
        for (final id in ids)
          if (cropById(id) != null) cropById(id)!,
      ]..sort((a, b) => a.name(lang).compareTo(b.name(lang)));
      return list;
    }

    final friends = named(Companions.friends(crop.id));
    final foes = named(Companions.foes(crop.id));

    return Scaffold(
      appBar: AppBar(
        title: Text('${crop.emoji}  ${crop.name(lang)}'),
        backgroundColor: color.withAlpha(60),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(
            title: S.t('spacing'),
            child: Text(
              '${crop.plantCm} × ${crop.rowCm} cm  (${S.t('spacing_desc')})',
              style: theme.textTheme.bodyLarge,
            ),
          ),
          _Section(
            title: S.t('water'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  for (var i = 1; i <= 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.water_drop,
                        size: 22,
                        color: i <= crop.water
                            ? Colors.blue.shade600
                            : Colors.grey.shade300,
                      ),
                    ),
                  const SizedBox(width: 8),
                  Text(S.t('water_${crop.water}'),
                      style: theme.textTheme.titleSmall),
                ]),
                const SizedBox(height: 6),
                Text(crop.waterText(lang)),
              ],
            ),
          ),
          _Section(
            title: S.t('sowing'),
            child: MonthBar(months: Zones.sow(crop, zone), color: color),
          ),
          _Section(
            title: S.t('harvest'),
            child: MonthBar(months: Zones.harvest(crop, zone), color: color),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 4),
            child: Text('${S.t('dates_for')}: ${z.name(lang)}',
                style: theme.textTheme.bodySmall),
          ),
          _Section(title: S.t('how_to'), child: Text(crop.how(lang))),
          _Section(
            title: S.t('good_neighbors'),
            child: _CropChips(crops: friends, lang: lang, zone: zone),
          ),
          _Section(
            title: S.t('bad_neighbors'),
            child: _CropChips(crops: foes, lang: lang, zone: zone),
          ),
          _Section(
              title: S.t('family'),
              child: Text(familyName(crop.family, lang))),
          const SizedBox(height: 4),
          Text(S.t('orientative'),
              style: theme.textTheme.bodySmall
                  ?.copyWith(fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}

class _CropChips extends StatelessWidget {
  const _CropChips({required this.crops, required this.lang, required this.zone});

  final List<Crop> crops;
  final String lang;
  final String zone;

  @override
  Widget build(BuildContext context) {
    if (crops.isEmpty) return Text(S.t('no_data'));
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final c in crops)
          ActionChip(
            avatar: Text(c.emoji),
            label: Text(c.name(lang)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => CropDetailScreen(crop: c, zone: zone))),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

/// Doce casillas (una por mes) con los meses activos resaltados.
class MonthBar extends StatelessWidget {
  const MonthBar({super.key, required this.months, required this.color});

  final List<int> months;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final initials = S.monthInitials;
    return Row(
      children: [
        for (var m = 1; m <= 12; m++)
          Expanded(
            child: Container(
              height: 32,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: months.contains(m) ? color : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                initials[m - 1],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: months.contains(m) ? Colors.white : Colors.black54,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
