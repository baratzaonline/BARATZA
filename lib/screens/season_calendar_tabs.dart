import 'package:flutter/material.dart';

import '../data/crops.dart';
import '../data/zones.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/crop_badge.dart';
import '../widgets/month_chips.dart';
import 'crop_detail_screen.dart';

void _openCrop(BuildContext context, Crop c, String zone) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => CropDetailScreen(crop: c, zone: zone)),
  );
}

List<Crop> _sorted(Iterable<Crop> crops, String lang) =>
    crops.toList()..sort((a, b) => a.name(lang).compareTo(b.name(lang)));

// ------------------------------------------------------------ De temporada

/// Qué sembrar/plantar y qué cosechar en un mes, para todo el catálogo.
class SeasonalTab extends StatefulWidget {
  const SeasonalTab({super.key});

  @override
  State<SeasonalTab> createState() => _SeasonalTabState();
}

class _SeasonalTabState extends State<SeasonalTab> {
  int _month = DateTime.now().month;
  String? _zone;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final lang = state.lang;
    final mine = <String>{
      for (final g in state.gardens) ...g.items.keys,
    };
    // Por defecto, la zona de tu primera huerta.
    final zone =
        _zone ?? (state.gardens.isNotEmpty ? state.gardens.first.zone : 'litoral');

    final sow = _sorted(
        kCrops.where((c) => Zones.sow(c, zone).contains(_month)), lang);
    final harvest = _sorted(
        kCrops.where((c) => Zones.harvest(c, zone).contains(_month)), lang);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              for (final z in kZones)
                ButtonSegment(
                  value: z.id,
                  label: Text(z.name(lang).split(' / ').first),
                ),
            ],
            selected: {zone},
            onSelectionChanged: (v) => setState(() => _zone = v.first),
          ),
        ),
        MonthChips(selected: _month, onSelected: (m) => setState(() => _month = m)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Text(
            S.monthNames[_month - 1],
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        _Section(
          title: '${S.t('sow_now')} (${sow.length})',
          crops: sow,
          mine: mine,
          lang: lang,
          zone: zone,
        ),
        _Section(
          title: '${S.t('harvest_now')} (${harvest.length})',
          crops: harvest,
          mine: mine,
          lang: lang,
          zone: zone,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(S.t('season_note'),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontStyle: FontStyle.italic)),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.crops,
    required this.mine,
    required this.lang,
    required this.zone,
  });

  final String title;
  final List<Crop> crops;
  final Set<String> mine;
  final String lang;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Text(title,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
            if (crops.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(S.t('none_this_month')),
              )
            else
              for (final c in crops)
                ListTile(
                  dense: true,
                  leading: CropBadge(crop: c, radius: 16),
                  title: Text(c.name(lang)),
                  subtitle: mine.contains(c.id)
                      ? Text(S.t('in_your_garden'),
                          style: TextStyle(color: theme.colorScheme.primary))
                      : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openCrop(context, c, zone),
                ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Calendario

/// Calendario básico: qué hacer cada mes en cada una de tus huertas.
class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  int _month = DateTime.now().month;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final lang = state.lang;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        MonthChips(selected: _month, onSelected: (m) => setState(() => _month = m)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Text(S.monthNames[_month - 1],
              style: theme.textTheme.headlineSmall),
        ),
        if (state.gardens.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(S.t('calendar_empty'), textAlign: TextAlign.center),
          )
        else
          for (final g in state.gardens)
            _GardenMonthCard(garden: g, month: _month, lang: lang),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(S.t('calendar_basic'),
              style: theme.textTheme.bodySmall
                  ?.copyWith(fontStyle: FontStyle.italic)),
        ),
      ],
    );
  }
}

class _GardenMonthCard extends StatelessWidget {
  const _GardenMonthCard({
    required this.garden,
    required this.month,
    required this.lang,
  });

  final Garden garden;
  final int month;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final crops = <Crop>[
      for (final id in garden.items.keys)
        if (cropById(id) != null) cropById(id)!,
    ];
    final zone = garden.zone;
    final sow =
        _sorted(crops.where((c) => Zones.sow(c, zone).contains(month)), lang);
    final harvest = _sorted(
        crops.where((c) => Zones.harvest(c, zone).contains(month)), lang);

    Widget line(String label, List<Crop> list) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            if (list.isEmpty)
              Text(S.t('none_this_month'), style: theme.textTheme.bodySmall)
            else
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final c in list)
                    ActionChip(
                      avatar: Text(c.emoji),
                      label: Text(c.name(lang)),
                      onPressed: () => _openCrop(context, c, zone),
                    ),
                ],
              ),
          ],
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.yard_outlined, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(garden.name,
                    style: theme.textTheme.titleMedium),
              ),
              Text(zoneById(garden.zone).name(lang).split(' / ').first,
                  style: theme.textTheme.bodySmall),
            ]),
            if (crops.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(S.t('no_crops_in_garden')),
              )
            else ...[
              line(S.t('sow_now'), sow),
              line(S.t('harvest_now'), harvest),
            ],
          ],
        ),
      ),
    );
  }
}
