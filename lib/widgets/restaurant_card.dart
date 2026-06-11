// Senda — Tarjeta de restaurante. Variantes featured (carrusel) y list.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/models.dart';
import 'package:senda/features/favorites/favorite_controller.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/theme/app_theme.dart';

enum RestaurantCardVariant { featured, list }

class RestaurantCard extends StatelessWidget {
  final Restaurant data;
  final RestaurantCardVariant variant;
  final VoidCallback onTap;
  final bool showFavorite;
  /// Tag único del Hero (debe coincidir con el del detalle). Si no se pasa,
  /// se deriva de la variante para evitar tags duplicados en una misma pantalla.
  final String? heroTag;

  const RestaurantCard({
    super.key,
    required this.data,
    required this.onTap,
    this.variant = RestaurantCardVariant.list,
    this.showFavorite = true,
    this.heroTag,
  });

  String get _tag => heroTag ?? 'rest-${variant.name}-${data.id}';

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final width =
        variant == RestaurantCardVariant.featured ? 280.0 : double.infinity;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: Radii.brXl,
          boxShadow: Shadows.e2,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: _tag,
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: ColorFiltered(
                      colorFilter: data.isOpen
                          ? const ColorFilter.mode(
                              Colors.transparent, BlendMode.multiply)
                          : const ColorFilter.matrix(<double>[
                              0.4, 0.4, 0.2, 0, 0, //
                              0.4, 0.4, 0.2, 0, 0, //
                              0.4, 0.4, 0.2, 0, 0, //
                              0, 0, 0, 1, 0,
                            ]),
                      child: CachedNetworkImage(
                        imageUrl: data.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: SendaColors.stone200),
                        errorWidget: (_, __, ___) => Container(
                          color: SendaColors.forest50,
                          child: const Icon(Icons.restaurant_rounded,
                              color: SendaColors.moss500),
                        ),
                      ),
                    ),
                  ),
                ),
                if (showFavorite)
                  Positioned(
                    top: Space.s3,
                    right: Space.s3,
                    child: _FavoriteButton(restaurantId: data.id),
                  ),
                if (!data.isOpen)
                  Positioned(
                    left: Space.s3,
                    bottom: Space.s3,
                    child: _Pill(text: 'Cerrado', color: p.danger),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(Space.s3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(data.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.title.copyWith(color: p.textPrimary)),
                      ),
                      const SizedBox(width: Space.s2),
                      Icon(Icons.star_rounded, size: 16, color: p.rating),
                      const SizedBox(width: 2),
                      Text(data.rating.toStringAsFixed(1),
                          style: AppType.price(AppType.label)
                              .copyWith(color: p.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: Space.s1),
                  Text(data.tags.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.caption.copyWith(color: p.textMuted)),
                  const SizedBox(height: Space.s2),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded,
                          size: 14, color: p.textSecondary),
                      const SizedBox(width: 4),
                      Text('${data.etaMin}–${data.etaMax} min',
                          style:
                              AppType.caption.copyWith(color: p.textSecondary)),
                      const SizedBox(width: Space.s3),
                      Text(
                          '${data.distanceKm.toStringAsFixed(1)} km · ${data.priceLevel}',
                          style:
                              AppType.caption.copyWith(color: p.textSecondary)),
                    ],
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

class _FavoriteButton extends ConsumerWidget {
  final String restaurantId;
  const _FavoriteButton({required this.restaurantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(favoritesProvider).contains(restaurantId);
    return GestureDetector(
      onTap: () => ref.read(favoritesProvider.notifier).toggle(restaurantId),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: SendaColors.paper0.withValues(alpha: 0.9),
          borderRadius: Radii.brFull,
          boxShadow: Shadows.e1,
        ),
        child: AnimatedSwitcher(
          duration: Motion.fast,
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: Icon(
            active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(active),
            size: 18,
            color: active ? SendaColors.cherry600 : SendaColors.ink500,
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill({required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.s2, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: Radii.brSm),
        child: Text(text,
            style: AppType.caption.copyWith(
                color: SendaColors.paper0, fontWeight: FontWeight.w700)),
      );
}
