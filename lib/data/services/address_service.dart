// Senda — Service: CRUD de public.addresses (Supabase). RLS limita al dueño.
import 'package:supabase_flutter/supabase_flutter.dart';

class AddressService {
  final SupabaseClient _client;
  AddressService(this._client);

  Future<List<Map<String, dynamic>>> list(String userId) async {
    final rows = await _client
        .from('addresses')
        .select()
        .eq('user_id', userId)
        .order('is_default', ascending: false)
        .order('created_at', ascending: false);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> create({
    required String userId,
    required String label,
    required String reference,
    double? lat,
    double? lng,
    bool isDefault = false,
  }) async {
    return await _client
        .from('addresses')
        .insert({
          'user_id': userId,
          'label': label,
          'reference': reference,
          'lat': lat,
          'lng': lng,
          'is_default': isDefault,
        })
        .select()
        .single();
  }

  Future<void> delete(String id) =>
      _client.from('addresses').delete().eq('id', id);

  /// Marca una dirección como predeterminada (función atómica en la base).
  Future<void> setDefault(String id) =>
      _client.rpc('set_default_address', params: {'addr_id': id});
}
