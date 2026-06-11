// Senda — Carrito: items, resumen, confirmar → tracking.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/format.dart';
import 'package:senda/data/models.dart';
import 'package:senda/features/cart/cart_controller.dart';
import 'package:senda/features/checkout/address_controller.dart';
import 'package:senda/features/checkout/address_sheet.dart';
import 'package:senda/features/checkout/checkout_controller.dart';
import 'package:senda/features/checkout/payment_sheet.dart';
import 'package:senda/features/orders/order_controller.dart';
import 'package:senda/features/tracking/tracking_screen.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/senda_button.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sp;
    final items = ref.watch(cartProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final checkout = ref.watch(checkoutProvider);
    final restaurant = ref.watch(activeRestaurantProvider);
    final isPickup = checkout.type == DeliveryType.pickup;
    final fee =
        (items.isEmpty || isPickup) ? 0 : (restaurant?.deliveryFee ?? 1000);
    final total = subtotal + fee;
    final canConfirm = items.isNotEmpty && checkout.isReady;

    // Autoselecciona la dirección por defecto si aún no hay una elegida.
    if (!isPickup && checkout.address == null) {
      final addresses = ref.watch(addressesProvider).asData?.value;
      if (addresses != null && addresses.isNotEmpty) {
        Address? def;
        for (final a in addresses) {
          if (a.isDefault) def = a;
        }
        final pick = def ?? addresses.first;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ref.read(checkoutProvider).address == null) {
            ref.read(checkoutProvider.notifier).setAddress(pick);
          }
        });
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu pedido'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context, ref),
              child: Text('Vaciar',
                  style: AppType.label.copyWith(color: p.danger)),
            ),
        ],
      ),
      body: items.isEmpty
          ? _empty(context, p)
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(Space.s4),
                    children: [
                      // Entrega vs Recoger
                      _DeliveryToggle(
                        type: checkout.type,
                        onChanged: (t) =>
                            ref.read(checkoutProvider.notifier).setType(t),
                      ),
                      const SizedBox(height: Space.s5),
                      // Items
                      for (final item in items)
                        Dismissible(
                          key: ValueKey(item.key),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: Space.s5),
                            decoration: BoxDecoration(
                                color: p.danger, borderRadius: Radii.brLg),
                            child: const Icon(Icons.delete_outline_rounded,
                                color: SendaColors.paper0),
                          ),
                          onDismissed: (_) {
                            ref.read(cartProvider.notifier).remove(item.key);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Eliminado: ${item.product.name}')),
                            );
                          },
                          child: _CartRow(item: item),
                        ),
                      const SizedBox(height: Space.s4),
                      // Dirección (solo si es entrega)
                      if (!isPickup)
                        _CheckoutRow(
                          icon: Icons.location_on_outlined,
                          title: checkout.address?.label ?? 'Agregar dirección',
                          subtitle: checkout.address?.reference ??
                              'Necesaria para la entrega',
                          highlight: checkout.address == null,
                          onTap: () => showAddressSheet(context),
                        ),
                      // Pago
                      _CheckoutRow(
                        icon: checkout.payment?.icon ?? Icons.payments_outlined,
                        title: checkout.payment?.label ?? 'Elegí cómo pagar',
                        subtitle: checkout.payment?.hint ??
                            'SINPE, efectivo o tarjeta',
                        highlight: checkout.payment == null,
                        onTap: () => showPaymentSheet(context),
                      ),
                    ],
                  ),
                ),
                // Resumen + CTA
                Container(
                  padding: EdgeInsets.fromLTRB(Space.s4, Space.s4, Space.s4,
                      Space.s4 + MediaQuery.of(context).padding.bottom),
                  decoration: BoxDecoration(
                    color: p.surface,
                    boxShadow: Shadows.e3,
                    borderRadius: const BorderRadius.vertical(top: Radii.xxl),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _summaryRow(p, 'Subtotal', money(subtotal)),
                      const SizedBox(height: Space.s2),
                      _summaryRow(p, isPickup ? 'Recoger en tienda' : 'Envío',
                          isPickup ? 'Gratis' : money(fee)),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: Space.s3),
                        child: Divider(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total',
                              style: AppType.title
                                  .copyWith(color: p.textPrimary)),
                          Text(money(total),
                              style: AppType.price(AppType.title)
                                  .copyWith(color: p.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: Space.s4),
                      SendaButton(
                        canConfirm
                            ? 'Confirmar · ${money(total)}'
                            : (checkout.payment == null
                                ? 'Elegí cómo pagar'
                                : 'Agregá tu dirección'),
                        loading: ref.watch(placeOrderControllerProvider).isLoading,
                        onPressed: canConfirm
                            ? () async {
                                final navigator = Navigator.of(context);
                                final messenger =
                                    ScaffoldMessenger.of(context);
                                final id = await ref
                                    .read(placeOrderControllerProvider.notifier)
                                    .place();
                                if (id == null) {
                                  messenger.showSnackBar(const SnackBar(
                                      content: Text(
                                          'No pudimos crear el pedido. Intentá de nuevo.')));
                                  return;
                                }
                                ref.read(cartProvider.notifier).clear();
                                ref.read(checkoutProvider.notifier).reset();
                                navigator.pushReplacement(MaterialPageRoute(
                                    builder: (_) => TrackingScreen(
                                        orderId: id, isPickup: isPickup)));
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _confirmClear(BuildContext context, WidgetRef ref) {
    final p = context.sp;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        title: Text('¿Vaciar carrito?',
            style: AppType.title.copyWith(color: p.textPrimary)),
        content: Text('Se quitarán todos los productos.',
            style: AppType.body.copyWith(color: p.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar',
                style: AppType.label.copyWith(color: p.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clear();
              Navigator.pop(ctx);
            },
            child:
                Text('Vaciar', style: AppType.label.copyWith(color: p.danger)),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(SendaPalette p, String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppType.body.copyWith(color: p.textSecondary)),
          Text(value,
              style: AppType.price(AppType.body).copyWith(color: p.textPrimary)),
        ],
      );

  Widget _empty(BuildContext context, SendaPalette p) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_basket_outlined,
                size: 64, color: SendaColors.moss500),
            const SizedBox(height: Space.s4),
            Text('Tu carrito está vacío…',
                style: AppType.title.copyWith(color: p.textPrimary)),
            const SizedBox(height: 4),
            Text('pero no tu antojo',
                style: AppType.body.copyWith(color: p.textSecondary)),
          ],
        ),
      );
}

