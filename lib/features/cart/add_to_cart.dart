// Senda — Agregar al carrito respetando "un solo restaurante por carrito".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/models.dart';
import 'package:senda/features/cart/cart_controller.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';

/// Agrega [item] al carrito. Si el carrito tiene productos de otro restaurante,
/// pregunta si vaciar y empezar uno nuevo. Devuelve true si se agregó.
Future<bool> addToCart(
    BuildContext context, WidgetRef ref, CartItem item) async {
  final cart = ref.read(cartProvider.notifier);
  final currentId = cart.restaurantId;

  if (currentId != null && currentId != item.restaurantId) {
    final p = context.sp;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        title: Text('¿Empezar un carrito nuevo?',
            style: AppType.title.copyWith(color: p.textPrimary)),
        content: Text(
            'Tu carrito tiene productos de ${cart.restaurantName}. '
            'Para pedir de ${item.restaurantName} hay que vaciarlo.',
            style: AppType.body.copyWith(color: p.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar',
                style: AppType.label.copyWith(color: p.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Vaciar y agregar',
                style: AppType.label.copyWith(color: p.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    cart.clear();
  }

  cart.addItem(item);
  return true;
}
