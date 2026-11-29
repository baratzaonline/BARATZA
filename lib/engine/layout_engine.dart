import '../data/companions.dart';
import '../data/crops.dart';

/// Medidas de la huerta y reparto en camas y pasillos.
///
/// Las camas corren a lo largo del largo ([lengthM]) y se apilan a lo ancho
/// ([widthM]); la cama 0 es la del norte (arriba en el dibujo).
class GardenDims {
  const GardenDims({
    required this.lengthM,
    required this.widthM,
    required this.paths,
    this.pathWidthCm = 40,
  });

  final double lengthM;
  final double widthM;
  final int paths;
  final int pathWidthCm;

  int get beds => paths + 1;
  double get pathWidthM => pathWidthCm / 100.0;

  /// Ancho de cada cama en metros.
  double get bedWidthM => (widthM - paths * pathWidthM) / beds;

  bool get valid =>
      lengthM > 0 && widthM > 0 && paths >= 0 && bedWidthM >= 0.2;

  /// Superficie de cultivo (sin pasillos) en m².
  double get usableAreaM2 => valid ? bedWidthM * lengthM * beds : 0;
}

/// Tramo de una cama ocupado por un cultivo.
class Segment {
  const Segment({
    required this.bed,
    required this.startM,
    required this.lengthM,
    required this.cropId,
    required this.plants,
  });

  final int bed;
  final double startM;
  final double lengthM;
  final String cropId;
  final int plants;
}

class PlanResult {
  const PlanResult({
    required this.segments,
    required this.usedM2,
    required this.freeM2,
    required this.placed,
    required this.unplaced,
  });

  final List<Segment> segments;
  final double usedM2;
  final double freeM2;

  /// Plantas colocadas por cultivo.
  final Map<String, int> placed;

  /// Plantas que no caben por cultivo (solo las > 0).
  final Map<String, int> unplaced;

  static const empty = PlanResult(
    segments: [],
    usedM2: 0,
    freeM2: 0,
    placed: {},
    unplaced: {},
  );
}

/// Marco de plantación efectivo de un cultivo: el recomendado o el que ha
/// elegido la persona para su huerta.
class Spacing {
  const Spacing(this.plantCm, this.rowCm);

  final int plantCm;
  final int rowCm;

  double get areaM2 => plantCm * rowCm / 10000.0;

  /// [overrides]: id de cultivo → [entre plantas, entre líneas] en cm.
  static Spacing of(Crop c, Map<String, List<int>> overrides) {
    final o = overrides[c.id];
    if (o != null && o.length == 2 && o[0] > 0 && o[1] > 0) {
      return Spacing(o[0], o[1]);
    }
    return Spacing(c.plantCm, c.rowCm);
  }
}

class LayoutEngine {
  /// Plantas de [crop] que caben en [areaM2] (con su marco recomendado, o el
  /// de [spacing] si se indica).
  static int maxPlants(Crop crop, double areaM2, {Spacing? spacing}) {
    if (areaM2 <= 0) return 0;
    final a = (spacing ?? Spacing(crop.plantCm, crop.rowCm)).areaM2;
    return (areaM2 / a + 1e-9).floor();
  }

