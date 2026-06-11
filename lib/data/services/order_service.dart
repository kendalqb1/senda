// Senda — Service: pedidos en Supabase (RPC para guardar, selects para leer).
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderService {
  final SupabaseClient _client;
  OrderService(this._client);

  /// Guarda el pedido + items en una transacción (función place_order).
  /// Devuelve el id del pedido creado.
  Future<String> placeOrder({
    required String restaurantId,
    required String restaurantName,
    required String type, // 'delivery' | 'pickup'
    String? addressId,
    String? addressReference,
    required String paymentMethod, // 'sinpe' | 'cash' | 'card'
    required int subtotal,
    required int deliveryFee,
    required int total,
    required List<Map<String, dynamic>> items,
  }) async {
    final id = await _client.rpc('place_order', params: {
      'p_restaurant_id': restaurantId,
      'p_restaurant_name': restaurantName,
      'p_type': type,
      'p_address_id': addressId,
      'p_address_reference': addressReference,
      'p_payment_method': paymentMethod,
      'p_subtotal': subtotal,
      'p_delivery_fee': deliveryFee,
      'p_total': total,
      'p_items': items,
    });
    return id as String;
  }

  Future<List<Map<String, dynamic>>> listOrders(String userId) async {
    final rows = await _client
        .from('orders')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>?> getOrder(String id) =>
      _client.from('orders').select().eq('id', id).maybeSingle();

  Future<List<Map<String, dynamic>>> getItems(String orderId) async {
    final rows =
        await _client.from('order_items').select().eq('order_id', orderId);
    return (rows as List).cast<Map<String, dynamic>>();
  }
}
