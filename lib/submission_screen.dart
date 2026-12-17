import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'submission_service.dart';

class SubmissionScreen extends StatefulWidget {
  const SubmissionScreen({
    required this.service,
    super.key,
  });

  final SubmissionService service;

  @override
  State<SubmissionScreen> createState() => _SubmissionScreenState();
}

class _SubmissionScreenState extends State<SubmissionScreen> {
  bool _uploading = false;
  double _progress = 0;
  String? _message;

  Future<void> _pickAndSubmit() async {
    setState(() {
      _message = null;
      _progress = 0;
    });
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['apk'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;

    setState(() {
      _uploading = true;
      _progress = 0.05;
    });
    try {
      await widget.service.submitApk(
        fileName: file.name,
        bytes: file.bytes!,
      );
      if (!mounted) return;
      setState(() {
        _progress = 1;
        _message =
            'APK enviado. La revisión, el análisis de malware y la validación de integridad deben completarse antes de publicar.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = error is FormatException
            ? error.message
            : 'No se pudo enviar el APK. Verifica tu sesión y conexión.';
      });
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enviar APK',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'El archivo se almacena como envío privado. No se considera seguro ni publicado hasta una revisión autorizada.',
                style: TextStyle(color: Colors.white54, height: 1.4),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const Key('pick-apk'),
                onPressed: _uploading ? null : _pickAndSubmit,
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(_uploading ? 'Enviando...' : 'Seleccionar APK'),
              ),
              if (_uploading || _progress == 1) ...[
                const SizedBox(height: 14),
                LinearProgressIndicator(value: _uploading ? null : _progress),
              ],
              if (_message != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF24201B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _message!,
                    style: const TextStyle(color: Color(0xFFFFD7AC)),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              Text(
                'Mis envíos',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<ApkSubmission>>(
                stream: widget.service.submissions(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text(
                      'No se pudo consultar el estado de revisión.',
                      style: TextStyle(color: Colors.white54),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const LinearProgressIndicator();
                  }
                  if (snapshot.data!.isEmpty) {
                    return const Text(
                      'Todavía no has enviado APK.',
                      style: TextStyle(color: Colors.white54),
                    );
                  }
                  return Column(
                    children: [
                      for (final submission in snapshot.data!)
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.android_rounded),
                            title: Text(submission.fileName),
                            subtitle: Text(_statusLabel(submission.status)),
                            trailing: Text(_sizeLabel(submission.sizeBytes)),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _statusLabel(SubmissionStatus status) {
    return switch (status) {
      SubmissionStatus.pendingReview => 'Pendiente de revisión',
      SubmissionStatus.inReview => 'En revisión',
      SubmissionStatus.rejected => 'No aprobada',
      SubmissionStatus.approved => 'Aprobada',
    };
  }

  static String _sizeLabel(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
