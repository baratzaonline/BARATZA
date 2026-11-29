import 'package:baratza/data/crops.dart';
import 'package:baratza/engine/layout_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const dims = GardenDims(lengthM: 6, widthM: 4, paths: 2, pathWidthCm: 40);

  test('camas y superficie útil (ejemplo 6 x 4 m, 2 pasillos)', () {
    expect(dims.beds, 3);
    expect(dims.bedWidthM, closeTo(1.0667, 0.001));
    expect(dims.usableAreaM2, closeTo(19.2, 0.001));
  });

  test('máximo de tomates = 48', () {
    final tomate = cropById('tomate')!;
    expect(LayoutEngine.maxPlants(tomate, dims.usableAreaM2), 48);
  });

  test('6 tomates caben y reservan 2,4 m²', () {
    final r = LayoutEngine.plan(dims, {'tomate': 6});
    expect(r.placed['tomate'], 6);
    expect(r.unplaced, isEmpty);
    expect(r.usedM2, closeTo(2.4, 0.001));
    expect(r.freeM2, closeTo(16.8, 0.001));
  });

  test('48 tomates llenan la huerta y el 49º no cabe', () {
    final r = LayoutEngine.plan(dims, {'tomate': 49});
    expect(r.placed['tomate'], 48);
    expect(r.unplaced['tomate'], 1);
  });

  test('los cultivos altos van primero (norte)', () {
    final r = LayoutEngine.plan(dims, {'lechuga': 10, 'tomate': 6});
    expect(r.segments.first.cropId, 'tomate');
    expect(r.segments.first.bed, 0);
  });

  test('ningún tramo se sale de la cama', () {
    final r = LayoutEngine.plan(dims, {
      'tomate': 10,
      'lechuga': 20,
      'zanahoria': 100,
      'patata': 15,
    });
    for (final s in r.segments) {
      expect(s.startM + s.lengthM, lessThanOrEqualTo(dims.lengthM + 1e-6));
      expect(s.bed, lessThan(dims.beds));
    }
  });

  test('medidas inválidas no rompen nada', () {
    const bad = GardenDims(lengthM: 3, widthM: 0.5, paths: 3);
    expect(bad.valid, isFalse);
    expect(LayoutEngine.plan(bad, {'tomate': 1}).segments, isEmpty);
  });

  test('la propuesta ocupa ~85 % y todo cabe', () {
    final ids = ['tomate', 'lechuga', 'zanahoria', 'judia'];
    final counts = LayoutEngine.suggestCounts(dims, ids);
    final r = LayoutEngine.plan(dims, counts);
    expect(r.unplaced, isEmpty);
    expect(r.usedM2 / dims.usableAreaM2, inInclusiveRange(0.6, 0.9));
  });
}
