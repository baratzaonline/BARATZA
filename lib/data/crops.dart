import 'crops_more.dart';

/// Catálogo de cultivos (fase 1).
///
/// Los valores son ORIENTATIVOS para clima templado/atlántico y están
/// escritos a mano; no proceden de ninguna fuente protegida. Pendiente:
/// ajustar por zona climática (fase 4) y revisar los textos en euskera.
class Crop {
  const Crop({
    required this.id,
    required this.emoji,
    required this.nameEs,
    required this.nameEu,
    required this.family,
    required this.tall,
    required this.plantCm,
    required this.rowCm,
    required this.defaultCount,
    required this.water,
    required this.sow,
    required this.harvest,
    required this.color,
    required this.howEs,
    required this.howEu,
    this.waterEs = '',
    this.waterEu = '',
  });

  final String id;

  /// Icono que se dibuja en el plano.
  final String emoji;
  final String nameEs;
  final String nameEu;
  final String family;
  final bool tall;

  /// Distancia recomendada entre plantas dentro de la línea (cm).
  final int plantCm;

  /// Distancia recomendada entre líneas (cm).
  final int rowCm;

  /// Cantidad típica para una huerta familiar (se usa para proponer).
  final int defaultCount;

  /// 1 = poco, 2 = medio, 3 = mucho.
  final int water;

  /// Meses (1-12) de siembra o plantación.
  final List<int> sow;

  /// Meses (1-12) de cosecha.
  final List<int> harvest;
  final int color;
  final String howEs;
  final String howEu;

  /// Texto de riego propio; si está vacío se usa el genérico del nivel.
  final String waterEs;
  final String waterEu;

  String name(String lang) => lang == 'eu' ? nameEu : nameEs;
  String how(String lang) => lang == 'eu' ? howEu : howEs;

  String waterText(String lang) {
    final own = lang == 'eu' ? waterEu : waterEs;
    if (own.isNotEmpty) return own;
    return (lang == 'eu' ? _waterGenericEu : _waterGenericEs)[water - 1];
  }

  /// Superficie que ocupa una planta con el marco recomendado (m²).
  double get areaM2 => plantCm * rowCm / 10000.0;
}

const List<String> _waterGenericEs = [
  'Riego bajo: solo cuando la tierra lleve varios días seca.',
  'Riego medio: 1-2 veces por semana, más en verano.',
  'Riego alto: abundante y regular, 2-3 veces por semana en verano.',
];
const List<String> _waterGenericEu = [
  'Ur gutxi: lurra egun batzuetan lehor egon denean bakarrik.',
  'Ur ertaina: astean 1-2 aldiz, udan gehiago.',
  'Ur asko: ugari eta erregularki, udan astean 2-3 aldiz.',
];

/// Todos los cultivos del catálogo.
const List<Crop> kCrops = [...kBaseCrops, ...kMoreCrops];

Crop? cropById(String id) {
  for (final c in kCrops) {
    if (c.id == id) return c;
  }
  return null;
}