  /// Coloca las cantidades pedidas ([items]: id de cultivo → nº de plantas).
  ///
  /// Orden: primero los cultivos altos (quedan al norte para no dar sombra),
  /// agrupados por familia. Cada cultivo ocupa tramos consecutivos de cama y,
  /// si es posible, no comparte cama con sus malos vecinos.
  ///
  /// [spacing] permite usar un marco distinto del recomendado por cultivo.
  ///
  /// [rows] fija las filas (camas, 0 = norte) de un cultivo: se coloca solo en
  /// ellas, en ese orden, y lo que no quepa queda sin colocar. [gaps] deja un
  /// hueco libre (cm) antes del cultivo al empezar en cada una de sus filas.
  /// Los cultivos sin filas se reparten solos en el espacio que quede.
  static PlanResult plan(
    GardenDims dims,
    Map<String, int> items, {
    Map<String, List<int>> spacing = const {},
    Map<String, List<int>> rows = const {},
    Map<String, int> gaps = const {},
  }) {
    if (!dims.valid) return PlanResult.empty;

    final crops = <Crop>[];
    for (final e in items.entries) {
      final c = cropById(e.key);
      if (c != null && e.value > 0) crops.add(c);
    }
    crops.sort((a, b) {
      if (a.tall != b.tall) return a.tall ? -1 : 1;
      final f = a.family.compareTo(b.family);
      if (f != 0) return f;
      return a.id.compareTo(b.id);
    });

    final bedW = dims.bedWidthM;
    final segments = <Segment>[];
    final placed = <String, int>{};
    final unplaced = <String, int>{};
    var usedM2 = 0.0;
    // Posición libre (m) y cultivos ya colocados en cada cama.
    final pos = List<double>.filled(dims.beds, 0);
    final bedHas = List.generate(dims.beds, (_) => <String>{});

    // Coloca hasta [remaining] plantas de [c] en la cama [b]; devuelve las que
    // quedan por colocar. [gapM] es el hueco previo (solo si se coloca algo).
    int put(Crop c, int b, int remaining, double lenPerPlant, double gapM) {
      final start = pos[b] + gapM;
      final fit = ((dims.lengthM - start) / lenPerPlant + 1e-9).floor();
      if (fit <= 0) return remaining;
      final take = fit < remaining ? fit : remaining;
      final len = take * lenPerPlant;
      segments.add(Segment(
        bed: b,
        startM: start,
        lengthM: len,
        cropId: c.id,
        plants: take,
      ));
      bedHas[b].add(c.id);
      pos[b] = start + len;
      usedM2 += len * bedW;
      placed[c.id] = (placed[c.id] ?? 0) + take;
      return remaining - take;
    }

    // 1) Cultivos con filas elegidas.
    final auto = <Crop>[];
    for (final c in crops) {
      final mine = <int>{
        for (final b in rows[c.id] ?? const <int>[])
          if (b >= 0 && b < dims.beds) b,
      }.toList()
        ..sort();
      if (mine.isEmpty) {
        auto.add(c);
        continue;
      }
      var remaining = items[c.id]!;
      final lenPerPlant = Spacing.of(c, spacing).areaM2 / bedW;
      final gapM = ((gaps[c.id] ?? 0) < 0 ? 0 : (gaps[c.id] ?? 0)) / 100.0;
      for (final b in mine) {
        if (remaining <= 0) break;
        remaining = put(c, b, remaining, lenPerPlant, gapM);
      }
      if (remaining > 0) unplaced[c.id] = remaining;
    }

    // 2) El resto, en el espacio libre: primera cama con sitio y sin malos
    // vecinos; si todas tienen alguno, la primera con sitio.
    for (final c in auto) {
      var remaining = items[c.id]!;
      final lenPerPlant = Spacing.of(c, spacing).areaM2 / bedW;
      while (remaining > 0) {
        int? pick;
        int? fallback;
        for (var b = 0; b < dims.beds; b++) {
          if (((dims.lengthM - pos[b]) / lenPerPlant + 1e-9).floor() <= 0) {
            continue;
          }
          fallback ??= b;
          if (!bedHas[b].any((o) => Companions.areFoes(c.id, o))) {
            pick = b;
            break;
          }
        }
        final b = pick ?? fallback;
        if (b == null) break;
        remaining = put(c, b, remaining, lenPerPlant, 0);
      }
      if (remaining > 0) unplaced[c.id] = remaining;
    }

    final free = dims.usableAreaM2 - usedM2;
    return PlanResult(
      segments: segments,
      usedM2: usedM2,
      freeM2: free < 0 ? 0 : free,
      placed: placed,
      unplaced: unplaced,
    );
  }

  /// Propone cantidades para [cropIds]: mantiene las proporciones típicas de
  /// una huerta familiar y las escala para ocupar ~85 % de la superficie útil.
  ///
  /// [availableM2] limita la superficie a repartir (por defecto, toda la útil);
  /// sirve para añadir cultivos nuevos sin tocar las cantidades ya ajustadas.
  static Map<String, int> suggestCounts(
    GardenDims dims,
    List<String> cropIds, {
    double? availableM2,
    Map<String, List<int>> spacing = const {},
  }) {
    final crops = <Crop>[];
    for (final id in cropIds) {
      final c = cropById(id);
      if (c != null) crops.add(c);
    }
    if (crops.isEmpty) return {};
    if (!dims.valid) {
      return {for (final c in crops) c.id: c.defaultCount};
    }
    var sumArea = 0.0;
    for (final c in crops) {
      sumArea += c.defaultCount * Spacing.of(c, spacing).areaM2;
    }
    final avail = availableM2 ?? dims.usableAreaM2;
    final factor = avail <= 0 ? 0.0 : 0.85 * avail / sumArea;
    final out = <String, int>{};
    for (final c in crops) {
      final n = (c.defaultCount * factor).round();
      out[c.id] = n < 1 ? 1 : n;
    }
    return out;
  }
}
