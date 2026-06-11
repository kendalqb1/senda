// Senda — Repository del catálogo: red + caché local, devuelve modelos de dominio.
import 'package:flutter/material.dart';
import 'package:senda/data/models.dart';
import 'package:senda/data/services/catalog_cache.dart';
import 'package:senda/data/services/catalog_service.dart';
import 'package:senda/domain/models/order.dart' show paymentFromDb;

const _kCategories = 'cache_categories';
const _kRestaurants = 'cache_restaurants';
String _kRestaurant(String id) => 'cache_restaurant_$id';

// PostgREST devuelve numeric/decimal como String → parseo tolerante.
double _d(dynamic v) =>
    v == null ? 0 : (v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0);
int _i(dynamic v) =>
    v == null ? 0 : (v is num ? v.toInt() : int.tryParse(v.toString()) ?? 0);
int _order(Map<String, dynamic> m) => _i(m['sort_order']);

IconData _icon(String? key) => switch (key) {
      'coffee' => Icons.coffee_rounded,
      'rice_bowl' => Icons.rice_bowl_rounded,
      'pizza' => Icons.local_pizza_rounded,
      'lunch' => Icons.lunch_dining_rounded,
      'cake' => Icons.cake_rounded,
      'eco' => Icons.eco_rounded,
      'egg' => Icons.egg_alt_rounded,
      _ => Icons.restaurant_rounded,
    };

class CatalogRepository {
  final CatalogService _service;
  final CatalogCache _cache;
  CatalogRepository(this._service, this._cache);

  // --- Categorías -----------------------------------------------------------
  List<Category>? cachedCategories() =>
      _cache.readList(_kCategories)?.rows.map(_category).toList();
  bool categoriesStale() => _cache.readList(_kCategories)?.stale ?? true;
  Future<List<Category>> fetchCategories() async {
    final rows = await _service.categories();
    await _cache.writeList(_kCategories, rows);
    return rows.map(_category).toList();
  }

  // --- Restaurantes (lista) -------------------------------------------------
  // Cerrados siempre al final (preserva el orden dentro de cada grupo).
  List<Restaurant> _openFirst(List<Restaurant> list) =>
      [...list.where((r) => r.isOpen), ...list.where((r) => !r.isOpen)];

  List<Restaurant>? cachedRestaurants() {
    final c = _cache.readList(_kRestaurants);
    return c == null
        ? null
        : _openFirst(c.rows.map((r) => _restaurant(r)).toList());
  }

  bool restaurantsStale() => _cache.readList(_kRestaurants)?.stale ?? true;

  Future<List<Restaurant>> fetchRestaurants() async {
    final rows = await _service.restaurants();
    await _cache.writeList(_kRestaurants, rows);
    return _openFirst(rows.map((r) => _restaurant(r)).toList());
  }

  // --- Restaurante (detalle con menú) ---------------------------------------
  Restaurant? cachedRestaurant(String id) {
    final c = _cache.readMap(_kRestaurant(id));
    return c == null ? null : _restaurant(c.map, withMenu: true);
  }

  Future<Restaurant?> fetchRestaurant(String id) async {
    final r = await _service.restaurant(id);
    if (r == null) return null;
    await _cache.writeMap(_kRestaurant(id), r);
    return _restaurant(r, withMenu: true);
  }

  // --- Parseo ---------------------------------------------------------------
  Category _category(Map<String, dynamic> r) =>
      Category(r['id'] as String, r['name'] as String, _icon(r['icon'] as String?));

  Restaurant _restaurant(Map<String, dynamic> r, {bool withMenu = false}) {
    final menu = <MenuSection>[];
    if (withMenu) {
      final sections =
          (r['menu_sections'] as List? ?? []).cast<Map<String, dynamic>>()
            ..sort((a, b) => _order(a).compareTo(_order(b)));
      for (final s in sections) {
        final products =
            (s['products'] as List? ?? []).cast<Map<String, dynamic>>()
              ..sort((a, b) => _order(a).compareTo(_order(b)));
        menu.add(MenuSection(
            s['name'] as String, products.map(_product).toList()));
      }
    }
    return Restaurant(
      id: r['id'] as String,
      name: r['name'] as String,
      imageUrl: (r['image_url'] as String?) ?? '',
      tags: ((r['tags'] as List?)?.map((e) => e.toString()).toList()) ??
          const [],
      rating: _d(r['rating']),
      ratingCount: _i(r['rating_count']),
      etaMin: _i(r['eta_min']),
      etaMax: _i(r['eta_max']),
      distanceKm: _d(r['distance_km']),
      priceLevel: (r['price_level'] as String?) ?? '₡₡',
      isOpen: (r['is_open'] as bool?) ?? true,
      menu: menu,
      deliveryFee: _i(r['delivery_fee']),
      paymentMethods: ((r['payment_methods'] as List?)
              ?.map((e) => paymentFromDb(e.toString()))
              .toList()) ??
          const [PaymentType.cash, PaymentType.sinpe],
      sinpeNumber: r['sinpe_number'] as String?,
    );
  }

  Product _product(Map<String, dynamic> r) {
    final opts =
        (r['product_options'] as List? ?? []).cast<Map<String, dynamic>>()
          ..sort((a, b) => _order(a).compareTo(_order(b)));
    return Product(
      id: r['id'] as String,
      name: r['name'] as String,
      desc: (r['description'] as String?) ?? '',
      price: _i(r['price']),
      imageUrl: (r['image_url'] as String?) ?? '',
      options: opts.map(_option).toList(),
    );
  }

  ProductOption _option(Map<String, dynamic> r) {
    final choices =
        (r['option_choices'] as List? ?? []).cast<Map<String, dynamic>>()
          ..sort((a, b) => _order(a).compareTo(_order(b)));
    return ProductOption(
      r['name'] as String,
      choices
          .map((c) => OptionChoice(c['label'] as String, _i(c['price_delta'])))
          .toList(),
      multi: (r['multi'] as bool?) ?? false,
      required: (r['required'] as bool?) ?? false,
    );
  }
}
