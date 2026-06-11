// Senda — Service: envuelve la API de autenticación de Supabase (sin lógica de dominio).
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client;
  AuthService(this._client);

  User? get currentUser => _client.auth.currentUser;

  /// Stream de cambios de sesión (incluye la sesión inicial al suscribirse).
  Stream<AuthState> authStateChanges() => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) =>
      _client.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> data,
  }) =>
      _client.auth.signUp(email: email, password: password, data: data);

  Future<void> signOut() => _client.auth.signOut();
}