class _CartRow extends ConsumerWidget {
  final CartItem item;
  const _CartRow({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sp;
    return Container(
      margin: const EdgeInsets.only(bottom: Space.s3),
      padding: const EdgeInsets.all(Space.s3),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: Radii.brLg,
        boxShadow: Shadows.e1,
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          // Imagen del producto.
          ClipRRect(
            borderRadius: Radii.brMd,
            child: SizedBox(
              width: 52,
              height: 52,
              child: item.product.imageUrl.isEmpty
                  ? Container(
                      color: p.surfaceAlt,
                      child: Icon(Icons.fastfood_rounded,
                          size: 22, color: p.textMuted))
                  : CachedNetworkImage(
                      imageUrl: item.product.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: p.surfaceAlt),
                      errorWidget: (_, __, ___) => Container(
                          color: p.surfaceAlt,
                          child: Icon(Icons.fastfood_rounded,
                              size: 22, color: p.textMuted)),
                    ),
            ),
          ),
          const SizedBox(width: Space.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name,
                    style: AppType.label.copyWith(
                        color: p.textPrimary, fontSize: 15)),
                if (item.options.isNotEmpty || item.notes != null) ...[
                  const SizedBox(height: 2),
                  Text(
                      [
                        ...item.options,
                        if (item.notes != null) '“${item.notes}”',
                      ].join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.caption.copyWith(color: p.textMuted)),
                ],
                const SizedBox(height: 2),
                Text(money(item.lineTotal),
                    style: AppType.price(AppType.body)
                        .copyWith(color: p.textSecondary)),
              ],
            ),
          ),
          // Stepper
          Container(
            decoration: BoxDecoration(
                color: p.surfaceAlt, borderRadius: Radii.brFull),
            child: Row(
              children: [
                _stepBtn(Icons.remove_rounded, () {
                  ref
                      .read(cartProvider.notifier)
                      .setQty(item.key, item.qty - 1);
                }, p),
                SizedBox(
                  width: 28,
                  child: Text('${item.qty}',
                      textAlign: TextAlign.center,
                      style: AppType.price(AppType.label)
                          .copyWith(color: p.textPrimary)),
                ),
                _stepBtn(Icons.add_rounded, () {
                  ref
                      .read(cartProvider.notifier)
                      .setQty(item.key, item.qty + 1);
                }, p),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap, SendaPalette p) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: p.textPrimary),
        ),
      );
}

/// Selector Entrega / Recoger (segmented con thumb deslizante).
class _DeliveryToggle extends StatelessWidget {
  final DeliveryType type;
  final ValueChanged<DeliveryType> onChanged;
  const _DeliveryToggle({required this.type, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration:
          BoxDecoration(color: p.surfaceAlt, borderRadius: Radii.brFull),
      child: Row(
        children: [
          _seg(p, 'Entrega', Icons.delivery_dining_rounded,
              type == DeliveryType.delivery, () => onChanged(DeliveryType.delivery)),
          _seg(p, 'Recoger', Icons.storefront_rounded,
              type == DeliveryType.pickup, () => onChanged(DeliveryType.pickup)),
        ],
      ),
    );
  }

  Widget _seg(SendaPalette p, String label, IconData icon, bool active,
          VoidCallback onTap) =>
      Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: Motion.fast,
            curve: Motion.standard,
            decoration: BoxDecoration(
              color: active ? p.surface : Colors.transparent,
              borderRadius: Radii.brFull,
              boxShadow: active ? Shadows.e1 : null,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon,
                    size: 18, color: active ? p.primary : p.textMuted),
                const SizedBox(width: Space.s2),
                Text(label,
                    style: AppType.label.copyWith(
                        color: active ? p.textPrimary : p.textMuted)),
              ],
            ),
          ),
        ),
      );
}

/// Fila seleccionable (dirección / pago) que abre un sheet.
class _CheckoutRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool highlight; // resalta cuando falta completar
  final VoidCallback onTap;
  const _CheckoutRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return InkWell(
      onTap: onTap,
      borderRadius: Radii.brLg,
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.s3),
        padding: const EdgeInsets.all(Space.s4),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: Radii.brLg,
          border: Border.all(color: highlight ? p.primary : p.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: p.surfaceAlt, borderRadius: Radii.brMd),
              child: Icon(icon, size: 20, color: p.primary),
            ),
            const SizedBox(width: Space.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppType.label
                          .copyWith(color: p.textPrimary, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.caption.copyWith(color: p.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.textMuted),
          ],
        ),
      ),
    );
  }
}
