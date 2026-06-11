// Senda — Estado de favoritos: Set de restaurant_id del usuario, con toggle optimista.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/repositories/favorite_repository.dart';
import 'package:senda/data/services/favorite_service.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabaseClientProvider =
    Provider<SupabaseClient>((ref) => Supabase.instance.client);

final favoriteServiceProvider = Provider<FavoriteService>(
    (ref) => FavoriteService(ref.watch(_supabaseClientProvider)));

final favoriteRepositoryProvider = Provider<FavoriteRepository>(
    (ref) => FavoriteRepository(ref.watch(favoriteServiceProvider)));

class FavoritesController extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    // Solo reacciona al cambio de usuario (id), no a cada refresh de token.
    final userId =
        ref.watch(authStateProvider.select((a) => a.asData?.value?.id));
    if (userId != null) _load(userId);
    return {};
  }

  Future<void> _load(String userId) async {
    try {
      final ids = await ref.read(favoriteRepositoryProvider).list(userId);
      state = ids.toSet();
    } catch (_) {
      // Si falla, dejamos el set vacío; se puede reintentar.
    }
  }

  bool isFavorite(String restaurantId) => state.contains(restaurantId);

  Future<void> toggle(String restaurantId) async {
    final userId = ref.read(authStateProvider).asData?.value?.id;
    if (userId == null) return;
    final repo = ref.read(favoriteRepositoryProvider);
    final had = state.contains(restaurantId);

    // Update optimista (el corazón cambia al instante).
    state = had
        ? (state.toSet()..remove(restaurantId))
        : (state.toSet()..add(restaurantId));

    try {
      if (had) {
        await repo.remove(userId, restaurantId);
      } else {
        await repo.add(userId, restaurantId);
      }
    } catch (_) {
      // Revertir si la base falla.
      state = had
          ? (state.toSet()..add(restaurantId))
          : (state.toSet()..remove(restaurantId));
    }
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesController, Set<String>>(FavoritesController.new);
