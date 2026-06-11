// Senda — Estado del carrito (Riverpod Notifier).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/models.dart';

class CartController extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  /// Agrega un producto. Si ya existe la misma combinación (producto+opciones),
  /// suma la cantidad; si no, crea una nueva línea.
  void addItem(CartItem item) {
    final i = state.indexWhere((e) => e.key == item.key);
    if (i >= 0) {
      final copy = [...state];
      copy[i].qty += item.qty;
      state = copy;
    } else {
      state = [...state, item];
    }
  }

  /// Restaurante al que pertenece el carrito (null si está vacío).
  String? get restaurantId => state.isEmpty ? null : state.first.restaurantId;
  String get restaurantName =>
      state.isEmpty ? '' : state.first.restaurantName;

  void setQty(String key, int qty) {
    if (qty <= 0) {
      remove(key);
      return;
    }
    state = [
      for (final i in state)
        if (i.key == key) (i..qty = qty) else i
    ];
  }

  void remove(String key) =>
      state = state.where((i) => i.key != key).toList();

  void clear() => state = [];
}

final cartProvider =
    NotifierProvider<CartController, List<CartItem>>(CartController.new);

final cartCountProvider = Provider<int>(
    (ref) => ref.watch(cartProvider).fold(0, (s, i) => s + i.qty));

final cartSubtotalProvider = Provider<int>(
    (ref) => ref.watch(cartProvider).fold(0, (s, i) => s + i.lineTotal));
