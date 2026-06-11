// Senda — Providers del catálogo con caché local (cache-first).
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/prefs.dart';
import 'package:senda/data/models.dart';
import 'package:senda/data/repositories/catalog_repository.dart';
import 'package:senda/data/services/catalog_cache.dart';
import 'package:senda/data/services/catalog_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabaseClientProvider =
    Provider<SupabaseClient>((ref) => Supabase.instance.client);

final catalogServiceProvider = Provider<CatalogService>(
    (ref) => CatalogService(ref.watch(_supabaseClientProvider)));

final catalogCacheProvider = Provider<CatalogCache>(
    (ref) => CatalogCache(ref.watch(sharedPreferencesProvider)));

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) =>
    CatalogRepository(
        ref.watch(catalogServiceProvider), ref.watch(catalogCacheProvider)));

/// Categorías: muestra el caché al instante y refresca si está viejo.
class CategoriesNotifier extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() async {
    final repo = ref.watch(catalogRepositoryProvider);
    final cached = repo.cachedCategories();
    if (cached != null) {
      if (repo.categoriesStale()) _bgRefresh();
      return cached;
    }
    return repo.fetchCategories();
  }

  Future<void> _bgRefresh() async {
    try {
      state = AsyncData(await ref.read(catalogRepositoryProvider).fetchCategories());
    } catch (_) {/* nos quedamos con el caché */}
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
        () => ref.read(catalogRepositoryProvider).fetchCategories());
  }
}

final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<Category>>(
        CategoriesNotifier.new);

/// Restaurantes (lista): igual, cache-first.
class RestaurantsNotifier extends AsyncNotifier<List<Restaurant>> {
  @override
  Future<List<Restaurant>> build() async {
    final repo = ref.watch(catalogRepositoryProvider);
    final cached = repo.cachedRestaurants();
    if (cached != null) {
      if (repo.restaurantsStale()) _bgRefresh();
      return cached;
    }
    return repo.fetchRestaurants();
  }

  Future<void> _bgRefresh() async {
    try {
      state =
          AsyncData(await ref.read(catalogRepositoryProvider).fetchRestaurants());
    } catch (_) {/* nos quedamos con el caché */}
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
        () => ref.read(catalogRepositoryProvider).fetchRestaurants());
  }
}

final restaurantsProvider =
    AsyncNotifierProvider<RestaurantsNotifier, List<Restaurant>>(
        RestaurantsNotifier.new);

/// Detalle con menú: cache-first (si hay caché lo devuelve sin pedir red).
final restaurantDetailProvider =
    FutureProvider.family<Restaurant?, String>((ref, id) async {
  final repo = ref.watch(catalogRepositoryProvider);
  final cached = repo.cachedRestaurant(id);
  if (cached != null) return cached;
  return repo.fetchRestaurant(id);
});
