// Senda — Home: saludo, búsqueda, categorías, promo, destacados, cercanos.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/format.dart';
import 'package:senda/data/mock.dart';
import 'package:senda/data/models.dart';
import 'package:senda/features/catalog/catalog_controller.dart';
import 'package:senda/features/favorites/favorite_controller.dart';
import 'package:senda/features/restaurant/restaurant_screen.dart';
import 'package:senda/theme/app_motion.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/category_chip.dart';
import 'package:senda/widgets/restaurant_card.dart';
import 'package:senda/widgets/skeleton.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _zone = Mock.zones.first;
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _category; // nombre de categoría o null = ninguna

  bool get _isSearching => _query.trim().isNotEmpty || _category != null;

  List<Restaurant> _filterList(List<Restaurant> all) {
    final q = _query.trim().toLowerCase();
    return all.where((r) {
      final matchesQuery = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.tags.any((t) => t.toLowerCase().contains(q));
      final matchesCat = _category == null ||
          r.tags.any((t) => t.toLowerCase() == _category!.toLowerCase());
      return matchesQuery && matchesCat;
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openRestaurant(Restaurant r, {String? heroTag}) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => RestaurantScreen(restaurant: r, heroTag: heroTag)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final hour = TimeOfDay.now().hour;
    final restaurantsAsync = ref.watch(restaurantsProvider);
    final all = restaurantsAsync.asData?.value ?? const <Restaurant>[];
    final loading = restaurantsAsync.isLoading;
    final categories =
        ref.watch(categoriesProvider).asData?.value ?? const <Category>[];
    final featured = all.take(3).toList();
    final nearby = all;
    final filtered = _filterList(all);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: p.primary,
        onRefresh: () async {
          await ref.read(restaurantsProvider.notifier).refresh();
          await ref.read(categoriesProvider.notifier).refresh();
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 140),
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Space.s4, Space.s4, Space.s4, Space.s2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(greeting(hour),
                            style:
                                AppType.h1.copyWith(color: p.textPrimary)),
                        const SizedBox(height: 2),
                        GestureDetector(
                          onTap: _pickZone,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on_rounded,
                                  size: 16, color: p.primary),
                              const SizedBox(width: 4),
                              Text(_zone,
                                  style: AppType.label
                                      .copyWith(color: p.textSecondary)),
                              Icon(Icons.keyboard_arrow_down_rounded,
                                  size: 18, color: p.textSecondary),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: SendaColors.forest100,
                    child: Text('JS',
                        style: AppType.label
                            .copyWith(color: SendaColors.forest700)),
                  ),
                ],
              ),
            ),
            // Búsqueda (filtra en el mismo Home)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Space.s4, Space.s2, Space.s4, Space.s5),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Buscar comida o restaurante',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
            ),
            // Categorías
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Space.s4),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: Space.s2),
                itemBuilder: (_, i) {
                  final c = categories[i];
                  return CategoryChip(
                    label: c.name,
                    icon: c.icon,
                    active: _category == c.name,
                    onTap: () => setState(() =>
                        _category = _category == c.name ? null : c.name),
                  );
                },
              ),
            ),
            // ----- Modo búsqueda: resultados filtrados en el mismo Home -----
            if (_isSearching) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.s4),
                child: Text(
                    '${filtered.length} ${filtered.length == 1 ? 'resultado' : 'resultados'}',
                    style: AppType.caption.copyWith(color: p.textMuted)),
              ),
              const SizedBox(height: Space.s3),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      Space.s4, Space.s8, Space.s4, Space.s8),
                  child: Column(
                    children: [
                      Icon(Icons.search_off_rounded,
                          size: 56, color: p.textMuted),
                      const SizedBox(height: Space.s4),
                      Text('No encontramos eso por aquí',
                          style:
                              AppType.title.copyWith(color: p.textPrimary)),
                      const SizedBox(height: 4),
                      Text('Probá con otra búsqueda o categoría',
                          textAlign: TextAlign.center,
                          style: AppType.body
                              .copyWith(color: p.textSecondary)),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.s4),
                  child: Column(
                    children: [
                      for (var i = 0; i < filtered.length; i++) ...[
                        RestaurantCard(
                          data: filtered[i],
                          heroTag: 'rest-result-${filtered[i].id}',
                          onTap: () => _openRestaurant(filtered[i],
                              heroTag: 'rest-result-${filtered[i].id}'),
                        ),
                        if (i != filtered.length - 1)
                          const SizedBox(height: Space.s5),
                      ],
                    ],
                  ),
                ),
            ] else ...[
            const SizedBox(height: Space.s6),
            // Banner promo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.s4),
              child: _PromoBanner(),
            ),
            const SizedBox(height: Space.s8),
            // Tus favoritos (solo aparece si hay)
            const _FavoritesSection(),
            // Destacados
            _SectionHeader(title: 'Destacados'),
            const SizedBox(height: Space.s3),
            SizedBox(
              // Imagen 16:10 (280px → 175) + bloque de texto ≈ 269px; margen para escalado de fuente.
              height: 288,
              child: loading
                  ? ListView(
                      scrollDirection: Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(horizontal: Space.s4),
                      children: [
                        SizedBox(width: 280, child: Skeleton.card()),
                        const SizedBox(width: Space.s4),
                        SizedBox(width: 280, child: Skeleton.card()),
                      ],
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(horizontal: Space.s4),
                      itemCount: featured.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: Space.s4),
                      itemBuilder: (_, i) {
                        final tag = 'rest-feat-${featured[i].id}';
                        return AppMotion.fadeInUp(
                          RestaurantCard(
                            data: featured[i],
                            variant: RestaurantCardVariant.featured,
                            heroTag: tag,
                            onTap: () =>
                                _openRestaurant(featured[i], heroTag: tag),
                          ),
                          delay: Motion.stagger * i,
                        );
                      },
                    ),
            ),
            const SizedBox(height: Space.s8),
            // Cerca de vos
            _SectionHeader(title: 'Cerca de vos'),
            const SizedBox(height: Space.s3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.s4),
              child: Column(
                children: loading
                    ? [Skeleton.card(), const SizedBox(height: Space.s5), Skeleton.card()]
                    : [
                        for (var i = 0; i < nearby.length; i++) ...[
                          AppMotion.fadeInUp(
                            RestaurantCard(
                              data: nearby[i],
                              heroTag: 'rest-near-${nearby[i].id}',
                              onTap: () => _openRestaurant(nearby[i],
                                  heroTag: 'rest-near-${nearby[i].id}'),
                            ),
                            delay: Motion.stagger * i,
                          ),
                          if (i != nearby.length - 1)
                            const SizedBox(height: Space.s5),
                        ]
                      ],
              ),
            ),
            ], // fin del modo descubrimiento
          ],
        ),
      ),
    );
  }

  void _pickZone() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: Space.s2),
            Padding(
              padding: const EdgeInsets.all(Space.s4),
              child: Text('Elegí tu zona',
                  style: AppType.title.copyWith(color: context.sp.textPrimary)),
            ),
            for (final z in Mock.zones)
              ListTile(
                leading: Icon(Icons.location_on_outlined,
                    color: context.sp.primary),
                title: Text(z,
                    style: AppType.bodyL.copyWith(color: context.sp.textPrimary)),
                trailing: z == _zone
                    ? Icon(Icons.check_rounded, color: context.sp.primary)
                    : null,
                onTap: () {
                  setState(() => _zone = z);
                  Navigator.pop(context);
                },
              ),
            const SizedBox(height: Space.s4),
          ],
        ),
      ),
    );
  }
}

