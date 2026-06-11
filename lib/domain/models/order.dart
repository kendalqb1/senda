// Senda — Modelos de dominio de pedidos + mapeos con la base.
import 'package:senda/data/models.dart';

OrderStatus orderStatusFromDb(String s) => switch (s) {
      'received' => OrderStatus.received,
      'preparing' => OrderStatus.preparing,
      'ready' => OrderStatus.ready,
      'on_the_way' => OrderStatus.onTheWay,
      'delivered' => OrderStatus.delivered,
      _ => OrderStatus.received,
    };

String paymentToDb(PaymentType p) => switch (p) {
      PaymentType.sinpe => 'sinpe',
      PaymentType.cash => 'cash',
      PaymentType.card => 'card',
    };

PaymentType paymentFromDb(String s) => switch (s) {
      'sinpe' => PaymentType.sinpe,
      'card' => PaymentType.card,
      _ => PaymentType.cash,
    };

String deliveryTypeToDb(DeliveryType t) =>
    t == DeliveryType.pickup ? 'pickup' : 'delivery';

DeliveryType deliveryTypeFromDb(String s) =>
    s == 'pickup' ? DeliveryType.pickup : DeliveryType.delivery;

class AppOrderItem {
  final String productId;
  final String productName;
  final int unitPrice;
  final int qty;
  final List<String> options;
  final String? notes;

  const AppOrderItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.qty,
    this.options = const [],
    this.notes,
  });

  int get lineTotal => unitPrice * qty;

  factory AppOrderItem.fromRow(Map<String, dynamic> r) => AppOrderItem(
        productId: (r['product_id'] as String?) ?? '',
        productName: (r['product_name'] as String?) ?? '',
        unitPrice: (r['unit_price'] as num?)?.toInt() ?? 0,
        qty: (r['qty'] as num?)?.toInt() ?? 1,
        options:
            ((r['options'] as List?)?.map((e) => e.toString()).toList()) ??
                const [],
        notes: r['notes'] as String?,
      );
}

class AppOrder {
  final String id;
  final String restaurantId;
  final String restaurantName;
  final DeliveryType type;
  final OrderStatus status;
  final String? addressReference;
  final PaymentType payment;
  final int subtotal;
  final int deliveryFee;
  final int total;
  final DateTime createdAt;
  final List<AppOrderItem> items;

  const AppOrder({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.type,
    required this.status,
    required this.addressReference,
    required this.payment,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.createdAt,
    this.items = const [],
  });

  bool get isPickup => type == DeliveryType.pickup;

  factory AppOrder.fromRow(
    Map<String, dynamic> r, {
    List<AppOrderItem> items = const [],
  }) =>
      AppOrder(
        id: r['id'] as String,
        restaurantId: (r['restaurant_id'] as String?) ?? '',
        restaurantName: (r['restaurant_name'] as String?) ?? '',
        type: deliveryTypeFromDb((r['type'] as String?) ?? 'delivery'),
        status: orderStatusFromDb((r['status'] as String?) ?? 'received'),
        addressReference: r['address_reference'] as String?,
        payment: paymentFromDb((r['payment_method'] as String?) ?? 'cash'),
        subtotal: (r['subtotal'] as num?)?.toInt() ?? 0,
        deliveryFee: (r['delivery_fee'] as num?)?.toInt() ?? 0,
        total: (r['total'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse((r['created_at'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        items: items,
      );
}
