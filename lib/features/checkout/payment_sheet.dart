// Senda — Sheet de pago: solo los métodos que habilita la tienda.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/models.dart';
import 'package:senda/features/checkout/checkout_controller.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';

Future<void> showPaymentSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => const PaymentSheet(),
  );
}

class PaymentSheet extends ConsumerWidget {
  const PaymentSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sp;
    final restaurant = ref.watch(activeRestaurantProvider);
    final selected = ref.watch(checkoutProvider).payment;
    final methods = restaurant?.paymentMethods ??
        const [PaymentType.cash, PaymentType.sinpe];

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radii.xxl),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Space.s5, Space.s6, Space.s5, Space.s2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('¿Cómo vas a pagar?',
                      style: AppType.h2.copyWith(color: p.textPrimary)),
                  const SizedBox(height: 4),
                  Text(
                      restaurant == null
                          ? 'Elegí un método'
                          : 'Métodos que acepta ${restaurant.name}',
                      style: AppType.body.copyWith(color: p.textSecondary)),
                ],
              ),
            ),
            for (final m in methods)
              _PaymentTile(
                method: m,
                selected: selected == m,
                sinpeNumber: m == PaymentType.sinpe ? restaurant?.sinpeNumber : null,
                onTap: () {
                  ref.read(checkoutProvider.notifier).setPayment(m);
                  Navigator.pop(context);
                },
              ),
            const SizedBox(height: Space.s5),
          ],
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final PaymentType method;
  final bool selected;
  final String? sinpeNumber;
  final VoidCallback onTap;
  const _PaymentTile({
    required this.method,
    required this.selected,
    required this.onTap,
    this.sinpeNumber,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: Space.s5, vertical: Space.s3),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: p.surfaceAlt, borderRadius: Radii.brMd),
              child: Icon(method.icon, color: p.primary),
            ),
            const SizedBox(width: Space.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method.label,
                      style: AppType.label
                          .copyWith(color: p.textPrimary, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                      sinpeNumber != null
                          ? 'Transferí al $sinpeNumber'
                          : method.hint,
                      style:
                          AppType.caption.copyWith(color: p.textSecondary)),
                ],
              ),
            ),
            Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? p.primary : p.textMuted),
          ],
        ),
      ),
    );
  }
}
