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

class LayoutEngine {
  /// Plantas de [crop] que caben en [areaM2].
  static int maxPlants(Crop crop, double areaM2) {
    if (areaM2 <= 0) return 0;
    return (areaM2 / crop.areaM2 + 1e-9).floor();
  }

  /// Coloca las cantidades pedidas ([items]: id de cultivo → nº de plantas).
  ///
  /// Orden: primero los cultivos altos (quedan al norte para no dar sombra),
  /// agrupados por familia. Cada cultivo ocupa tramos consecutivos de cama.
  static PlanResult plan(GardenDims dims, Map<String, int> items) {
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
    var bed = 0;
    var pos = 0.0;
    var usedM2 = 0.0;

    for (final c in crops) {
      var remaining = items[c.id]!;
      final lenPerPlant = c.areaM2 / bedW;
      while (remaining > 0 && bed < dims.beds) {
        final free = dims.lengthM - pos;
        final fit = (free / lenPerPlant + 1e-9).floor();
        if (fit <= 0) {
          bed++;
          pos = 0;
          continue;
        }
        final take = fit < remaining ? fit : remaining;
        final len = take * lenPerPlant;
        segments.add(Segment(
          bed: bed,
          startM: pos,
          lengthM: len,
          cropId: c.id,
          plants: take,
        ));
        pos += len;
        usedM2 += len * bedW;
        remaining -= take;
        placed[c.id] = (placed[c.id] ?? 0) + take;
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
      sumArea += c.defaultCount * c.areaM2;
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
