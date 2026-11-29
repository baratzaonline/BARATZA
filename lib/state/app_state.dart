import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Estado de la app: perfil, huertas e idioma. Todo se guarda en el móvil.
class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  final SharedPreferences _prefs;
  Profile? profile;
  List<Garden> gardens = [];
  String lang = 'es';

  static Future<AppState> load() async {
    final p = await SharedPreferences.getInstance();
    final s = AppState._(p);
    s.lang = p.getString('lang') ??
        (PlatformDispatcher.instance.locale.languageCode == 'eu' ? 'eu' : 'es');
    final pj = p.getString('profile');
    if (pj != null) {
      s.profile = Profile.fromJson(jsonDecode(pj) as Map<String, dynamic>);
    }
    final gj = p.getString('gardens');
    if (gj != null) {
      s.gardens = (jsonDecode(gj) as List)
          .map((e) => Garden.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return s;
  }

  Garden? gardenById(String id) {
    for (final g in gardens) {
      if (g.id == id) return g;
    }
    return null;
  }

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> setLang(String l) async {
    lang = l;
    await _prefs.setString('lang', l);
    notifyListeners();
  }

  Future<void> saveProfile(Profile p) async {
    profile = p;
    await _prefs.setString('profile', jsonEncode(p.toJson()));
    notifyListeners();
  }

  Future<void> saveGarden(Garden g) async {
    final i = gardens.indexWhere((x) => x.id == g.id);
    if (i >= 0) {
      gardens[i] = g;
    } else {
      gardens.add(g);
    }
    await _persistGardens();
    notifyListeners();
  }

  Future<void> deleteGarden(String id) async {
    gardens.removeWhere((g) => g.id == id);
    await _persistGardens();
    notifyListeners();
  }

  Future<void> _persistGardens() => _prefs.setString(
      'gardens', jsonEncode(gardens.map((g) => g.toJson()).toList()));
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({Key? key, required AppState state, required Widget child})
      : super(key: key, notifier: state, child: child);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    return scope!.notifier!;
  }
}
