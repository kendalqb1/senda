// Senda — Service: favoritos en Supabase (RLS limita al dueño).
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteService {
  final SupabaseClient _client;
  FavoriteService(this._client);

  Future<List<String>> list(String userId) async {
    final rows = await _client
        .from('favorites')
        .select('restaurant_id')
        .eq('user_id', userId);
    return (rows as List)
        .map((r) => (r as Map)['restaurant_id'] as String)
        .toList();
  }

  Future<void> add(String userId, String restaurantId) =>
      _client.from('favorites').insert({
        'user_id': userId,
        'restaurant_id': restaurantId,
      });

  Future<void> remove(String userId, String restaurantId) => _client
      .from('favorites')
      .delete()
      .eq('user_id', userId)
      .eq('restaurant_id', restaurantId);
}
