import 'package:flutter/material.dart';

import 'settings_repository.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.repository,
    required this.onPreferencesChanged,
    super.key,
  });

  final SettingsRepository repository;
  final ValueChanged<FoxplayPreferences> onPreferencesChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  FoxplayPreferences _preferences = const FoxplayPreferences();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await widget.repository.load();
    if (!mounted) return;
    setState(() {
      _preferences = preferences;
      _nameController.text = preferences.profileName;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final preferences = FoxplayPreferences(
      profileName: name.isEmpty ? 'Jugador' : name,
      platform: _preferences.platform,
    );
    await widget.repository.save(preferences);
    if (!mounted) return;
    setState(() => _preferences = preferences);
    widget.onPreferencesChanged(preferences);
  }

  Future<void> _changePlatform(String platform) async {
    final preferences = FoxplayPreferences(
      profileName: _preferences.profileName,
      platform: platform,
    );
    await widget.repository.save(preferences);
    if (!mounted) return;
    setState(() => _preferences = preferences);
    widget.onPreferencesChanged(preferences);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configuración',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Preferencias locales. No inicia sesión ni reemplaza una cuenta real.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 24),
              _SettingsSection(
                title: 'Perfil local',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      key: const Key('profile-name'),
                      controller: _nameController,
                      maxLength: 30,
                      decoration: const InputDecoration(
                        labelText: 'Nombre visible',
                        hintText: 'Jugador',
                      ),
                      onSubmitted: (_) => _save(),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        key: const Key('save-profile'),
                        onPressed: _save,
                        child: const Text('Guardar'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SettingsSection(
                title: 'Plataforma preferida',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filtra el catálogo por Android, PC o ambas opciones.',
                      style: TextStyle(color: Colors.white54),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final platform in const ['Todos', 'Android', 'PC'])
                          ChoiceChip(
                            label: Text(platform),
                            selected: _preferences.platform == platform,
                            onSelected: (_) => _changePlatform(platform),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF171719),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
