// Senda — Service: acceso crudo a la tabla public.profiles (Supabase).
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _client;
  ProfileService(this._client);

  /// Trae la fila del profile (null si todavía no existe). RLS la limita al dueño.
  Future<Map<String, dynamic>?> fetch(String id) =>
      _client.from('profiles').select().eq('id', id).maybeSingle();

  Future<void> update(
    String id, {
    required String fullName,
    required String cedula,
    required String phone,
  }) =>
      _client.from('profiles').update({
        'full_name': fullName,
        'cedula': cedula,
        'phone': phone,
      }).eq('id', id);
}
