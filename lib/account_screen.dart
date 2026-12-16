import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_repository.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({
    required this.repository,
    super.key,
  });

  final AuthRepository repository;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String _friendlyAuthError(Object error) {
    final code =
        error is FirebaseAuthException ? error.code : null;
    return switch (code) {
      'invalid-email' => 'El correo electrónico no es válido.',
      'invalid-credential' => 'Correo o contraseña incorrectos.',
      'email-already-in-use' => 'Este correo ya está registrado.',
      'weak-password' => 'La contraseña debe ser más segura.',
      'too-many-requests' => 'Demasiados intentos. Espera antes de volver a probar.',
      'network-request-failed' => 'No hay conexión con el servicio de autenticación.',
      'requires-recent-login' => 'Inicia sesión de nuevo antes de eliminar la cuenta.',
      'not-configured' =>
        'Firebase no está configurado. Añade la configuración de tu proyecto.',
      _ => 'No se pudo completar la operación.',
    };
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final account = _register
          ? await widget.repository.register(_email.text, _password.text)
          : await widget.repository.signIn(_email.text, _password.text);
      setState(() {
        _message = 'Sesión iniciada como ${account.email ?? account.uid}.';
      });
    } catch (error) {
      setState(() => _message = _friendlyAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await widget.repository.sendPasswordReset(_email.text);
      setState(() => _message = 'Se envió un correo para restablecer la contraseña.');
    } catch (error) {
      setState(() => _message = _friendlyAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    try {
      await widget.repository.signOut();
      setState(() => _message = 'Sesión cerrada.');
    } catch (error) {
      setState(() => _message = _friendlyAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.repository.currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cuenta',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 18),
              if (!widget.repository.isConfigured)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF24201B),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Firebase no está configurado en esta compilación. '
                    'Añade google-services.json para Android y FirebaseOptions '
                    'para Windows antes de iniciar cuentas reales.',
                    style: TextStyle(color: Color(0xFFFFD7AC)),
                  ),
                )
              else if (account != null) ...[
                Text('Sesión activa', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(account.email ?? account.uid),
                const SizedBox(height: 18),
                FilledButton.tonal(
                  key: const Key('sign-out'),
                  onPressed: _busy ? null : _signOut,
                  child: const Text('Cerrar sesión'),
                ),
              ] else ...[
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Iniciar sesión')),
                    ButtonSegment(value: true, label: Text('Crear cuenta')),
                  ],
                  selected: {_register},
                  onSelectionChanged: _busy
                      ? null
                      : (value) => setState(() => _register = value.first),
                ),
                const SizedBox(height: 18),
                TextField(
                  key: const Key('account-email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  key: const Key('account-password'),
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('account-submit'),
                    onPressed: _busy ? null : _submit,
                    child: Text(_register ? 'Crear cuenta' : 'Iniciar sesión'),
                  ),
                ),
                if (!_register) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _busy ? null : _resetPassword,
                    child: const Text('Restablecer contraseña'),
                  ),
                ],
              ],
              if (_message != null) ...[
                const SizedBox(height: 16),
                Text(_message!, style: const TextStyle(color: Color(0xFFFFD7AC))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
