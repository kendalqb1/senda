// Senda — Providers de autenticación (capa de presentación / viewmodel).
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/repositories/auth_repository.dart';
import 'package:senda/data/services/auth_service.dart';
import 'package:senda/domain/models/app_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabaseClientProvider =
    Provider<SupabaseClient>((ref) => Supabase.instance.client);

final authServiceProvider =
    Provider<AuthService>((ref) => AuthService(ref.watch(_supabaseClientProvider)));

final authRepositoryProvider = Provider<AuthRepository>(
    (ref) => AuthRepository(ref.watch(authServiceProvider)));

/// Estado de sesión: null = sin login, AppUser = logueado.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Controlador de acciones (login/registro) con loading + error.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<bool> signIn(String email, String password) async {
    state = const AsyncLoading();
    try {
      await _repo.signIn(email: email, password: password);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(_friendly(e), st);
      return false;
    }
  }

  /// Devuelve el resultado: ok + si requiere confirmar correo.
  Future<({bool ok, bool needsConfirm})> signUp({
    required String name,
    required String cedula,
    required String phone,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      final res = await _repo.signUp(
          name: name,
          cedula: cedula,
          phone: phone,
          email: email,
          password: password);
      state = const AsyncData(null);
      return (ok: true, needsConfirm: !res.signedIn);
    } catch (e, st) {
      state = AsyncError(_friendly(e), st);
      return (ok: false, needsConfirm: false);
    }
  }

  Future<void> signOut() => _repo.signOut();

  /// Traduce errores de Supabase a mensajes claros en español.
  String _friendly(Object e) {
    if (e is AuthException) {
      final m = e.message.toLowerCase();
      if (m.contains('invalid login')) return 'Correo o contraseña incorrectos';
      if (m.contains('already registered') || m.contains('already exists')) {
        return 'Ese correo ya está registrado';
      }
      if (m.contains('password')) {
        return 'La contraseña no cumple los requisitos';
      }
      return e.message;
    }
    return 'Algo salió mal. Revisá tu conexión e intentá de nuevo.';
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
