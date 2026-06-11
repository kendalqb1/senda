// Senda — Service: catálogo (lectura pública desde Supabase).
import 'package:supabase_flutter/supabase_flutter.dart';

class CatalogService {
  final SupabaseClient _client;
  CatalogService(this._client);

  Future<List<Map<String, dynamic>>> categories() async {
    final rows =
        await _client.from('categories').select().order('sort_order');
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> restaurants() async {
    final rows = await _client
        .from('restaurants')
        .select()
        .order('is_open', ascending: false) // abiertos primero, cerrados al final
        .order('sort_order');
    return (rows as List).cast<Map<String, dynamic>>();
  }

  /// Restaurante con su menú completo (secciones → productos → opciones → choices).
  Future<Map<String, dynamic>?> restaurant(String id) {
    return _client
        .from('restaurants')
        .select(
            '*, menu_sections(*, products(*, product_options(*, option_choices(*))))')
        .eq('id', id)
        .maybeSingle();
  }
}
