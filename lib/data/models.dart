// Senda — Modelos de dominio.
import 'package:flutter/material.dart';

enum OrderStatus { received, preparing, ready, onTheWay, delivered }

enum DeliveryType { delivery, pickup }

/// Métodos de pago. Los habilita cada tienda; al confirmar son informativos
/// (efectivo = contra entrega, SINPE = transferencia al número de la tienda).
enum PaymentType { sinpe, cash, card }

extension PaymentTypeX on PaymentType {
  String get label => switch (this) {
        PaymentType.sinpe => 'SINPE Móvil',
        PaymentType.cash => 'Efectivo',
        PaymentType.card => 'Tarjeta',
      };
  String get hint => switch (this) {
        PaymentType.sinpe => 'Transferí y enviá el comprobante',
        PaymentType.cash => 'Pagás contra entrega',
        PaymentType.card => 'Pago con tarjeta',
      };
  IconData get icon => switch (this) {
        PaymentType.sinpe => Icons.phone_iphone_rounded,
        PaymentType.cash => Icons.payments_outlined,
        PaymentType.card => Icons.credit_card_rounded,
      };
}

/// Dirección por referencias (señas) — modelo típico de la Zona de los Santos.
class Address {
  final String id;
  final String label; // Casa, Trabajo…
  final String reference; // señas: "100m sur de la iglesia de San Marcos"
  final double? lat, lng; // opcional, si se tomó por GPS
  final bool isDefault;
  const Address({
    required this.id,
    required this.label,
    required this.reference,
    this.lat,
    this.lng,
    this.isDefault = false,
  });

  bool get hasGps => lat != null && lng != null;

  /// Desde una fila de public.addresses.
  factory Address.fromRow(Map<String, dynamic> r) => Address(
        id: r['id'] as String,
        label: (r['label'] as String?) ?? 'Casa',
        reference: (r['reference'] as String?) ?? '',
        lat: (r['lat'] as num?)?.toDouble(),
        lng: (r['lng'] as num?)?.toDouble(),
        isDefault: (r['is_default'] as bool?) ?? false,
      );
}

class Category {
  final String id, name;
  final IconData icon;
  const Category(this.id, this.name, this.icon);
}

class Restaurant {
  final String id, name, imageUrl;
  final List<String> tags;
  final double rating;
  final int ratingCount, etaMin, etaMax;
  final double distanceKm;
  final String priceLevel; // "₡" | "₡₡" | "₡₡₡"
  final bool isOpen;
  final List<MenuSection> menu;
  final int deliveryFee;
  final List<PaymentType> paymentMethods; // métodos que habilita la tienda
  final String? sinpeNumber; // número SINPE de la tienda (si aplica)

  const Restaurant({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.tags,
    required this.rating,
    required this.ratingCount,
    required this.etaMin,
    required this.etaMax,
    required this.distanceKm,
    required this.priceLevel,
    this.isOpen = true,
    this.menu = const [],
    this.deliveryFee = 1000,
    this.paymentMethods = const [PaymentType.cash, PaymentType.sinpe],
    this.sinpeNumber,
  });
}

class MenuSection {
  final String name;
  final List<Product> products;
  const MenuSection(this.name, this.products);
}

class Product {
  final String id, name, desc, imageUrl;
  final int price; // colones, sin decimales
  final List<ProductOption> options;
  const Product({
    required this.id,
    required this.name,
    required this.desc,
    required this.price,
    this.imageUrl = '',
    this.options = const [],
  });
}

/// Grupo de opciones de un producto (ej. "Tamaño", "Agregados").
class ProductOption {
  final String name;
  final List<OptionChoice> choices;
  final bool multi; // true = checkbox (varias), false = radio (una)
  final bool required;
  const ProductOption(
    this.name,
    this.choices, {
    this.multi = false,
    this.required = false,
  });
}

class OptionChoice {
  final String label;
  final int priceDelta; // colones a sumar
  const OptionChoice(this.label, [this.priceDelta = 0]);
}

class CartItem {
  final Product product;
  int qty;
  final String? notes;
  final List<String> options; // etiquetas elegidas
  final int unitPrice; // incluye deltas de opciones
  final String restaurantId; // el carrito es de un solo restaurante
  final String restaurantName;

  CartItem(
    this.product, {
    this.qty = 1,
    this.notes,
    this.options = const [],
    int? unitPrice,
    this.restaurantId = '',
    this.restaurantName = '',
  }) : unitPrice = unitPrice ?? product.price;

  /// Clave única por producto + combinación de opciones.
  String get key => '${product.id}|${options.join(",")}';
  int get lineTotal => unitPrice * qty;
}
