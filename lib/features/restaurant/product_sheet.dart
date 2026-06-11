// Senda — Bottom sheet de producto: opciones, stepper, notas, precio en vivo.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/format.dart';
import 'package:senda/data/models.dart';
import 'package:senda/features/cart/add_to_cart.dart';
import 'package:senda/features/checkout/checkout_controller.dart';
import 'package:senda/theme/app_motion.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/senda_button.dart';

/// Abre el sheet de producto.
Future<void> showProductSheet(BuildContext context, Product product) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ProductSheet(product: product),
  );
}

class ProductSheet extends ConsumerStatefulWidget {
  final Product product;
  const ProductSheet({super.key, required this.product});
  @override
  ConsumerState<ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends ConsumerState<ProductSheet> {
  int _qty = 1;
  // Para cada grupo: índices de choices seleccionados.
  final Map<int, Set<int>> _selected = {};
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  // ¿Faltan grupos requeridos por elegir?
  bool get _canAdd {
    for (var g = 0; g < widget.product.options.length; g++) {
      final opt = widget.product.options[g];
      if (opt.required && (_selected[g]?.isEmpty ?? true)) return false;
    }
    return true;
  }

  int get _unitPrice {
    var price = widget.product.price;
    _selected.forEach((g, choices) {
      for (final c in choices) {
        price += widget.product.options[g].choices[c].priceDelta;
      }
    });
    return price;
  }

  List<String> get _optionLabels {
    final labels = <String>[];
    for (var g = 0; g < widget.product.options.length; g++) {
      for (final c in (_selected[g] ?? {})) {
        labels.add(widget.product.options[g].choices[c].label);
      }
    }
    return labels;
  }

  void _toggle(int group, int choice, bool multi) {
    setState(() {
      _selected.putIfAbsent(group, () => {});
      if (multi) {
        _selected[group]!.contains(choice)
            ? _selected[group]!.remove(choice)
            : _selected[group]!.add(choice);
      } else {
        _selected[group] = {choice};
      }
    });
  }

  Future<void> _add() async {
    HapticFeedback.lightImpact();
    // Capturamos messenger/navigator ANTES de cualquier await/cierre del sheet.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final restaurant = ref.read(activeRestaurantProvider);

    final added = await addToCart(
      context,
      ref,
      CartItem(
        widget.product,
        qty: _qty,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        options: _optionLabels,
        unitPrice: _unitPrice,
        restaurantId: restaurant?.id ?? '',
        restaurantName: restaurant?.name ?? '',
      ),
    );
    if (!added) return; // el usuario canceló el cambio de restaurante

    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(
            'Agregado: ${_qty > 1 ? '$_qty × ' : ''}${widget.product.name}'),
        duration: const Duration(milliseconds: 1400),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final pr = widget.product;
    final total = _unitPrice * _qty;

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.vertical(top: Radii.xxl),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: controller,
                padding: EdgeInsets.zero,
                children: [
                  // Imagen
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radii.xxl),
                    child: pr.imageUrl.isEmpty
                        ? Container(
                            height: 180,
                            color: SendaColors.forest50,
                            child: const Icon(Icons.fastfood_rounded,
                                size: 48, color: SendaColors.moss500))
                        : CachedNetworkImage(
                            imageUrl: pr.imageUrl,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(Space.s5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pr.name,
                            style: AppType.h2.copyWith(color: p.textPrimary)),
                        const SizedBox(height: Space.s2),
                        Text(pr.desc,
                            style: AppType.bodyL
                                .copyWith(color: p.textSecondary)),
                        const SizedBox(height: Space.s3),
                        Text(money(pr.price),
                            style: AppType.price(AppType.title)
                                .copyWith(color: p.textPrimary)),
                        // Grupos de opciones
                        for (var g = 0; g < pr.options.length; g++)
                          _OptionGroup(
                            option: pr.options[g],
                            selected: _selected[g] ?? const {},
                            onToggle: (c) =>
                                _toggle(g, c, pr.options[g].multi),
                          ),
                        const SizedBox(height: Space.s6),
                        Text('NOTAS',
                            style:
                                AppType.overline.copyWith(color: p.textMuted)),
                        const SizedBox(height: Space.s2),
                        TextField(
                          controller: _notesCtrl,
                          minLines: 1,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Ej. sin cebolla, por favor',
                            fillColor: p.surfaceAlt,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Barra inferior: stepper + CTA con precio en vivo
            Container(
              padding: EdgeInsets.fromLTRB(Space.s4, Space.s3, Space.s4,
                  Space.s3 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(
                color: p.surface,
                boxShadow: Shadows.e3,
              ),
              child: Row(
                children: [
                  // Stepper
                  Container(
                    decoration: BoxDecoration(
                        color: p.surfaceAlt, borderRadius: Radii.brFull),
                    child: Row(
                      children: [
                        _stepBtn(Icons.remove_rounded,
                            () => setState(() => _qty = (_qty - 1).clamp(1, 99)), p),
                        SizedBox(
                          width: 32,
                          child: Text('$_qty',
                              textAlign: TextAlign.center,
                              style: AppType.price(AppType.title)
                                  .copyWith(color: p.textPrimary)),
                        ),
                        _stepBtn(Icons.add_rounded,
                            () => setState(() => _qty = (_qty + 1).clamp(1, 99)), p),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.s3),
                  Expanded(
                    child: Opacity(
                      opacity: _canAdd ? 1 : 0.5,
                      child: SendaButton(
                        _canAdd ? 'Agregar · ${money(total)}' : 'Elegí una opción',
                        onPressed: _canAdd ? _add : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap, SendaPalette p) =>
      GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 20, color: p.textPrimary),
        ),
      );
}

class _OptionGroup extends StatelessWidget {
  final ProductOption option;
  final Set<int> selected;
  final ValueChanged<int> onToggle;
  const _OptionGroup({
    required this.option,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: Space.s6),
        Row(
          children: [
            Text(option.name.toUpperCase(),
                style: AppType.overline.copyWith(color: p.textMuted)),
            const SizedBox(width: Space.s2),
            if (option.required)
              Text('· obligatorio',
                  style: AppType.caption.copyWith(color: p.danger)),
          ],
        ),
        const SizedBox(height: Space.s1),
        for (var c = 0; c < option.choices.length; c++)
          _ChoiceRow(
            label: option.choices[c].label,
            priceDelta: option.choices[c].priceDelta,
            selected: selected.contains(c),
            multi: option.multi,
            onTap: () => onToggle(c),
          ),
      ],
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  final String label;
  final int priceDelta;
  final bool selected, multi;
  final VoidCallback onTap;
  const _ChoiceRow({
    required this.label,
    required this.priceDelta,
    required this.selected,
    required this.multi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final marker = multi
        ? (selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded)
        : (selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded);
    return InkWell(
      onTap: onTap,
      borderRadius: Radii.brMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s3),
        child: Row(
          children: [
            AppMotion.pop(
              Icon(marker,
                  key: ValueKey(selected),
                  size: 24,
                  color: selected ? p.primary : p.textMuted),
            ),
            const SizedBox(width: Space.s3),
            Expanded(
              child: Text(label,
                  style: AppType.bodyL.copyWith(color: p.textPrimary)),
            ),
            if (priceDelta > 0)
              Text('+${money(priceDelta)}',
                  style: AppType.price(AppType.body)
                      .copyWith(color: p.textSecondary)),
          ],
        ),
      ),
    );
  }
}
