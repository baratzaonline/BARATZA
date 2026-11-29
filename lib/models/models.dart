class Profile {
  Profile({required this.name, this.photoPath});

  final String name;
  final String? photoPath;

  Map<String, dynamic> toJson() => {'name': name, 'photoPath': photoPath};

  factory Profile.fromJson(Map<String, dynamic> j) =>
      Profile(name: j['name'] as String, photoPath: j['photoPath'] as String?);
}

class Garden {
  Garden({
    required this.id,
    required this.name,
    required this.country,
    required this.province,
    required this.town,
    this.lengthM = 6,
    this.widthM = 4,
    this.paths = 2,
    this.pathWidthCm = 40,
    Map<String, int>? items,
    Map<String, List<int>>? spacing,
    Map<String, List<int>>? rows,
    Map<String, int>? gaps,
    this.zone = 'litoral',
    List<JournalEntry>? journal,
  })  : journal = journal ?? <JournalEntry>[],
        items = items ?? <String, int>{},
        spacing = spacing ?? <String, List<int>>{},
        rows = rows ?? <String, List<int>>{},
        gaps = gaps ?? <String, int>{};

  final String id;
  String name;
  String country;
  String province;
  String town;
  double lengthM;
  double widthM;
  int paths;
  int pathWidthCm;

  /// id de cultivo → número de plantas.
  Map<String, int> items;

  /// Marco de plantación elegido por cultivo: id → [entre plantas, entre líneas]
  /// en cm. Si un cultivo no aparece, se usa el recomendado.
  Map<String, List<int>> spacing;

  /// Filas elegidas por cultivo: id → índices de cama (0 = norte). Si un
  /// cultivo no aparece, se coloca automáticamente.
  Map<String, List<int>> rows;

  /// Hueco libre (cm) que se deja antes de un cultivo al empezar su fila.
  Map<String, int> gaps;

  /// Zona climática: litoral, interior o mediterraneo (ajusta las fechas).
  String zone;

  /// Cuaderno de huerta.
  List<JournalEntry> journal;

  String get locationText {
    final parts = <String>[
      if (town.isNotEmpty) town,
      if (province.isNotEmpty) province,
      if (country.isNotEmpty) country,
    ];
    return parts.join(', ');
  }

  Garden copy() => Garden.fromJson(toJson());

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'country': country,
        'province': province,
        'town': town,
        'lengthM': lengthM,
        'widthM': widthM,
        'paths': paths,
        'pathWidthCm': pathWidthCm,
        'items': items,
        'spacing': spacing,
        'rows': rows,
        'gaps': gaps,
        'zone': zone,
        'journal': [for (final e in journal) e.toJson()],
      };

  factory Garden.fromJson(Map<String, dynamic> j) => Garden(
        id: j['id'] as String,
        name: j['name'] as String,
        country: (j['country'] ?? '') as String,
        province: (j['province'] ?? '') as String,
        town: (j['town'] ?? '') as String,
        lengthM: (j['lengthM'] as num).toDouble(),
        widthM: (j['widthM'] as num).toDouble(),
        paths: (j['paths'] as num).toInt(),
        pathWidthCm: (j['pathWidthCm'] as num).toInt(),
        items: {
          for (final e in ((j['items'] ?? {}) as Map).entries)
            e.key as String: (e.value as num).toInt(),
        },
        spacing: {
          for (final e in ((j['spacing'] ?? {}) as Map).entries)
            e.key as String: [
              for (final v in (e.value as List)) (v as num).toInt(),
            ],
        },
        rows: {
          for (final e in ((j['rows'] ?? {}) as Map).entries)
            e.key as String: [
              for (final v in (e.value as List)) (v as num).toInt(),
            ],
        },
        gaps: {
          for (final e in ((j['gaps'] ?? {}) as Map).entries)
            e.key as String: (e.value as num).toInt(),
        },
        zone: (j['zone'] ?? 'litoral') as String,
        journal: [
          for (final e in ((j['journal'] ?? []) as List))
            JournalEntry.fromJson(Map<String, dynamic>.from(e as Map)),
        ],
      );
}

/// Tipos de anotación del cuaderno de huerta.
class EntryType {
  static const sown = 'sown';
  static const planted = 'planted';
  static const harvested = 'harvested';
  static const note = 'note';
  static const all = [sown, planted, harvested, note];
}

/// Una anotación del cuaderno: algo que pasó en la huerta en una fecha real.
class JournalEntry {
  JournalEntry({
    required this.id,
    required this.type,
    required this.date,
    this.cropId,
    this.note = '',
  });

  final String id;
  final String type;

  /// Fecha en formato AAAA-MM-DD.
  final String date;

  /// Cultivo al que se refiere (null en notas generales).
  final String? cropId;
  final String note;

  DateTime get dateTime => DateTime.tryParse(date) ?? DateTime(2000);
  int get year => dateTime.year;

  /// ¿Cuenta como "plantado ese año" para la rotación?
  bool get isPlanting => type == EntryType.sown || type == EntryType.planted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'date': date,
        'cropId': cropId,
        'note': note,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
        id: j['id'] as String,
        type: j['type'] as String,
        date: j['date'] as String,
        cropId: j['cropId'] as String?,
        note: (j['note'] ?? '') as String,
      );

  static String formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
