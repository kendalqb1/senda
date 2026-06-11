// Senda — Estado del checkout: tipo de entrega, dirección y método de pago.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/models.dart';

/// Restaurante activo (define los métodos de pago disponibles y el envío).
class ActiveRestaurant extends Notifier<Restaurant?> {
  @override
  Restaurant? build() => null;
  void set(Restaurant? r) => state = r;
}

final activeRestaurantProvider =
    NotifierProvider<ActiveRestaurant, Restaurant?>(ActiveRestaurant.new);

class CheckoutState {
  final DeliveryType type;
  final Address? address;
  final PaymentType? payment;
  const CheckoutState({
    this.type = DeliveryType.delivery,
    this.address,
    this.payment,
  });

  CheckoutState copyWith({
    DeliveryType? type,
    Address? address,
    PaymentType? payment,
    bool clearAddress = false,
  }) =>
      CheckoutState(
        type: type ?? this.type,
        address: clearAddress ? null : (address ?? this.address),
        payment: payment ?? this.payment,
      );

  /// ¿Listo para confirmar? Entrega requiere dirección; ambos requieren pago.
  bool get isReady {
    if (payment == null) return false;
    if (type == DeliveryType.delivery && address == null) return false;
    return true;
  }
}

class CheckoutController extends Notifier<CheckoutState> {
  @override
  CheckoutState build() => const CheckoutState();

  void setType(DeliveryType t) => state = state.copyWith(type: t);
  void setAddress(Address a) => state = state.copyWith(address: a);
  void clearAddress() => state = state.copyWith(clearAddress: true);
  void setPayment(PaymentType p) => state = state.copyWith(payment: p);
  void reset() => state = const CheckoutState();
}

final checkoutProvider =
    NotifierProvider<CheckoutController, CheckoutState>(CheckoutController.new);
