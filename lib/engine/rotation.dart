import '../data/crops.dart';
import '../models/models.dart';

/// Familia que se repite entre el año pasado y este.
class RotationConflict {
  const RotationConflict({
    required this.family,
    required this.lastYear,
    required this.thisYear,
  });

  final String family;

  /// ids de cultivos de esa familia plantados el año pasado.
  final List<String> lastYear;

  /// ids de cultivos de esa familia previstos este año.
  final List<String> thisYear;
}

class RotationReport {
  const RotationReport({
    required this.hasHistory,
    required this.conflicts,
    required this.suggestions,
  });

  /// ¿Hay anotaciones de siembra/plantación del año pasado?
  final bool hasHistory;
  final List<RotationConflict> conflicts;

  /// Para cada familia del año pasado: familias que conviene plantar ahora.
  final Map<String, List<String>> suggestions;
}

/// Qué familias suelen ir bien después de otra (rotación sencilla: exigentes
/// en nitrógeno después de leguminosas, leguminosas después de hojas o raíces…).
const Map<String, List<String>> kNextFamilies = {
  'Solanáceas': ['Leguminosas', 'Umbelíferas', 'Amarilidáceas'],
  'Cucurbitáceas': ['Leguminosas', 'Crucíferas', 'Amarilidáceas'],
  'Crucíferas': ['Leguminosas', 'Umbelíferas', 'Amarilidáceas'],
  'Leguminosas': ['Crucíferas', 'Solanáceas', 'Cucurbitáceas'],
  'Umbelíferas': ['Solanáceas', 'Leguminosas', 'Crucíferas'],
  'Amarilidáceas': ['Crucíferas', 'Solanáceas', 'Cucurbitáceas'],
  'Quenopodiáceas': ['Leguminosas', 'Solanáceas'],
  'Compuestas': ['Solanáceas', 'Leguminosas', 'Cucurbitáceas'],
  'Gramíneas': ['Leguminosas', 'Crucíferas'],
};

const Map<String, String> _familyEu = {
  'Solanáceas': 'Solanazeoak',
  'Cucurbitáceas': 'Kukurbitazeoak',
  'Crucíferas': 'Krutzifeoak',
  'Leguminosas': 'Lekaleak',
  'Umbelíferas': 'Umbelifeoak',
  'Amarilidáceas': 'Amarilidazeoak',
  'Quenopodiáceas': 'Kenopodiazeoak',
  'Compuestas': 'Konposatuak',
  'Rosáceas': 'Arrosazeoak',
  'Lamiáceas': 'Lamiazeoak',
  'Gramíneas': 'Gramineoak',
  'Valerianáceas': 'Valerianazeoak',
  'Convolvuláceas': 'Konboluluazeoak',
};

String familyName(String family, String lang) =>
    lang == 'eu' ? (_familyEu[family] ?? family) : family;

class RotationAdvisor {
  /// Compara lo plantado en [year] - 1 (según el cuaderno) con los cultivos
  /// previstos ahora en la huerta.
  static RotationReport check(Garden g, int year) {
    final lastIds = <String>{
      for (final e in g.journal)
        if (e.isPlanting && e.year == year - 1 && e.cropId != null) e.cropId!,
    };
    final byFamilyLast = <String, List<String>>{};
    for (final id in lastIds) {
      final c = cropById(id);
      if (c != null) (byFamilyLast[c.family] ??= []).add(id);
    }
    final byFamilyNow = <String, List<String>>{};
    for (final id in g.items.keys) {
      final c = cropById(id);
      if (c != null) (byFamilyNow[c.family] ??= []).add(id);
    }

    final conflicts = <RotationConflict>[];
    for (final f in byFamilyLast.keys) {
      final now = byFamilyNow[f];
      if (now != null && now.isNotEmpty) {
        conflicts.add(RotationConflict(
          family: f,
          lastYear: (byFamilyLast[f]!..sort()),
          thisYear: (now..sort()),
        ));
      }
    }
    conflicts.sort((a, b) => a.family.compareTo(b.family));

    return RotationReport(
      hasHistory: byFamilyLast.isNotEmpty,
      conflicts: conflicts,
      suggestions: {
        for (final f in byFamilyLast.keys) f: kNextFamilies[f] ?? const [],
      },
    );
  }
}
