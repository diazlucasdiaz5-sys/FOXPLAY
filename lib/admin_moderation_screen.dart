import 'package:flutter/material.dart';

import 'admin_moderation_service.dart';

class AdminModerationScreen extends StatefulWidget {
  const AdminModerationScreen({
    required this.service,
    super.key,
  });

  final AdminModerationService service;

  @override
  State<AdminModerationScreen> createState() => _AdminModerationScreenState();
}

class _AdminModerationScreenState extends State<AdminModerationScreen> {
  bool _loading = true;
  bool _working = false;
  String? _error;
  List<ModerationSubmission> _submissions = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final submissions = await widget.service.listSubmissions();
      if (!mounted) return;
      setState(() {
        _submissions = submissions;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'No tienes permiso para moderar o el backend no está desplegado.';
        _loading = false;
      });
    }
  }

  Future<void> _review(ModerationSubmission submission, bool approved) async {
    setState(() => _working = true);
    try {
      await widget.service.reviewSubmission(
        submissionId: submission.id,
        approved: approved,
      );
      await _load();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'La decisión no se pudo guardar. La integridad y el análisis de malware deben estar aprobados.';
        _working = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Moderación administrativa',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Actualizar',
                    onPressed: _loading ? null : _load,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF24201B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFFFD7AC)),
                  ),
                ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: LinearProgressIndicator(),
                )
              else if (_submissions.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Text(
                    'No hay envíos pendientes.',
                    style: TextStyle(color: Colors.white54),
                  ),
                )
              else
                for (final submission in _submissions)
                  Card(
                    margin: const EdgeInsets.only(top: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            submission.fileName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Estado: ${submission.status}\n'
                            'Integridad: ${submission.integrityStatus}\n'
                            'Malware: ${submission.malwareStatus}',
                            style: const TextStyle(
                              color: Colors.white54,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton(
                                onPressed: _working
                                    ? null
                                    : () => _review(submission, false),
                                child: const Text('Rechazar'),
                              ),
                              FilledButton(
                                onPressed: _working
                                    ? null
                                    : () => _review(submission, true),
                                child: const Text('Aprobar'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