const List<Crop> kBaseCrops = [
  Crop(
    id: 'tomate',
    emoji: '🍅',
    nameEs: 'Tomate',
    nameEu: 'Tomatea',
    family: 'Solanáceas',
    tall: true,
    plantCm: 50,
    rowCm: 80,
    defaultCount: 6,
    water: 3,
    sow: [2, 3, 5],
    harvest: [7, 8, 9, 10],
    color: 0xFFE53935,
    howEs:
        'Siembra en semillero protegido en febrero-marzo y trasplanta en mayo, cuando ya no hay riesgo de helada. Entutora la planta y quita los chupones. Entierra el tallo hasta las primeras hojas.',
    howEu:
        'Ereiñ ereinlekuan otsaila-martxoan eta aldatu maiatzean, izotz arriskurik ez dagoenean. Jarri tutorea eta kendu zurrupak. Lurperatu zurtoina lehen hostoetaraino.',
    waterEs:
        'Riego alto: abundante y regular, 2-3 veces por semana en verano, al pie y sin mojar las hojas.',
    waterEu:
        'Ur asko behar du: ugari eta erregularki, udan astean 2-3 aldiz, oinean eta hostoak busti gabe.',
  ),
  Crop(
    id: 'pimiento',
    emoji: '🌶️',
    nameEs: 'Pimiento',
    nameEu: 'Piperra',
    family: 'Solanáceas',
    tall: false,
    plantCm: 40,
    rowCm: 60,
    defaultCount: 6,
    water: 2,
    sow: [2, 3, 5],
    harvest: [8, 9, 10],
    color: 0xFFFB8C00,
    howEs:
        'Semillero protegido en febrero-marzo y trasplante en mayo, con la tierra ya caliente. Conviene un tutor si la planta carga mucho fruto.',
    howEu:
        'Ereinlekua babestuta otsaila-martxoan eta aldaketa maiatzean, lurra beroa dagoenean. Tutorea komeni da fruitu asko badu.',
    waterEs:
        'Riego medio-alto: 2 veces por semana en verano; evita que la tierra se seque del todo.',
    waterEu:
        'Ur ertain-handia: udan astean 2 aldiz; saihestu lurra erabat lehortzea.',
  ),
  Crop(
    id: 'judia',
    emoji: '🌱',
    nameEs: 'Judía verde (enana)',
    nameEu: 'Babarrun berdea (txikia)',
    family: 'Leguminosas',
    tall: false,
    plantCm: 10,
    rowCm: 50,
    defaultCount: 40,
    water: 2,
    sow: [5, 6, 7],
    harvest: [7, 8, 9],
    color: 0xFF43A047,
    howEs:
        'Siembra directa de mayo a julio, 3-4 cm de profundidad, cuando la tierra ya está templada. Se puede escalonar cada 3 semanas para cosechar más tiempo.',
    howEu:
        'Zuzenean ereiñ maiatzetik uztailera, 3-4 cm-ko sakonera, lurra epeldu denean. 3 astez behin ereinez gero, uzta luzeagoa izango da.',
    waterEs:
        'Riego medio: 1-2 veces por semana; sobre todo en floración y cuajado de la vaina.',
    waterEu:
        'Ur ertaina: astean 1-2 aldiz; batez ere loraldian eta lekaleak egiten hasten direnean.',
  ),
  Crop(
    id: 'calabacin',
    emoji: '🥒',
    nameEs: 'Calabacín',
    nameEu: 'Kalabazina',
    family: 'Cucurbitáceas',
    tall: false,
    plantCm: 80,
    rowCm: 100,
    defaultCount: 2,
    water: 3,
    sow: [5],
    harvest: [7, 8, 9, 10],
    color: 0xFF9CCC65,
    howEs:
        'Siembra o trasplanta en mayo, de 2 a 3 semillas por golpe. Necesita mucho espacio y compost. Recoge los frutos pequeños para que siga produciendo.',
    howEu:
        'Ereiñ edo aldatu maiatzean, 2-3 hazi leku bakoitzean. Leku asko eta konposta behar ditu. Bildu fruitu txikiak ekoizten jarrai dezan.',
    waterEs: 'Riego alto: 2-3 veces por semana en verano, siempre al pie.',
    waterEu: 'Ur asko behar du: udan astean 2-3 aldiz, beti oinean.',
  ),
  Crop(
    id: 'lechuga',
    emoji: '🥬',
    nameEs: 'Lechuga',
    nameEu: 'Leka',
    family: 'Compuestas',
    tall: false,
    plantCm: 30,
    rowCm: 30,
    defaultCount: 12,
    water: 2,
    sow: [3, 4, 5, 6, 7, 8, 9, 10],
    harvest: [5, 6, 7, 8, 9, 10, 11],
    color: 0xFF7CB342,
    howEs:
        'Trasplanta plantones de marzo a octubre, sin enterrar el cogollo. Planta pocas cada 2-3 semanas para no tener todas a la vez. En verano, mejor a media sombra.',
    howEu:
        'Aldatu landareak martxotik urrira, bihotza lurperatu gabe. Landatu gutxi 2-3 astez behin, denak batera ez izateko. Udan, itzal erdian hobe.',
    waterEs:
        'Riego medio y frecuente: tierra siempre algo húmeda, poca agua cada 2-3 días en verano.',
    waterEu:
        'Ur ertaina eta maiz: lurra beti apur bat hezea, udan 2-3 egunez behin ur gutxi.',
  ),
  Crop(
    id: 'acelga',
    emoji: '🥬',
    nameEs: 'Acelga',
    nameEu: 'Azelga',
    family: 'Quenopodiáceas',
    tall: false,
    plantCm: 30,
    rowCm: 40,
    defaultCount: 6,
    water: 2,
    sow: [3, 4, 5, 6, 7, 8],
    harvest: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
    color: 0xFF2E7D32,
    howEs:
        'Siembra directa o trasplante de marzo a agosto. Corta las hojas externas y deja el centro para que rebrote; da cosecha casi todo el año.',
    howEu:
        'Zuzenean ereiñ edo aldatu martxotik abuztura. Moztu kanpoko hostoak eta utzi erdikoa berriro ernamuintzeko; ia urte osoan ematen du uzta.',
    waterEs: 'Riego medio: 1-2 veces por semana; aguanta bien algo de frío.',
    waterEu: 'Ur ertaina: astean 1-2 aldiz; hotz apur bat ondo jasaten du.',
  ),
  Crop(
    id: 'zanahoria',
    emoji: '🥕',
    nameEs: 'Zanahoria',
    nameEu: 'Azenarioa',
    family: 'Umbelíferas',
    tall: false,
    plantCm: 5,
    rowCm: 25,
    defaultCount: 60,
    water: 2,
    sow: [3, 4, 5, 6, 7],
    harvest: [6, 7, 8, 9, 10, 11],
    color: 0xFFFF7043,
    howEs:
        'Siembra directa de marzo a julio en tierra suelta y sin piedras; aclara las plantas a 5 cm. No trasplantar. La tierra debe estar mullida en profundidad.',
    howEu:
        'Zuzenean ereiñ martxotik uztailera lur solte eta harri gabean; urritu landareak 5 cm-ra. Ez aldatu. Lurra sakonean ahulduta egon behar da.',
    waterEs:
        'Riego medio y regular, sobre todo hasta que nace; evita encharcar.',
    waterEu: 'Ur ertaina eta erregularra, batez ere ernatu arte; ez urpetu.',
  ),
  Crop(
    id: 'puerro',
    emoji: '🌱',
    nameEs: 'Puerro',
    nameEu: 'Porrua',
    family: 'Amarilidáceas',
    tall: false,
    plantCm: 15,
    rowCm: 30,
    defaultCount: 20,
    water: 2,
    sow: [3, 4, 5, 6, 7],
    harvest: [10, 11, 12, 1, 2, 3],
    color: 0xFF26A69A,
    howEs:
        'Semillero de marzo a mayo y trasplante en junio-julio en un hoyo profundo para que blanquee. Aguanta bien el invierno en la huerta.',
    howEu:
        'Ereinlekua martxotik maiatzera eta aldaketa ekaina-uztailean zulo sakon batean, zuritu dadin. Neguan ondo irauten du baratzean.',
    waterEs: 'Riego medio: 1-2 veces por semana en verano.',
    waterEu: 'Ur ertaina: udan astean 1-2 aldiz.',
  ),
  Crop(
    id: 'cebolla',
    emoji: '🧅',
    nameEs: 'Cebolla',
    nameEu: 'Tipula',
    family: 'Amarilidáceas',
    tall: false,
    plantCm: 12,
    rowCm: 25,
    defaultCount: 30,
    water: 1,
    sow: [2, 3],
    harvest: [7, 8],
    color: 0xFFBA68C8,
    howEs:
        'Planta bulbillos o plantel en febrero-marzo, sin enterrar del todo el bulbo. Recoge cuando las hojas se doblan y se secan; deja secar al sol unos días.',
    howEu:
        'Landatu tipulak edo landareak otsaila-martxoan, bulboa erabat lurperatu gabe. Bildu hostoak okertu eta lehortzen direnean; utzi egun batzuk eguzkitan lehortzen.',
    waterEs:
        'Riego bajo-medio: poco y espaciado; deja de regar al final del ciclo.',
    waterEu:
        'Ur gutxi-ertaina: gutxi eta tarte luzeekin; zikloaren amaieran utzi ureztatzeari.',
  ),
  Crop(
    id: 'ajo',
    emoji: '🧄',
    nameEs: 'Ajo',
    nameEu: 'Baratxuria',
    family: 'Amarilidáceas',
    tall: false,
    plantCm: 10,
    rowCm: 25,
    defaultCount: 30,
    water: 1,
    sow: [11, 12],
    harvest: [6, 7],
    color: 0xFFD7CCC8,
    howEs:
        'Planta los dientes con la punta hacia arriba en noviembre-diciembre, a 3-4 cm de profundidad. Se cosecha cuando se secan las hojas, en junio-julio.',
    howEu:
        'Landatu ale-puntak gorantz azaroan-abenduan, 3-4 cm-ko sakonera. Hostoak lehortzen direnean biltzen da, ekainean-uztailean.',
    waterEs: 'Riego bajo: casi nada en invierno; algo en primavera si no llueve.',
    waterEu: 'Ur gutxi: ia ezer ez neguan; udaberrian apur bat euririk ez badu.',
  ),
  Crop(
    id: 'patata',
    emoji: '🥔',
    nameEs: 'Patata',
    nameEu: 'Patata',
    family: 'Solanáceas',
    tall: false,
    plantCm: 30,
    rowCm: 70,
    defaultCount: 15,
    water: 2,
    sow: [3, 4],
    harvest: [7, 8, 9],
    color: 0xFFA1887F,
    howEs:
        'Planta patatas de siembra brotadas en marzo-abril a 10 cm de profundidad. Aporca (arrima tierra al pie) cuando la planta tenga 15-20 cm. Recoge cuando se seca la mata.',
    howEu:
        'Landatu ernamuindako patatak martxoan-apirilean 10 cm-ko sakonera. Lurra gerturatu oinera landareak 15-20 cm dituenean. Bildu mata lehortzen denean.',
    waterEs: 'Riego medio: 1 vez por semana; más en la formación de tubérculos.',
    waterEu: 'Ur ertaina: astean behin; gehiago tuberkuluak egiten ari direnean.',
  ),
  Crop(
    id: 'haba',
    emoji: '🌱',
    nameEs: 'Haba',
    nameEu: 'Baba',
    family: 'Leguminosas',
    tall: true,
    plantCm: 15,
    rowCm: 50,
    defaultCount: 30,
    water: 1,
    sow: [10, 11, 2],
    harvest: [4, 5, 6],
    color: 0xFF66BB6A,
    howEs:
        'Siembra directa en octubre-noviembre (o en febrero) a 4-5 cm. Despunta cuando florece para reducir pulgón. Mejora el suelo al fijar nitrógeno.',
    howEu:
        'Zuzenean ereiñ urrian-azaroan (edo otsailean) 4-5 cm-ko sakonera. Muturra moztu loratzen denean, ezkoa gutxitzeko. Lurra hobetzen du nitrogenoa finkatuta.',
    waterEs: 'Riego bajo-medio: solo si hay sequía en floración.',
    waterEu: 'Ur gutxi-ertaina: loraldian lehorterik badago bakarrik.',
  ),
  Crop(
    id: 'col',
    emoji: '🥬',
    nameEs: 'Col / repollo',
    nameEu: 'Aza',
    family: 'Crucíferas',
    tall: false,
    plantCm: 50,
    rowCm: 60,
    defaultCount: 6,
    water: 2,
    sow: [6, 7],
    harvest: [10, 11, 12, 1, 2, 3],
    color: 0xFF00897B,
    howEs:
        'Trasplanta en junio-julio para cosechar en otoño-invierno. Necesita suelo rico y firme. Vigila las orugas de la mariposa de la col.',
    howEu:
        'Aldatu ekainean-uztailean udazkenean-neguan biltzeko. Lur aberats eta sendoa behar du. Begiratu azaren tximeletaren beldarrak.',
    waterEs: 'Riego medio: 1-2 veces por semana mientras crece.',
    waterEu: 'Ur ertaina: astean 1-2 aldiz hazten ari den bitartean.',
  ),
  Crop(
    id: 'remolacha',
    emoji: '🟣',
    nameEs: 'Remolacha',
    nameEu: 'Erremolatxa',
    family: 'Quenopodiáceas',
    tall: false,
    plantCm: 10,
    rowCm: 30,
    defaultCount: 30,
    water: 2,
    sow: [4, 5, 6, 7],
    harvest: [7, 8, 9, 10, 11],
    color: 0xFF8E24AA,
    howEs:
        'Siembra directa de abril a julio a 2 cm; cada semilla da varias plantas, así que aclara. Cosecha cuando las raíces midan 5-7 cm.',
    howEu:
        'Zuzenean ereiñ apiriletik uztailera 2 cm-ko sakonera; hazi bakoitzak landare gutxi batzuk ematen ditu, beraz urritu. Bildu sustraiek 5-7 cm dituztenean.',
    waterEs: 'Riego medio y regular; evita que se seque la tierra.',
    waterEu: 'Ur ertaina eta erregularra; ez utzi lurra lehortzen.',
  ),
  Crop(
    id: 'rabano',
    emoji: '🌱',
    nameEs: 'Rábano',
    nameEu: 'Errefautxoa',
    family: 'Crucíferas',
    tall: false,
    plantCm: 5,
    rowCm: 15,
    defaultCount: 40,
    water: 2,
    sow: [3, 4, 5, 6, 7, 8, 9, 10],
    harvest: [4, 5, 6, 7, 8, 9, 10, 11],
    color: 0xFFEC407A,
    howEs:
        'Siembra directa de marzo a octubre a 1 cm. Es el más rápido: se cosecha a las 4-6 semanas. Útil para marcar las líneas de cultivos lentos como la zanahoria.',
    howEu:
        'Zuzenean ereiñ martxotik urrira 1 cm-ko sakonera. Azkarrena da: 4-6 astera biltzen da. Erabilgarria azenarioa bezalako motelen lerroak markatzeko.',
    waterEs: 'Riego medio y frecuente, con poca cantidad; si no, se vuelve picante.',
    waterEu: 'Ur ertaina eta maiz, kantitate gutxi; bestela, minbera bihurtzen da.',
  ),
];
