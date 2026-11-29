import 'package:flutter/material.dart';

import '../data/crops.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';

/// Ficha de consejos de un cultivo.
class CropDetailScreen extends StatelessWidget {
  const CropDetailScreen({super.key, required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final lang = state.lang;
    final color = Color(crop.color);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(crop.name(lang)),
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
            child: MonthBar(months: crop.sow, color: color),
          ),
          _Section(
            title: S.t('harvest'),
            child: MonthBar(months: crop.harvest, color: color),
          ),
          _Section(title: S.t('how_to'), child: Text(crop.how(lang))),
          _Section(title: S.t('family'), child: Text(crop.family)),
          const SizedBox(height: 4),
          Text(S.t('orientative'),
              style: theme.textTheme.bodySmall
                  ?.copyWith(fontStyle: FontStyle.italic)),
        ],
      ),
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
