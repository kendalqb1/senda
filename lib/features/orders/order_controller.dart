// Senda — Providers de pedidos (lista, detalle y guardado).
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/models.dart';
import 'package:senda/data/repositories/order_repository.dart';
import 'package:senda/data/services/order_service.dart';
import 'package:senda/domain/models/order.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:senda/features/cart/cart_controller.dart';
import 'package:senda/features/catalog/catalog_controller.dart';
import 'package:senda/features/checkout/checkout_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reconstruye el carrito a partir de un pedido del historial (repetir pedido).
/// Reusa el snapshot de cada item (nombre, precio, opciones, notas).
void repeatOrderIntoCart(WidgetRef ref, AppOrder order) {
  final cart = ref.read(cartProvider.notifier);
  cart.clear();
  for (final i in order.items) {
    final product = Product(
      id: i.productId,
      name: i.productName,
      desc: '',
      price: i.unitPrice,
    );
    cart.addItem(CartItem(
      product,
      qty: i.qty,
      options: i.options,
      notes: i.notes,
      unitPrice: i.unitPrice,
      restaurantId: order.restaurantId,
      restaurantName: order.restaurantName,
    ));
  }
  // Restaurante activo: del catálogo si está cargado; si no, lo armamos del pedido.
  final all = ref.read(restaurantsProvider).asData?.value ?? const [];
  final match = all.where((r) => r.id == order.restaurantId);
  final restaurant = match.isNotEmpty
      ? match.first
      : Restaurant(
          id: order.restaurantId,
          name: order.restaurantName,
          imageUrl: '',
          tags: const [],
          rating: 0,
          ratingCount: 0,
          etaMin: 20,
          etaMax: 40,
          distanceKm: 0,
          priceLevel: '₡₡',
          deliveryFee: order.deliveryFee,
          paymentMethods: [order.payment],
        );
  ref.read(activeRestaurantProvider.notifier).set(restaurant);
}

final _supabaseClientProvider =
    Provider<SupabaseClient>((ref) => Supabase.instance.client);

final orderServiceProvider = Provider<OrderService>(
    (ref) => OrderService(ref.watch(_supabaseClientProvider)));

final orderRepositoryProvider = Provider<OrderRepository>(
    (ref) => OrderRepository(ref.watch(orderServiceProvider)));

/// Lista de pedidos del usuario (Mis pedidos).
final ordersProvider = FutureProvider<List<AppOrder>>((ref) async {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) return const [];
  return ref.watch(orderRepositoryProvider).list(user.id);
});

/// Detalle de un pedido por id (para el tracking).
final orderByIdProvider =
    FutureProvider.family<AppOrder?, String>((ref, id) async {
  return ref.watch(orderRepositoryProvider).getById(id);
});

/// Acción de guardar el pedido actual (carrito + checkout).
class PlaceOrderController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Devuelve el id del pedido creado, o null si falló.
  Future<String?> place() async {
    final items = ref.read(cartProvider);
    final checkout = ref.read(checkoutProvider);
    final restaurant = ref.read(activeRestaurantProvider);
    if (items.isEmpty || restaurant == null) return null;

    final isPickup = checkout.type == DeliveryType.pickup;
    final subtotal = items.fold<int>(0, (s, i) => s + i.lineTotal);
    final fee = isPickup ? 0 : restaurant.deliveryFee;
    final total = subtotal + fee;

    state = const AsyncLoading();
    try {
      final id = await ref.read(orderRepositoryProvider).place(
            restaurant: restaurant,
            type: checkout.type,
            address: checkout.address,
            payment: checkout.payment!,
            subtotal: subtotal,
            deliveryFee: fee,
            total: total,
            items: items,
          );
      ref.invalidate(ordersProvider); // refresca Mis pedidos
      state = const AsyncData(null);
      return id;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    }
  }
}

final placeOrderControllerProvider =
    AsyncNotifierProvider<PlaceOrderController, void>(PlaceOrderController.new);
