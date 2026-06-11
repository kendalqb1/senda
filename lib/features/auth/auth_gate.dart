// Senda — Decide qué mostrar según la sesión: Login o la app (HomeShell).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/supabase_config.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:senda/features/auth/login_screen.dart';
import 'package:senda/features/shell/home_shell.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!SupabaseConfig.isConfigured) return const _NotConfigured();

    final authState = ref.watch(authStateProvider);
    return authState.when(
      data: (user) => user == null ? const LoginScreen() : const HomeShell(),
      loading: () => const _Loading(),
      error: (_, __) => const LoginScreen(),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

/// Pantalla guía cuando todavía no se pegaron las credenciales de Supabase.
class _NotConfigured extends StatelessWidget {
  const _NotConfigured();
  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.s6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 48, color: SendaColors.moss500),
              const SizedBox(height: Space.s4),
              Text('Falta conectar Supabase',
                  style: AppType.h2.copyWith(color: p.textPrimary)),
              const SizedBox(height: Space.s3),
              Text(
                'Pegá tu Project URL y la anon key en\nlib/core/supabase_config.dart\n\n'
                '1. supabase.com → creá un proyecto\n'
                '2. Project Settings → API\n'
                '3. Authentication → Providers → Email:\n'
                '   desactivá "Confirm email" para probar rápido',
                style: AppType.bodyL.copyWith(color: p.textSecondary, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
