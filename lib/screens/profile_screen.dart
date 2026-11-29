import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.firstRun = false});

  final bool firstRun;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _photoPath;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      final profile = AppScope.of(context).profile;
      _name.text = profile?.name ?? '';
      _photoPath = profile?.photoPath;
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 80,
      );
      if (picked == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final dest = p.join(
          dir.path, 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await File(picked.path).copy(dest);
      if (mounted) setState(() => _photoPath = dest);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('photo_error'))));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final state = AppScope.of(context);
    await state.saveProfile(
        Profile(name: _name.text.trim(), photoPath: _photoPath));
    if (!widget.firstRun && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    S.lang = state.lang;
    final hasPhoto = _photoPath != null && File(_photoPath!).existsSync();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.firstRun ? S.t('welcome') : S.t('profile')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (widget.firstRun) ...[
              Text(S.t('welcome_sub'),
                  style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 24),
            ],
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: CircleAvatar(
                  radius: 56,
                  backgroundImage: hasPhoto ? FileImage(File(_photoPath!)) : null,
                  child: hasPhoto
                      ? null
                      : const Icon(Icons.add_a_photo_outlined, size: 36),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _pickPhoto,
                child: Text(S.t('choose_photo')),
              ),
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: S.t('your_name'),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? S.t('name_required') : null,
              ),
            ),
            const SizedBox(height: 24),
            Text(S.t('language'), style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'es', label: Text('Castellano')),
                ButtonSegment(value: 'eu', label: Text('Euskara')),
              ],
              selected: {state.lang},
              onSelectionChanged: (s) => state.setLang(s.first),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _save,
              child: Text(widget.firstRun ? S.t('continue') : S.t('save')),
            ),
          ],
        ),
      ),
    );
  }
}
