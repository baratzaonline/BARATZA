import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/strings.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.load();
  runApp(AppScope(state: state, child: const BaratzaApp()));
}

class BaratzaApp extends StatelessWidget {
  const BaratzaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    return MaterialApp(
      title: 'Baratza',
      debugShowCheckedModeBanner: false,
      locale: Locale(state.lang),
      supportedLocales: const [Locale('es'), Locale('eu')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      ),
      home: const _Gate(),
    );
  }
}

/// Primer arranque: pide el perfil; después, lista de huertas.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    return state.profile == null
        ? const ProfileScreen(firstRun: true)
        : const HomeScreen();
  }
}
