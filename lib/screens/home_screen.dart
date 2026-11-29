import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'garden_form_screen.dart';
import 'garden_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final photo = state.profile?.photoPath;
    final hasPhoto = photo != null && File(photo).existsSync();
    final initial = (state.profile?.name.isNotEmpty ?? false)
        ? state.profile!.name.substring(0, 1).toUpperCase()
        : '?';

    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('my_gardens')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundImage: hasPhoto ? FileImage(File(photo!)) : null,
                child: hasPhoto ? null : Text(initial),
              ),
            ),
          ),
        ],
      ),
      body: state.gardens.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  S.t('no_gardens'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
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
                      MaterialPageRoute(
                          builder: (_) => GardenScreen(gardenId: g.id)),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(S.t('new_garden')),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const GardenFormScreen()),
        ),
      ),
    );
  }
}
