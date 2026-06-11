// Senda — Detalle de restaurante: hero parallax, menú, agregar productos.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/format.dart';
import 'package:senda/data/models.dart';
import 'package:senda/features/cart/add_to_cart.dart';
import 'package:senda/features/catalog/catalog_controller.dart';
import 'package:senda/features/checkout/checkout_controller.dart';
import 'package:senda/features/favorites/favorite_controller.dart';
import 'package:senda/features/restaurant/product_sheet.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';

class RestaurantScreen extends ConsumerStatefulWidget {
  final Restaurant restaurant;
  final String? heroTag; // debe coincidir con el de la tarjeta tocada
  const RestaurantScreen({super.key, required this.restaurant, this.heroTag});

  @override
  ConsumerState<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends ConsumerState<RestaurantScreen> {
  @override
  void initState() {
    super.initState();
    // Marca este restaurante como activo → habilita sus métodos de pago/envío.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(activeRestaurantProvider.notifier).set(widget.restaurant);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final r = widget.restaurant;
    // El menú llega del detalle (DB). El header usa los datos de la tarjeta (instantáneo).
    final detailAsync = ref.watch(restaurantDetailProvider(r.id));
    final menu = detailAsync.asData?.value?.menu ?? const <MenuSection>[];
    final menuLoading = detailAsync.isLoading;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            stretch: true,
            backgroundColor: p.surface,
            foregroundColor: p.textPrimary,
            leading: const _GlassIconButton(icon: Icons.arrow_back_rounded),
            actions: [
              _GlassFavoriteButton(restaurantId: r.id),
              const SizedBox(width: Space.s2),
              const _GlassIconButton(icon: Icons.ios_share_rounded),
              const SizedBox(width: Space.s4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Hero(
                tag: widget.heroTag ?? 'rest-list-${r.id}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                        imageUrl: r.imageUrl, fit: BoxFit.cover),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0x33000000)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Info del restaurante
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  Space.s4, Space.s5, Space.s4, Space.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name, style: AppType.h1.copyWith(color: p.textPrimary)),
                  const SizedBox(height: Space.s2),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, size: 18, color: p.rating),
                      const SizedBox(width: 4),
                      Text('${r.rating} (${r.ratingCount})',
                          style: AppType.price(AppType.label)
                              .copyWith(color: p.textPrimary)),
                      _dot(p),
                      Text('${r.etaMin}–${r.etaMax} min',
                          style:
                              AppType.body.copyWith(color: p.textSecondary)),
                      _dot(p),
                      Text(r.priceLevel,
                          style:
                              AppType.body.copyWith(color: p.textSecondary)),
                      _dot(p),
                      Text(r.isOpen ? 'Abierto' : 'Cerrado',
                          style: AppType.label.copyWith(
                              color: r.isOpen ? p.success : p.danger)),
                    ],
                  ),
                  const SizedBox(height: Space.s3),
                  Wrap(
                    spacing: Space.s2,
                    children: [
                      for (final t in r.tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: Space.s3, vertical: 6),
                          decoration: BoxDecoration(
                              color: p.surfaceAlt,
                              borderRadius: Radii.brSm),
                          child: Text(t,
                              style: AppType.caption.copyWith(
                                  color: p.textSecondary,
                                  fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Menú (desde la DB)
          if (menu.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(Space.s8),
                child: Center(
                  child: menuLoading
                      ? const CircularProgressIndicator()
                      : Text('Menú próximamente',
                          style: AppType.body.copyWith(color: p.textMuted)),
                ),
              ),
            ),
          for (final section in menu) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    Space.s4, Space.s4, Space.s4, Space.s2),
                child: Text(section.name.toUpperCase(),
                    style: AppType.overline.copyWith(color: p.textMuted)),
              ),
            ),
            SliverList.separated(
              itemCount: section.products.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, indent: Space.s4, endIndent: Space.s4),
              itemBuilder: (_, i) {
                final product = section.products[i];
                Future<void> quickAdd() async {
                  final messenger = ScaffoldMessenger.of(context);
                  final added = await addToCart(
                    context,
                    ref,
                    CartItem(product,
                        restaurantId: r.id, restaurantName: r.name),
                  );
                  if (!added) return;
                  HapticFeedback.lightImpact();
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text('Agregado: ${product.name}'),
                      duration: const Duration(milliseconds: 1400),
                    ));
                }

                return _ProductRow(
                  product: product,
                  // Tocar la fila siempre abre el detalle/opciones.
                  onTap: () => showProductSheet(context, product),
                  // El "+" agrega directo si no hay opciones; si las hay, abre el sheet.
                  onAdd: product.options.isEmpty
                      ? quickAdd
                      : () => showProductSheet(context, product),
                );
              },
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Widget _dot(SendaPalette p) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.s2),
        child: Text('·', style: TextStyle(color: p.textMuted)),
      );
}

class _ProductRow extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;
  final VoidCallback onTap;
  const _ProductRow(
      {required this.product, required this.onAdd, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: Space.s4, vertical: Space.s3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: AppType.title
                          .copyWith(color: p.textPrimary, fontSize: 17)),
                  const SizedBox(height: 4),
                  Text(product.desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body.copyWith(color: p.textSecondary)),
                  const SizedBox(height: Space.s2),
                  Row(
                    children: [
                      Text(money(product.price),
                          style: AppType.price(AppType.label)
                              .copyWith(color: p.textPrimary, fontSize: 15)),
                      if (product.options.isNotEmpty) ...[
                        const SizedBox(width: Space.s2),
                        Text('· personalizable',
                            style: AppType.caption
                                .copyWith(color: p.textMuted)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(width: Space.s3),
          // Imagen + botón flotante "+"
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: Radii.brLg,
                  child: product.imageUrl.isEmpty
                      ? Container(
                          width: 88,
                          height: 80,
                          color: p.surfaceAlt,
                          child: Icon(Icons.fastfood_rounded,
                              color: p.textMuted))
                      : CachedNetworkImage(
                          imageUrl: product.imageUrl,
                          width: 88,
                          height: 80,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: SendaColors.stone200),
                        ),
                ),
                Positioned(
                  right: -2,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: onAdd,
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.surface, width: 2),
                        boxShadow: Shadows.e2,
                      ),
                      child: Icon(Icons.add_rounded,
                          size: 20, color: p.onPrimary),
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
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  const _GlassIconButton({required this.icon});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () {
          if (icon == Icons.arrow_back_rounded) Navigator.pop(context);
        },
        child: Container(
          width: 38,
          height: 38,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: SendaColors.paper0.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: Shadows.e1,
          ),
          child: Icon(icon, size: 20, color: SendaColors.ink900),
        ),
      ),
    );
  }
}

/// Botón de favorito del header (píldora de vidrio), conectado al provider.
class _GlassFavoriteButton extends ConsumerWidget {
  final String restaurantId;
  const _GlassFavoriteButton({required this.restaurantId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(favoritesProvider).contains(restaurantId);
    return Center(
      child: GestureDetector(
        onTap: () => ref.read(favoritesProvider.notifier).toggle(restaurantId),
        child: Container(
          width: 38,
          height: 38,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: SendaColors.paper0.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: Shadows.e1,
          ),
          child: Icon(
            active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20,
            color: active ? SendaColors.cherry600 : SendaColors.ink900,
          ),
        ),
      ),
    );
  }
}
