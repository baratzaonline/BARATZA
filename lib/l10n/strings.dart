/// Textos de la interfaz en castellano (es) y euskera (eu).
/// Los textos en euskera son un borrador pendiente de revisión.
class S {
  static String lang = 'es';

  static String t(String key) => _m[lang]?[key] ?? _m['es']![key] ?? key;

  /// Texto con huecos {nombre} que se rellenan con [params].
  static String tf(String key, Map<String, String> params) {
    var text = t(key);
    params.forEach((k, v) => text = text.replaceAll('{$k}', v));
    return text;
  }

  static const List<String> monthInitialsEs = [
    'E', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'
  ];
  static const List<String> monthInitialsEu = [
    'U', 'O', 'M', 'A', 'M', 'E', 'U', 'A', 'I', 'U', 'A', 'A'
  ];
  static List<String> get monthInitials =>
      lang == 'eu' ? monthInitialsEu : monthInitialsEs;

  static const List<String> monthNamesEs = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto',
    'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
  ];
  static const List<String> monthNamesEu = [
    'Urtarrila', 'Otsaila', 'Martxoa', 'Apirila', 'Maiatza', 'Ekaina',
    'Uztaila', 'Abuztua', 'Iraila', 'Urria', 'Azaroa', 'Abendua'
  ];
  static const List<String> monthShortEs = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct',
    'nov', 'dic'
  ];
  static const List<String> monthShortEu = [
    'urt', 'ots', 'mar', 'api', 'mai', 'eka', 'uzt', 'abu', 'ira', 'urr',
    'aza', 'abe'
  ];
  static List<String> get monthNames =>
      lang == 'eu' ? monthNamesEu : monthNamesEs;
  static List<String> get monthShort =>
      lang == 'eu' ? monthShortEu : monthShortEs;

  static const Map<String, Map<String, String>> _m = {
    'es': {
      'app_name': 'Baratza',
      'welcome': 'Bienvenido a Baratza',
      'welcome_sub': 'Tu ayuda para la huerta. Solo necesitamos tu nombre.',
      'your_name': 'Tu nombre',
      'name_required': 'Escribe un nombre',
      'photo': 'Foto (opcional)',
      'choose_photo': 'Elegir foto',
      'continue': 'Continuar',
      'save': 'Guardar',
      'cancel': 'Cancelar',
      'delete': 'Eliminar',
      'edit': 'Editar',
      'profile': 'Perfil',
      'language': 'Idioma',
      'my_gardens': 'Mis huertas',
      'new_garden': 'Nueva huerta',
      'edit_garden': 'Editar huerta',
      'no_gardens':
          'Todavía no tienes ninguna huerta.\nCrea la primera con el botón de abajo.',
      'garden_name': 'Nombre de la huerta',
      'country': 'País',
      'province': 'Provincia',
      'town': 'Pueblo',
      'other': 'Otro…',
      'write_town': 'Escribe el pueblo',
      'write_province': 'Escribe la provincia o región',
      'delete_confirm': '¿Eliminar esta huerta? No se puede deshacer.',
      'tab_info': 'Ficha',
      'tab_plan': 'Plano',
      'tab_crops': 'Cultivos',
      'location': 'Ubicación',
      'measures': 'Medidas',
      'length_m': 'Largo (m)',
      'width_m': 'Ancho (m)',
      'paths': 'Pasillos',
      'path_width_cm': 'Ancho pasillo (cm)',
      'beds': 'camas',
      'members': 'Miembros',
      'you_admin': 'Tú · administrador',
      'share_soon':
          'Compartir la huerta con otras personas (invitación por enlace, solo ver o editar, varios administradores) llegará en la fase 3.',
      'add_crops': 'Añadir cultivos',
      'propose': 'Proponer distribución',
      'proposed': 'Distribución propuesta',
      'usable_area': 'Útil',
      'used_area': 'Ocupado',
      'free_area': 'Libre',
      'invalid_dims':
          'Las medidas no son válidas: cada cama debe medir al menos 20 cm de ancho. Reduce los pasillos o aumenta el ancho.',
      'no_crops_yet':
          'Añade cultivos y la app propondrá cuántas plantas caben de cada uno.',
      'plants': 'plantas',
      'unplaced': 'no caben',
      'tap_hint': 'Toca una zona del plano para ver el cultivo.',
      'north': 'N',
      'pick_crops': 'Elige qué quieres plantar',
      'add': 'Añadir',
      'all_added': 'Ya has añadido todos los cultivos del catálogo.',
      'row_label': 'Fila',
      'rows_auto': 'Filas: automático',
      'rows_title': 'Filas de {crop}',
      'rows_hint': 'Marca en qué filas va (1 = norte). Sin marcar, se coloca solo en el espacio libre.',
      'row_n': 'Fila {n}',
      'gap_before': 'Hueco libre antes (cm)',
      'gap_hint': 'Espacio vacío al empezar el cultivo en cada fila.',
      'rows_auto_btn': 'Automático',
      'spacing': 'Marco de plantación',
      'spacing_desc': 'entre plantas × entre líneas',
      'water': 'Riego',
      'water_1': 'Poco',
      'water_2': 'Medio',
      'water_3': 'Mucho',
      'sowing': 'Cuándo sembrar o plantar',
      'harvest': 'Cuándo cosechar',
      'how_to': 'Cómo plantarlo',
      'family': 'Familia',
      'orientative':
          'Fechas y distancias orientativas para clima templado/atlántico. En próximas versiones se ajustarán por zona.',
      'crops_hint': 'Toca un cultivo para ver sus consejos.',
      'remove': 'Quitar',
      'photo_error': 'No se pudo cargar la foto',
      'search': 'Buscar',
      'recommended': 'Recomendado',
      'between_plants': 'Entre plantas',
      'between_rows': 'Entre líneas',
      'restore': 'Restaurar',
      'nav_gardens': 'Mis huertas',
      'nav_season': 'De temporada',
      'nav_calendar': 'Calendario',
      'season_title': 'Cultivos de temporada',
      'sow_now': 'Sembrar o plantar',
      'harvest_now': 'Cosechar',
      'none_this_month': 'Nada este mes.',
      'in_your_garden': 'en tu huerta',
      'season_note':
          'Según el catálogo orientativo para clima templado/atlántico. Más adelante se ajustará por zona.',
      'calendar_title': 'Calendario',
      'calendar_basic':
          'Versión básica: qué hacer cada mes en tus huertas. El calendario semana a semana, los avisos y las tareas de abonado y laboreo llegarán en la fase 2.',
      'calendar_empty':
          'Crea una huerta y añade cultivos para ver aquí qué hacer cada mes.',
      'no_crops_in_garden': 'Sin cultivos todavía',
      'zone': 'Zona climática',
      'zone_hint': 'Ajusta las fechas de siembra y cosecha (aproximado).',
      'dates_for': 'Fechas para',
      'advice_title': 'Avisos y consejos',
      'rot_conflict':
          'El año pasado plantaste {last} ({family}) y este año vuelves a poner {now}. Repetir familia favorece plagas y enfermedades del suelo; prueba con: {next}.',
      'rot_ok': 'Rotación correcta: no repites familias del año pasado.',
      'rot_nohistory':
          'Anota en el Cuaderno lo que siembras o plantas y el año que viene la app te avisará de la rotación.',
      'foe_same_bed':
          '{a} y {b} no se llevan bien y han quedado en la misma cama: separa las zonas o reduce una de ellas.',
      'friends_same_bed': 'Buenas vecinas en la misma cama: {list}.',
      'no_advice': 'Sin avisos por ahora.',
      'tab_journal': 'Cuaderno',
      'journal_add': 'Añadir anotación',
      'journal_empty':
          'Todavía no hay anotaciones. Apunta aquí cuándo siembras, plantas y cosechas.',
      'type_sown': 'Sembrado',
      'type_planted': 'Plantado',
      'type_harvested': 'Cosechado',
      'type_note': 'Nota',
      'date': 'Fecha',
      'note_optional': 'Nota (opcional)',
      'crop': 'Cultivo',
      'choose_crop': 'Elige un cultivo',
      'entry_deleted': 'Anotación eliminada',
      'undo': 'Deshacer',
      'good_neighbors': 'Buenos vecinos',
      'bad_neighbors': 'Malos vecinos',
      'no_data': 'Sin datos',
      'in_catalog_only': 'Del catálogo',
    },
    'eu': {
      'app_name': 'Baratza',
      'welcome': 'Ongi etorri Baratzara',
      'welcome_sub': 'Zure baratzerako laguntza. Zure izena baino ez dugu behar.',
      'your_name': 'Zure izena',
      'name_required': 'Idatzi izen bat',
      'photo': 'Argazkia (aukerakoa)',
      'choose_photo': 'Argazkia aukeratu',
      'continue': 'Jarraitu',
      'save': 'Gorde',
      'cancel': 'Utzi',
      'delete': 'Ezabatu',
      'edit': 'Editatu',
      'profile': 'Profila',
      'language': 'Hizkuntza',
      'my_gardens': 'Nire baratzeak',
      'new_garden': 'Baratze berria',
      'edit_garden': 'Baratzea editatu',
      'no_gardens':
          'Oraindik ez duzu baratzerik.\nSortu lehena beheko botoiarekin.',
      'garden_name': 'Baratzearen izena',
      'country': 'Herrialdea',
      'province': 'Probintzia',
      'town': 'Herria',
      'other': 'Beste bat…',
      'write_town': 'Idatzi herria',
      'write_province': 'Idatzi probintzia edo eskualdea',
      'delete_confirm': 'Baratze hau ezabatu? Ezin da desegin.',
      'tab_info': 'Fitxa',
      'tab_plan': 'Planoa',
      'tab_crops': 'Laboreak',
      'location': 'Kokapena',
      'measures': 'Neurriak',
      'length_m': 'Luzera (m)',
      'width_m': 'Zabalera (m)',
      'paths': 'Pasabideak',
      'path_width_cm': 'Pasabidearen zabalera (cm)',
      'beds': 'ohe',
      'members': 'Kideak',
      'you_admin': 'Zu · administratzailea',
      'share_soon':
          'Baratzea beste pertsonekin partekatzea (esteka bidezko gonbidapena, ikusi bakarrik edo editatu, administratzaile asko) 3. fasean helduko da.',
      'add_crops': 'Laboreak gehitu',
      'propose': 'Banaketa proposatu',
      'proposed': 'Proposatutako banaketa',
      'usable_area': 'Erabilgarria',
      'used_area': 'Okupatua',
      'free_area': 'Librea',
      'invalid_dims':
          'Neurriak ez dira baliozkoak: ohe bakoitzak 20 cm-ko zabalera izan behar du gutxienez. Murriztu pasabideak edo handitu zabalera.',
      'no_crops_yet':
          'Gehitu laboreak eta aplikazioak proposatuko du zenbat landare sartzen diren bakoitzeko.',
      'plants': 'landare',
      'unplaced': 'ez dira sartzen',
      'tap_hint': 'Sakatu planoko eremu bat laborea ikusteko.',
      'north': 'I',
      'pick_crops': 'Aukeratu zer landatu nahi duzun',
      'add': 'Gehitu',
      'all_added': 'Katalogoko labore guztiak gehitu dituzu jada.',
      'row_label': 'Lerroa',
      'rows_auto': 'Lerroak: automatikoa',
      'rows_title': '{crop} laboreko lerroak',
      'rows_hint': 'Markatu zein lerrotan doan (1 = iparraldea). Markatu gabe, leku librean jartzen da.',
      'row_n': '{n}. lerroa',
      'gap_before': 'Hutsune librea aurretik (cm)',
      'gap_hint': 'Laborea lerro bakoitzean hasterakoan uzten den leku hutsa.',
      'rows_auto_btn': 'Automatikoa',
      'spacing': 'Landatze-marko',
      'spacing_desc': 'landareen artean × lerroen artean',
      'water': 'Ureztatzea',
      'water_1': 'Gutxi',
      'water_2': 'Ertaina',
      'water_3': 'Asko',
      'sowing': 'Noiz ereiñ edo landatu',
      'harvest': 'Noiz bildu',
      'how_to': 'Nola landatu',
      'family': 'Familia',
      'orientative':
          'Data eta distantziak orientagarriak dira, klima epel/atlantikoarentzat. Hurrengo bertsioetan eremuaren arabera doituko dira.',
      'crops_hint': 'Sakatu labore bat bere aholkuak ikusteko.',
      'remove': 'Kendu',
      'photo_error': 'Ezin izan da argazkia kargatu',
      'search': 'Bilatu',
      'recommended': 'Gomendatua',
      'between_plants': 'Landareen artean',
      'between_rows': 'Lerroen artean',
      'restore': 'Berrezarri',
      'nav_gardens': 'Nire baratzeak',
      'nav_season': 'Sasoikoak',
      'nav_calendar': 'Egutegia',
      'season_title': 'Sasoiko laboreak',
      'sow_now': 'Ereiñ edo landatu',
      'harvest_now': 'Bildu',
      'none_this_month': 'Ez dago ezer hilabete honetan.',
      'in_your_garden': 'zure baratzean',
      'season_note':
          'Klima epel/atlantikorako katalogo orientagarriaren arabera. Aurrerago eremuaren arabera doituko da.',
      'calendar_title': 'Egutegia',
      'calendar_basic':
          'Oinarrizko bertsioa: zer egin hilabete bakoitzean zure baratzeetan. Astez asteko egutegia, abisuak eta ongarritze- eta lur-lanak 2. fasean helduko dira.',
      'calendar_empty':
          'Sortu baratze bat eta gehitu laboreak hemen hilabete bakoitzean zer egin ikusteko.',
      'no_crops_in_garden': 'Oraindik laborerik ez',
      'zone': 'Eremu klimatikoa',
      'zone_hint': 'Ereite- eta bilketa-datak doitzen ditu (gutxi gorabehera).',
      'dates_for': 'Datak hemengo:',
      'advice_title': 'Abisuak eta aholkuak',
      'rot_conflict':
          'Iaz {last} landatu zenuen ({family}) eta aurten berriro {now} jarri duzu. Familia errepikatzeak lurreko izurriak eta gaixotasunak errazten ditu; saiatu hauekin: {next}.',
      'rot_ok': 'Errotazio zuzena: ez duzu iazko familiarik errepikatzen.',
      'rot_nohistory':
          'Idatzi Koadernoan zer ereiten edo landatzen duzun eta hurrengo urtean aplikazioak errotazioaren berri emango dizu.',
      'foe_same_bed':
          '{a} eta {b} ez dira ondo moldatzen eta ohe berean geratu dira: banatu eremuak edo murriztu bat.',
      'friends_same_bed': 'Ohe berean dauden bizilagun onak: {list}.',
      'no_advice': 'Oraingoz abisurik ez.',
      'tab_journal': 'Koadernoa',
      'journal_add': 'Oharra gehitu',
      'journal_empty':
          'Oraindik ez dago oharrik. Idatzi hemen noiz ereiten, landatzen eta biltzen duzun.',
      'type_sown': 'Ereinda',
      'type_planted': 'Landatuta',
      'type_harvested': 'Bilduta',
      'type_note': 'Oharra',
      'date': 'Data',
      'note_optional': 'Oharra (aukerakoa)',
      'crop': 'Laborea',
      'choose_crop': 'Aukeratu labore bat',
      'entry_deleted': 'Oharra ezabatu da',
      'undo': 'Desegin',
      'good_neighbors': 'Bizilagun onak',
      'bad_neighbors': 'Bizilagun txarrak',
      'no_data': 'Daturik ez',
      'in_catalog_only': 'Katalogokoa',
    },
  };
}
