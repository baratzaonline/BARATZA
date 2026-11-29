import 'package:flutter/material.dart';

import '../l10n/strings.dart';

/// Fila deslizable con los 12 meses; [selected] va de 1 a 12.
class MonthChips extends StatelessWidget {
  const MonthChips({super.key, required this.selected, required this.onSelected});

  final int selected;
  final void Function(int month) onSelected;

  @override
  Widget build(BuildContext context) {
    final names = S.monthShort;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: 12,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, i) => ChoiceChip(
          label: Text(names[i]),
          selected: selected == i + 1,
          onSelected: (_) => onSelected(i + 1),
        ),
      ),
    );
  }
}
