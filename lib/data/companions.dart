import '../engine/layout_engine.dart';

/// Asociaciones de cultivos: buenos y malos vecinos (saber tradicional de
/// huerta, orientativo). Las relaciones son simétricas: basta con declararlas
/// en un sentido.
const Map<String, List<String>> _friendsDecl = {
  'tomate': ['albahaca', 'zanahoria', 'cebolla', 'ajo', 'lechuga', 'perejil', 'cebolleta', 'apio', 'pimiento'],
  'pimiento': ['albahaca', 'cebolla', 'zanahoria', 'perejil', 'piparra'],
  'piparra': ['albahaca', 'cebolla', 'zanahoria'],
  'berenjena': ['judia', 'pimiento'],
  'judia': ['zanahoria', 'pepino', 'lechuga', 'patata', 'maiz', 'apio', 'fresa', 'rabano'],
  'judia_enredo': ['maiz', 'zanahoria', 'lechuga', 'pepino', 'rabano'],
  'haba': ['patata', 'zanahoria', 'lechuga', 'maiz'],
  'guisante': ['zanahoria', 'nabo', 'rabano', 'lechuga', 'pepino', 'maiz'],
  'calabacin': ['maiz', 'judia', 'rabano', 'cebolla'],
  'calabaza': ['maiz', 'judia', 'rabano'],
  'pepino': ['judia', 'guisante', 'maiz', 'lechuga', 'rabano', 'cebolla', 'eneldo'],
  'lechuga': ['zanahoria', 'rabano', 'fresa', 'pepino', 'cebolla', 'puerro', 'espinaca'],
  'zanahoria': ['cebolla', 'puerro', 'ajo', 'lechuga', 'rabano', 'cebollino', 'cebolleta'],
  'cebolla': ['remolacha', 'fresa', 'acelga'],
  'ajo': ['remolacha', 'fresa'],
  'puerro': ['apio', 'fresa'],
  'patata': ['col', 'maiz', 'rabano'],
  'col': ['apio', 'cebolla', 'remolacha', 'eneldo', 'acelga', 'espinaca'],
  'coliflor': ['apio', 'cebolla', 'remolacha', 'eneldo', 'espinaca'],
  'brocoli': ['apio', 'cebolla', 'remolacha', 'eneldo', 'espinaca'],
  'berza': ['apio', 'cebolla', 'remolacha', 'eneldo'],
  'bruselas': ['apio', 'cebolla', 'remolacha', 'eneldo'],
  'lombarda': ['apio', 'cebolla', 'remolacha', 'eneldo'],
  'colinabo': ['cebolla', 'remolacha', 'eneldo'],
  'remolacha': ['colinabo', 'lechuga'],
  'rabano': ['espinaca', 'nabo'],
  'espinaca': ['fresa', 'guisante'],
  'maiz': ['calabaza'],
  'albahaca': ['tomate'],
  'cilantro': ['espinaca'],
};

const Map<String, List<String>> _foesDecl = {
  'tomate': ['patata', 'hinojo', 'col', 'coliflor', 'brocoli', 'bruselas', 'lombarda', 'maiz', 'berza'],
  'pimiento': ['hinojo', 'judia', 'judia_enredo'],
  'piparra': ['hinojo', 'judia', 'judia_enredo'],
  'berenjena': ['hinojo'],
  'judia': ['ajo', 'cebolla', 'puerro', 'cebolleta', 'cebollino', 'hinojo'],
  'judia_enredo': ['ajo', 'cebolla', 'puerro', 'cebolleta', 'cebollino', 'hinojo', 'remolacha', 'col', 'coliflor', 'brocoli', 'berza', 'bruselas', 'lombarda'],
  'haba': ['ajo', 'cebolla', 'puerro', 'cebolleta', 'cebollino', 'hinojo'],
  'guisante': ['ajo', 'cebolla', 'puerro', 'cebolleta', 'cebollino', 'hinojo'],
  'calabacin': ['patata'],
  'calabaza': ['patata'],
  'pepino': ['patata', 'hinojo'],
  'lechuga': ['perejil', 'apio'],
  'zanahoria': ['eneldo', 'hinojo'],
  'patata': ['tomate', 'calabacin', 'calabaza', 'pepino', 'berenjena'],
  'col': ['fresa'],
  'coliflor': ['fresa'],
  'brocoli': ['fresa'],
  'berza': ['fresa'],
  'bruselas': ['fresa'],
  'lombarda': ['fresa'],
  'maiz': ['apio'],
  'cilantro': ['hinojo'],
  'eneldo': ['hinojo'],
  'hinojo': ['cilantro', 'zanahoria', 'tomate', 'judia', 'judia_enredo', 'haba', 'guisante', 'pimiento', 'piparra', 'berenjena', 'pepino'],
};

Map<String, Set<String>> _symmetric(Map<String, List<String>> decl) {
  final out = <String, Set<String>>{};
  decl.forEach((a, list) {
    for (final b in list) {
      (out[a] ??= <String>{}).add(b);
      (out[b] ??= <String>{}).add(a);
    }
  });
  return out;
}

final Map<String, Set<String>> _friends = _symmetric(_friendsDecl);
final Map<String, Set<String>> _foes = _symmetric(_foesDecl);

/// Una pareja de cultivos que comparten cama.
class CropPair {
  const CropPair(this.a, this.b);

  final String a;
  final String b;
}

class Companions {
  static Set<String> friends(String id) => _friends[id] ?? const {};
  static Set<String> foes(String id) => _foes[id] ?? const {};

  static bool areFoes(String a, String b) => foes(a).contains(b);
  static bool areFriends(String a, String b) => friends(a).contains(b);

  /// Parejas de [kind] ('foes' o 'friends') que comparten alguna cama en el plano.
  static List<CropPair> pairsInSameBed(PlanResult plan, {required bool foes}) {
    final beds = <int, Set<String>>{};
    for (final s in plan.segments) {
      (beds[s.bed] ??= <String>{}).add(s.cropId);
    }
    final seen = <String>{};
    final out = <CropPair>[];
    for (final crops in beds.values) {
      final list = crops.toList()..sort();
      for (var i = 0; i < list.length; i++) {
        for (var j = i + 1; j < list.length; j++) {
          final a = list[i];
          final b = list[j];
          final related = foes ? areFoes(a, b) : areFriends(a, b);
          if (related && seen.add('$a|$b')) out.add(CropPair(a, b));
        }
      }
    }
    return out;
  }

  /// Parejas de enemigos entre los cultivos elegidos (estén o no en la misma cama).
  static List<CropPair> foePairsAmong(Iterable<String> ids) {
    final list = ids.toSet().toList()..sort();
    final out = <CropPair>[];
    for (var i = 0; i < list.length; i++) {
      for (var j = i + 1; j < list.length; j++) {
        if (areFoes(list[i], list[j])) out.add(CropPair(list[i], list[j]));
      }
    }
    return out;
  }
}
