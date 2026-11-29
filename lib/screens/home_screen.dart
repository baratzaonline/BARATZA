import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'garden_form_screen.dart';
import 'garden_screen.dart';
import 'profile_screen.dart';
import 'season_calendar_tabs.dart';

/// Pantalla principal con barra inferior: Mis huertas · De temporada · Calendario.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final photo = state.profile?.photoPath;
    final hasPhoto = photo != null && File(photo).existsSync();
    final initial = (state.profile?.name.isNotEmpty ?? false)
        ? state.profile!.name.substring(0, 1).toUpperCase()
        : '?';

    final titles = [
      S.t('my_gardens'),
      S.t('season_title'),
      S.t('calendar_title'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundImage: hasPhoto ? FileImage(File(photo)) : null,
                child: hasPhoto ? null : Text(initial),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          _GardensTab(),
          SeasonalTab(),
          CalendarTab(),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(S.t('new_garden')),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GardenFormScreen()),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.yard_outlined),
            selectedIcon: const Icon(Icons.yard),
            label: S.t('nav_gardens'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.eco_outlined),
            selectedIcon: const Icon(Icons.eco),
            label: S.t('nav_season'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: S.t('nav_calendar'),
          ),
        ],
      ),
    );
  }
}

class _GardensTab extends StatelessWidget {
  const _GardensTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    if (state.gardens.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            S.t('no_gardens'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: state.gardens.length,
      itemBuilder: (context, i) {
        final g = state.gardens[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.yard_outlined),
            title: Text(g.name),
            subtitle: Text(
                '${g.locationText}\n${g.lengthM} × ${g.widthM} m · ${g.items.length} ${S.t('tab_crops').toLowerCase()}'),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => GardenScreen(gardenId: g.id)),
            ),
          ),
        );
      },
    );
  }
}
