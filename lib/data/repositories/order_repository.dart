// Senda — Repository: pedidos como modelos de dominio.
import 'package:senda/data/models.dart';
import 'package:senda/data/services/order_service.dart';
import 'package:senda/domain/models/order.dart';

class OrderRepository {
  final OrderService _service;
  OrderRepository(this._service);

  /// Guarda un pedido a partir del carrito + checkout. Devuelve su id.
  Future<String> place({
    required Restaurant restaurant,
    required DeliveryType type,
    required Address? address,
    required PaymentType payment,
    required int subtotal,
    required int deliveryFee,
    required int total,
    required List<CartItem> items,
  }) {
    return _service.placeOrder(
      restaurantId: restaurant.id,
      restaurantName: restaurant.name,
      type: deliveryTypeToDb(type),
      addressId: type == DeliveryType.pickup ? null : address?.id,
      addressReference: type == DeliveryType.pickup ? null : address?.reference,
      paymentMethod: paymentToDb(payment),
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: total,
      items: items
          .map((i) => {
                'product_id': i.product.id,
                'product_name': i.product.name,
                'unit_price': i.unitPrice,
                'qty': i.qty,
                'options': i.options,
                'notes': i.notes,
              })
          .toList(),
    );
  }

  Future<List<AppOrder>> list(String userId) async {
    final rows = await _service.listOrders(userId);
    return rows.map((r) => AppOrder.fromRow(r)).toList();
  }

  /// Pedido completo con sus items (para el detalle / tracking).
  Future<AppOrder?> getById(String id) async {
    final row = await _service.getOrder(id);
    if (row == null) return null;
    final itemRows = await _service.getItems(id);
    final items = itemRows.map(AppOrderItem.fromRow).toList();
    return AppOrder.fromRow(row, items: items);
  }
}
