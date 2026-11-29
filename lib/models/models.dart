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
  }) : items = items ?? <String, int>{};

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
      );
}
