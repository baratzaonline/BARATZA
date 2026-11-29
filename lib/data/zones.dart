import 'crops.dart';

/// Zona climática. El catálogo está escrito para clima templado/atlántico
/// (litoral); las otras zonas desplazan las fechas un mes de forma
/// aproximada: en el interior (más frío) lo de primavera se retrasa y lo de
/// otoño se adelanta; en el Mediterráneo (más cálido) al revés.
class Zone {
  const Zone({
    required this.id,
    required this.nameEs,
    required this.nameEu,
    required this.descEs,
    required this.descEu,
    required this.springShift,
    required this.autumnShift,
  });

  final String id;
  final String nameEs;
  final String nameEu;
  final String descEs;
  final String descEu;

  /// Meses de desplazamiento de lo que se hace de febrero a septiembre.
  final int springShift;

  /// Meses de desplazamiento de las siembras de octubre a enero.
  final int autumnShift;

  String name(String lang) => lang == 'eu' ? nameEu : nameEs;
  String desc(String lang) => lang == 'eu' ? descEu : descEs;
}

const List<Zone> kZones = [
  Zone(
    id: 'litoral',
    nameEs: 'Litoral / atlántico',
    nameEu: 'Kostaldea / atlantikoa',
    descEs: 'Costa y valles suaves: pocas heladas, veranos templados.',
    descEu: 'Kostaldea eta haran leunak: izotz gutxi, uda epelak.',
    springShift: 0,
    autumnShift: 0,
  ),
  Zone(
    id: 'interior',
    nameEs: 'Interior / frío',
    nameEu: 'Barnealdea / hotza',
    descEs: 'Meseta, montaña y valles fríos: heladas tardías y tempranas.',
    descEu: 'Goi-lautada, mendia eta haran hotzak: izotz berantiarrak eta goiztiarrak.',
    springShift: 1,
    autumnShift: -1,
  ),
  Zone(
    id: 'mediterraneo',
    nameEs: 'Mediterráneo / cálido',
    nameEu: 'Mediterraneoa / beroa',
    descEs: 'Costa mediterránea, sur y Canarias: inviernos suaves, veranos largos.',
    descEu: 'Mediterraneo kostaldea, hegoaldea eta Kanariak: neguak leunak, udak luzeak.',
    springShift: -1,
    autumnShift: 1,
  ),
];

Zone zoneById(String id) {
  for (final z in kZones) {
    if (z.id == id) return z;
  }
  return kZones.first;
}

class Zones {
  static int _wrap(int m) => ((m - 1) % 12 + 12) % 12 + 1;

  static List<int> _shift(List<int> months, int spring, int autumn,
      {required bool harvest}) {
    final out = <int>{};
    for (final m in months) {
      int shift;
      if (harvest) {
        // Solo se desplazan las cosechas de la temporada de crecimiento.
        shift = (m >= 4 && m <= 9) ? spring : 0;
      } else if (m >= 2 && m <= 9) {
        shift = spring;
      } else {
        shift = autumn;
      }
      out.add(_wrap(m + shift));
    }
    final list = out.toList()..sort();
    return list;
  }

  /// Meses de siembra o plantación del cultivo en la zona.
  static List<int> sow(Crop c, String zoneId) {
    final z = zoneById(zoneId);
    return _shift(c.sow, z.springShift, z.autumnShift, harvest: false);
  }

  /// Meses de cosecha del cultivo en la zona.
  static List<int> harvest(Crop c, String zoneId) {
    final z = zoneById(zoneId);
    return _shift(c.harvest, z.springShift, z.autumnShift, harvest: true);
  }

  /// Zona sugerida según la provincia (se puede cambiar a mano).
  static String suggestForProvince(String province) {
    const mediterranean = {
      'Alicante/Alacant',
      'Almería',
      'Cádiz',
      'Castellón/Castelló',
      'Granada',
      'Huelva',
      'Illes Balears',
      'Las Palmas',
      'Málaga',
      'Murcia',
      'Santa Cruz de Tenerife',
      'Sevilla',
      'Tarragona',
      'Valencia/València',
      'Barcelona',
      'Girona',
      'Ceuta',
      'Melilla',
      'Córdoba',
    };
    const litoral = {
      'A Coruña',
      'Pontevedra',
      'Asturias',
      'Cantabria',
      'Bizkaia',
      'Gipuzkoa',
      'Lugo',
    };
    if (mediterranean.contains(province)) return 'mediterraneo';
    if (litoral.contains(province)) return 'litoral';
    return 'interior';
  }
}
