import 'package:flutter/material.dart';

import '../data/companions.dart';
import '../data/crops.dart';
import '../engine/layout_engine.dart';
import '../engine/rotation.dart';
import '../l10n/strings.dart';
import '../models/models.dart';

/// Avisos del plano: rotación respecto al año pasado y vecinos buenos/malos
/// que han quedado en la misma cama.
class AdviceCard extends StatelessWidget {
  const AdviceCard({
    super.key,
    required this.garden,
    required this.result,
    required this.lang,
  });

  final Garden garden;
  final PlanResult result;
  final String lang;

  String _name(String id) {
    final c = cropById(id);
    return c == null ? id : '${c.emoji} ${c.name(lang)}';
  }

  @override
  Widget build(BuildContext context) {
    if (garden.items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final rows = <Widget>[];

    Widget line(IconData icon, Color color, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(child: Text(text)),
            ],
          ),
        );

    final warn = Colors.orange.shade800;
    final good = Colors.green.shade700;

    // --- Rotación
    final rot = RotationAdvisor.check(garden, DateTime.now().year);
    for (final c in rot.conflicts) {
      final next = (kNextFamilies[c.family] ?? const <String>[])
          .map((f) => familyName(f, lang))
          .join(', ');
      rows.add(line(
        Icons.warning_amber_rounded,
        warn,
        S.tf('rot_conflict', {
          'last': c.lastYear.map(_name).join(', '),
          'family': familyName(c.family, lang),
          'now': c.thisYear.map(_name).join(', '),
          'next': next.isEmpty ? '—' : next,
        }),
      ));
    }
    if (rot.hasHistory && rot.conflicts.isEmpty) {
      rows.add(line(Icons.check_circle_outline, good, S.t('rot_ok')));
    } else if (!rot.hasHistory) {
      rows.add(line(Icons.info_outline, theme.colorScheme.primary,
          S.t('rot_nohistory')));
    }

    // --- Vecinos
    for (final p in Companions.pairsInSameBed(result, foes: true)) {
      rows.add(line(
        Icons.warning_amber_rounded,
        warn,
        S.tf('foe_same_bed', {'a': _name(p.a), 'b': _name(p.b)}),
      ));
    }
    final friends = Companions.pairsInSameBed(result, foes: false);
    if (friends.isNotEmpty) {
      final shown = friends.take(5).map((p) => '${_name(p.a)} + ${_name(p.b)}');
      rows.add(line(
        Icons.favorite_border,
        good,
        S.tf('friends_same_bed', {'list': shown.join('; ')}),
      ));
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t('advice_title'), style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            ...rows,
          ],
        ),
      ),
    );
  }
}
