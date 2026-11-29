import 'package:baratza/data/companions.dart';
import 'package:baratza/data/crops.dart';
import 'package:baratza/data/zones.dart';
import 'package:baratza/engine/layout_engine.dart';
import 'package:baratza/engine/rotation.dart';
import 'package:baratza/models/models.dart';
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

  test('un marco distinto cambia el espacio que ocupa cada planta', () {
    // Tomate a 100 x 100 cm: 1 m² por planta -> 6 plantas = 6 m².
    final r = LayoutEngine.plan(
      dims,
      {'tomate': 6},
      spacing: {
        'tomate': [100, 100]
      },
    );
    expect(r.placed['tomate'], 6);
    expect(r.usedM2, closeTo(6.0, 0.001));
  });

  test('Spacing.of usa el recomendado si no hay marco propio', () {
    final tomate = cropById('tomate')!;
    expect(Spacing.of(tomate, const {}).plantCm, 50);
    expect(Spacing.of(tomate, const {}).rowCm, 80);
    expect(
        Spacing.of(tomate, {
          'tomate': [60, 90]
        }).rowCm,
        90);
  });

  test('catálogo: 45 cultivos, ids únicos y meses válidos', () {
    expect(kCrops.length, greaterThanOrEqualTo(45));
    expect(kCrops.map((c) => c.id).toSet().length, kCrops.length);
    for (final c in kCrops) {
      expect(c.plantCm, greaterThan(0));
      expect(c.rowCm, greaterThan(0));
      expect(c.water, inInclusiveRange(1, 3));
      expect(c.sow, isNotEmpty);
      expect(c.harvest, isNotEmpty);
      for (final m in [...c.sow, ...c.harvest]) {
        expect(m, inInclusiveRange(1, 12));
      }
      expect(c.emoji, isNotEmpty);
      expect(c.waterText('es'), isNotEmpty);
      expect(c.waterText('eu'), isNotEmpty);
    }
  });

  group('zonas', () {
    final tomate = cropById('tomate')!;
    final ajo = cropById('ajo')!;

    test('litoral deja las fechas como están', () {
      expect(Zones.sow(tomate, 'litoral'), [2, 3, 5]);
      expect(Zones.harvest(tomate, 'litoral'), [7, 8, 9, 10]);
    });

    test('interior retrasa la primavera y adelanta el otoño', () {
      expect(Zones.sow(tomate, 'interior'), [3, 4, 6]);
      expect(Zones.sow(ajo, 'interior'), [10, 11]);
      expect(Zones.harvest(tomate, 'interior'), [8, 9, 10]);
    });

    test('mediterráneo adelanta la primavera y retrasa el otoño (con vuelta de año)', () {
      expect(Zones.sow(tomate, 'mediterraneo'), [1, 2, 4]);
      expect(Zones.sow(ajo, 'mediterraneo'), [1, 12]);
    });

    test('zona sugerida por provincia', () {
      expect(Zones.suggestForProvince('Bizkaia'), 'litoral');
      expect(Zones.suggestForProvince('Araba/Álava'), 'interior');
      expect(Zones.suggestForProvince('Valencia/València'), 'mediterraneo');
    });
  });

  group('vecinos', () {
    test('las relaciones son simétricas', () {
      expect(Companions.areFriends('tomate', 'albahaca'), isTrue);
      expect(Companions.areFriends('albahaca', 'tomate'), isTrue);
      expect(Companions.areFoes('tomate', 'patata'), isTrue);
      expect(Companions.areFoes('patata', 'tomate'), isTrue);
    });

    test('nadie es a la vez buen y mal vecino de otro', () {
      for (final c in kCrops) {
        expect(Companions.friends(c.id).intersection(Companions.foes(c.id)),
            isEmpty,
            reason: c.id);
      }
    });

    test('todos los ids de las asociaciones existen en el catálogo', () {
      for (final c in kCrops) {
        for (final o in {...Companions.friends(c.id), ...Companions.foes(c.id)}) {
          expect(cropById(o), isNotNull, reason: '${c.id} -> $o');
        }
      }
    });

    test('el plano separa en camas distintas a los malos vecinos', () {
      final r = LayoutEngine.plan(dims, {'tomate': 6, 'patata': 15});
      final bedsTomate =
          r.segments.where((s) => s.cropId == 'tomate').map((s) => s.bed).toSet();
      final bedsPatata =
          r.segments.where((s) => s.cropId == 'patata').map((s) => s.bed).toSet();
      expect(bedsTomate.intersection(bedsPatata), isEmpty);
      expect(r.unplaced, isEmpty);
      expect(Companions.pairsInSameBed(r, foes: true), isEmpty);
    });

    test('si no hay más camas, se avisa de la pareja que comparte cama', () {
      const una = GardenDims(lengthM: 6, widthM: 2, paths: 0);
      final r = LayoutEngine.plan(una, {'tomate': 6, 'patata': 6});
      expect(Companions.pairsInSameBed(r, foes: true).length, 1);
    });
  });

  group('rotación', () {
    Garden garden({required String date, required List<String> items}) => Garden(
          id: 'g',
          name: 'Huerta',
          country: 'España',
          province: 'Bizkaia',
          town: 'Bilbao',
          items: {for (final i in items) i: 6},
          journal: [
            JournalEntry(
                id: '1', type: EntryType.sown, date: date, cropId: 'tomate'),
          ],
        );

    test('avisa si repites familia respecto al año pasado', () {
      final rep = RotationAdvisor.check(
          garden(date: '2025-05-10', items: ['pimiento']), 2026);
      expect(rep.hasHistory, isTrue);
      expect(rep.conflicts.length, 1);
      expect(rep.conflicts.first.family, 'Solanáceas');
      expect(rep.suggestions['Solanáceas'], contains('Leguminosas'));
    });

    test('sin conflicto si cambias de familia', () {
      final rep = RotationAdvisor.check(
          garden(date: '2025-05-10', items: ['judia']), 2026);
      expect(rep.hasHistory, isTrue);
      expect(rep.conflicts, isEmpty);
    });

    test('solo cuenta el año anterior', () {
      final rep = RotationAdvisor.check(
          garden(date: '2024-05-10', items: ['pimiento']), 2026);
      expect(rep.hasHistory, isFalse);
      expect(rep.conflicts, isEmpty);
    });

    test('las cosechas y notas no cuentan como plantación', () {
      final g = garden(date: '2025-05-10', items: ['pimiento']);
      g.journal = [
        JournalEntry(
            id: '2',
            type: EntryType.harvested,
            date: '2025-09-01',
            cropId: 'tomate'),
      ];
      expect(RotationAdvisor.check(g, 2026).hasHistory, isFalse);
    });
  });

  test('la huerta conserva zona, cuaderno y marcos al guardar y cargar', () {
    final g = Garden(
      id: 'g1',
      name: 'Mi huerta',
      country: 'España',
      province: 'Araba/Álava',
      town: 'Vitoria-Gasteiz',
      zone: 'interior',
      items: {'tomate': 6},
      spacing: {
        'tomate': [60, 90]
      },
      journal: [
        JournalEntry(
            id: 'a',
            type: EntryType.planted,
            date: '2026-05-12',
            cropId: 'tomate',
            note: 'Plantel de mi vecino'),
      ],
    );
    final copy = Garden.fromJson(g.toJson());
    expect(copy.zone, 'interior');
    expect(copy.spacing['tomate'], [60, 90]);
    expect(copy.journal.single.note, 'Plantel de mi vecino');
    expect(copy.journal.single.year, 2026);
  });

  group('filas elegidas', () {
    test('un cultivo con fila elegida va solo en esa fila', () {
      final r = LayoutEngine.plan(dims, {'tomate': 6, 'lechuga': 10},
          rows: {'tomate': [2]});
      final beds =
          r.segments.where((s) => s.cropId == 'tomate').map((s) => s.bed).toSet();
      expect(beds, {2});
      expect(r.unplaced, isEmpty);
    });

    test('el hueco deja espacio libre antes del cultivo', () {
      final r = LayoutEngine.plan(dims, {'tomate': 2},
          rows: {'tomate': [1]}, gaps: {'tomate': 100});
      final s = r.segments.single;
      expect(s.bed, 1);
      expect(s.startM, closeTo(1.0, 1e-9));
    });

    test('lo que no cabe en la fila elegida queda sin colocar', () {
      final r = LayoutEngine.plan(dims, {'tomate': 40}, rows: {'tomate': [0]});
      expect(r.placed['tomate']! < 40, isTrue);
      expect(r.unplaced['tomate'], 40 - r.placed['tomate']!);
    });

    test('los cultivos automáticos rellenan el hueco que queda', () {
      final r = LayoutEngine.plan(dims, {'tomate': 2, 'lechuga': 5},
          rows: {'tomate': [0]}, gaps: {'tomate': 100});
      final tom = r.segments.firstWhere((s) => s.cropId == 'tomate');
      expect(tom.startM, closeTo(1.0, 1e-9));
      expect(r.unplaced, isEmpty);
      for (final a in r.segments.where((s) => s.bed == 0)) {
        for (final b in r.segments.where((s) => s.bed == 0 && s != a)) {
          final overlap = a.startM < b.startM + b.lengthM - 1e-9 &&
              b.startM < a.startM + a.lengthM - 1e-9;
          expect(overlap, isFalse);
        }
      }
    });

    test('filas fuera de rango se ignoran y el cultivo se coloca solo', () {
      final r = LayoutEngine.plan(dims, {'tomate': 6}, rows: {'tomate': [9]});
      expect(r.placed['tomate'], 6);
    });

    test('la huerta conserva filas y huecos al guardar y cargar', () {
      final g = Garden(
        id: 'g',
        name: 'x',
        country: '',
        province: '',
        town: '',
        rows: {
          'tomate': [0, 2]
        },
        gaps: {'tomate': 30},
      );
      final c = Garden.fromJson(g.toJson());
      expect(c.rows['tomate'], [0, 2]);
      expect(c.gaps['tomate'], 30);
    });
  });
}
