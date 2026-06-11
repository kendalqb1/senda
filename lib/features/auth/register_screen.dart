// Senda — Registro: nombre, cédula, correo, contraseña, repetir contraseña.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:senda/features/auth/auth_widgets.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/senda_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _cedula = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _cedula.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final res = await ref.read(authControllerProvider.notifier).signUp(
          name: _name.text.trim(),
          cedula: _cedula.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
    if (!mounted) return;
    if (res.ok && res.needsConfirm) {
      // Email confirmation activado en Supabase.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Te enviamos un correo para confirmar tu cuenta'),
        duration: Duration(seconds: 4),
      ));
      Navigator.of(context).pop();
    } else if (res.ok) {
      // Sesión activa → volvemos a la raíz; AuthGate muestra Home.
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
    // Si falló, el listener muestra el error.
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final loading = ref.watch(authControllerProvider).isLoading;

    ref.listen(authControllerProvider, (_, next) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('${next.error}')));
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              Space.s6, Space.s2, Space.s6, Space.s8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Creá tu cuenta Senda',
                    style: AppType.h2.copyWith(color: p.textPrimary)),
                const SizedBox(height: 4),
                Text('Es rápido — empezá a pedir en minutos',
                    style: AppType.body.copyWith(color: p.textSecondary)),
                const SizedBox(height: Space.s6),
                AuthTextField(
                  controller: _name,
                  label: 'Nombre completo',
                  hint: 'Juan Soto',
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Ingresá tu nombre'
                      : null,
                ),
                AuthTextField(
                  controller: _cedula,
                  label: 'Cédula',
                  hint: '1 2345 6789',
                  icon: Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final digits =
                        (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                    if (digits.length < 9) return 'Cédula inválida (9 dígitos)';
                    return null;
                  },
                ),
                AuthTextField(
                  controller: _phone,
                  label: 'Teléfono',
                  hint: '8888 8888',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) {
                    final digits =
                        (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                    if (digits.length < 8) return 'Teléfono inválido (8 dígitos)';
                    return null;
                  },
                ),
                AuthTextField(
                  controller: _email,
                  label: 'Correo',
                  hint: 'vos@correo.com',
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      (v == null || !v.contains('@') || !v.contains('.'))
                          ? 'Ingresá un correo válido'
                          : null,
                ),
                AuthTextField(
                  controller: _password,
                  label: 'Contraseña',
                  hint: 'Mínimo 6 caracteres',
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Mínimo 6 caracteres'
                      : null,
                ),
                AuthTextField(
                  controller: _confirm,
                  label: 'Repetir contraseña',
                  hint: 'Repetí tu contraseña',
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      (v != _password.text) ? 'Las contraseñas no coinciden' : null,
                ),
                const SizedBox(height: Space.s2),
                SendaButton('Crear cuenta', loading: loading, onPressed: _submit),
                const SizedBox(height: Space.s4),
                Text(
                  'Al crear tu cuenta aceptás los términos y la política de privacidad de Senda.',
                  textAlign: TextAlign.center,
                  style: AppType.caption.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
