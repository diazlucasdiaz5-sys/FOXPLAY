import 'package:flutter/material.dart';

import 'studio_repository.dart';

class StudioScreen extends StatefulWidget {
  const StudioScreen({
    required this.repository,
    super.key,
  });

  final StudioRepository repository;

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  final _title = TextEditingController();
  final _developer = TextEditingController();
  final _description = TextEditingController();
  final _genre = TextEditingController();
  String _platform = 'Android';
  bool _loaded = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final draft = await widget.repository.load();
    if (!mounted) return;
    setState(() {
      _title.text = draft.title;
      _developer.text = draft.developer;
      _description.text = draft.description;
      _genre.text = draft.genre;
      _platform = draft.platform;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _developer.dispose();
    _description.dispose();
    _genre.dispose();
    super.dispose();
  }

  GameDraft get _draft => GameDraft(
        title: _title.text,
        developer: _developer.text,
        description: _description.text,
        genre: _genre.text,
        platform: _platform,
      );

  Future<void> _saveDraft() async {
    await widget.repository.save(_draft);
    if (!mounted) return;
    setState(() => _message = 'Borrador guardado en este dispositivo.');
  }

  Future<void> _clearDraft() async {
    await widget.repository.clear();
    if (!mounted) return;
    setState(() {
      _title.clear();
      _developer.clear();
      _description.clear();
      _genre.clear();
      _platform = 'Android';
      _message = 'Borrador eliminado.';
    });
  }

  Future<void> _validateDraft() async {
    final error = _draft.validationError;
    if (error.isEmpty) {
      await _saveDraft();
      if (!mounted) return;
      setState(() {
        _message =
            'Datos válidos. El envío a revisión requiere una publicación y almacenamiento seguros.';
      });
      return;
    }
    setState(() => _message = error);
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
                'FOXPLAY STUDIO',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Crea y guarda localmente un borrador de publicación.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 24),
              TextField(
                key: const Key('studio-title'),
                controller: _title,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nombre del juego',
                  hintText: 'Mínimo 3 caracteres',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('studio-developer'),
                controller: _developer,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Desarrollador',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('studio-genre'),
                controller: _genre,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Género',
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: const Key('studio-platform'),
                initialValue: _platform,
                decoration: const InputDecoration(labelText: 'Plataforma'),
                items: const [
                  DropdownMenuItem(value: 'Android', child: Text('Android')),
                  DropdownMenuItem(value: 'PC', child: Text('PC')),
                  DropdownMenuItem(value: 'Android · PC', child: Text('Android · PC')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _platform = value);
                },
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('studio-description'),
                controller: _description,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  alignLabelWithHint: true,
                  hintText: 'Mínimo 20 caracteres',
                ),
              ),
              if (_message != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF24201B),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _message!,
                    style: const TextStyle(color: Color(0xFFFFD7AC)),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton(
                    key: const Key('clear-studio-draft'),
                    onPressed: _clearDraft,
                    child: const Text('Eliminar borrador'),
                  ),
                  OutlinedButton(
                    key: const Key('save-studio-draft'),
                    onPressed: _saveDraft,
                    child: const Text('Guardar borrador'),
                  ),
                  FilledButton(
                    key: const Key('validate-studio-draft'),
                    onPressed: _validateDraft,
                    child: const Text('Validar para revisión'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
