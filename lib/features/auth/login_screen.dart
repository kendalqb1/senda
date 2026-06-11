// Senda — Login con correo y contraseña.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:senda/features/auth/auth_widgets.dart';
import 'package:senda/features/auth/register_screen.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/senda_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(authControllerProvider.notifier)
        .signIn(_email.text.trim(), _password.text);
    // Si tiene éxito, AuthGate cambia a Home automáticamente.
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final state = ref.watch(authControllerProvider);
    final loading = state.isLoading;

    // Muestra error como snackbar.
    ref.listen(authControllerProvider, (_, next) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('${next.error}')));
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.s6),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Marca
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: SendaColors.forest700, borderRadius: Radii.brXxl),
                    child: const Icon(Icons.eco_rounded,
                        size: 40, color: SendaColors.paper0),
                  ),
                  const SizedBox(height: Space.s5),
                  Text('Bienvenido de vuelta',
                      textAlign: TextAlign.center,
                      style: AppType.h1.copyWith(color: p.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Ingresá para pedir sabor de altura',
                      textAlign: TextAlign.center,
                      style: AppType.body.copyWith(color: p.textSecondary)),
                  const SizedBox(height: Space.s8),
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
                    hint: 'Tu contraseña',
                    icon: Icons.lock_outline_rounded,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Ingresá tu contraseña'
                        : null,
                  ),
                  const SizedBox(height: Space.s2),
                  SendaButton('Ingresar', loading: loading, onPressed: _submit),
                  const SizedBox(height: Space.s4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('¿No tenés cuenta?',
                          style:
                              AppType.body.copyWith(color: p.textSecondary)),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: loading
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const RegisterScreen())),
                        child: Text('Crear cuenta',
                            style: AppType.label.copyWith(color: p.primary)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