/// Sección "Tus favoritos": carrusel de restaurantes marcados. Oculta si no hay.
class _FavoritesSection extends ConsumerWidget {
  const _FavoritesSection();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    if (favs.isEmpty) return const SizedBox.shrink();
    final all = ref.watch(restaurantsProvider).asData?.value ?? const [];
    final list = all.where((r) => favs.contains(r.id)).toList();
    if (list.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Tus favoritos'),
        const SizedBox(height: Space.s3),
        SizedBox(
          height: 288,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Space.s4),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(width: Space.s4),
            itemBuilder: (_, i) {
              final tag = 'rest-fav-${list[i].id}';
              return RestaurantCard(
                data: list[i],
                variant: RestaurantCardVariant.featured,
                heroTag: tag,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        RestaurantScreen(restaurant: list[i], heroTag: tag))),
              );
            },
          ),
        ),
        const SizedBox(height: Space.s8),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.s4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppType.h2.copyWith(color: p.textPrimary)),
          Text('Ver todo',
              style: AppType.label.copyWith(color: p.primary)),
        ],
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      padding: const EdgeInsets.all(Space.s5),
      decoration: BoxDecoration(
        color: SendaColors.crema100,
        borderRadius: Radii.brXl,
        boxShadow: Shadows.e2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('2x1 en café de altura',
                    style: AppType.title
                        .copyWith(color: const Color(0xFF8A5A2E))),
                const SizedBox(height: 2),
                Text('Solo hoy en San Marcos',
                    style: AppType.caption
                        .copyWith(color: const Color(0xFF8A5A2E))),
              ],
            ),
          ),
          const Icon(Icons.local_cafe_rounded,
              size: 44, color: SendaColors.crema600),
        ],
      ),
    );
  }
}
