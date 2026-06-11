// Senda — Pantallas Buscar / Pedidos / Perfil (versión MVP demo).
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/format.dart';
import 'package:senda/data/models.dart';
import 'package:senda/domain/models/order.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:senda/features/catalog/catalog_controller.dart';
import 'package:senda/features/checkout/address_sheet.dart';
import 'package:senda/features/orders/order_controller.dart';
import 'package:senda/features/profile/edit_profile_screen.dart';
import 'package:senda/features/profile/profile_controller.dart';
import 'package:senda/features/restaurant/restaurant_screen.dart';
import 'package:senda/features/search/search_controller.dart';
import 'package:senda/features/settings/settings_screen.dart';
import 'package:senda/features/shell/home_shell.dart';
import 'package:senda/features/tracking/tracking_screen.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/restaurant_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _q = '';
  bool _openNow = false;
  bool _topRated = false; // 4.5★ o más
  bool _fast = false; // ≤ 30 min
  String? _category; // nombre de categoría o null = todas
  final _focus = FocusNode();
  final _qCtrl = TextEditingController();

  @override
  void dispose() {
    _focus.dispose();
    _qCtrl.dispose();
    super.dispose();
  }

  List<Restaurant> _filter(List<Restaurant> all) {
    final q = _q.trim().toLowerCase();
    return all.where((r) {
      final matchesQuery = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.tags.any((t) => t.toLowerCase().contains(q));
      final matchesOpen = !_openNow || r.isOpen;
      final matchesRating = !_topRated || r.rating >= 4.5;
      final matchesTime = !_fast || r.etaMax <= 30;
      final matchesCat = _category == null ||
          r.tags.any((t) => t.toLowerCase() == _category!.toLowerCase());
      return matchesQuery &&
          matchesOpen &&
          matchesRating &&
          matchesTime &&
          matchesCat;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final all = ref.watch(restaurantsProvider).asData?.value ?? const [];
    final categories =
        ref.watch(categoriesProvider).asData?.value ?? const <Category>[];
    final results = _filter(all);

    // Aplica el pedido que llega desde el Home (categoría o foco).
    ref.listen(searchRequestProvider, (prev, next) {
      if (prev?.nonce == next.nonce) return;
      if (next.category != null) setState(() => _category = next.category);
      if (next.focus) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _focus.requestFocus());
      }
    });

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                Space.s4, Space.s4, Space.s4, Space.s3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Buscar',
                    style: AppType.h1.copyWith(color: p.textPrimary)),
                const SizedBox(height: Space.s4),
                TextField(
                  controller: _qCtrl,
                  focusNode: _focus,
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: 'Buscar comida o restaurante',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _q.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () {
                              _qCtrl.clear();
                              setState(() => _q = '');
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
          // Filtros rápidos.
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Space.s4),
              children: [
                _FilterChip(
                  label: 'Abierto ahora',
                  selected: _openNow,
                  onTap: () => setState(() => _openNow = !_openNow),
                ),
                const SizedBox(width: Space.s2),
                _FilterChip(
                  label: '4.5★ o más',
                  selected: _topRated,
                  onTap: () => setState(() => _topRated = !_topRated),
                ),
                const SizedBox(width: Space.s2),
                _FilterChip(
                  label: 'Hasta 30 min',
                  selected: _fast,
                  onTap: () => setState(() => _fast = !_fast),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.s2),
          // Categorías.
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Space.s4),
              children: [
                _FilterChip(
                  label: 'Todas',
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                for (final c in categories) ...[
                  const SizedBox(width: Space.s2),
                  _FilterChip(
                    label: c.name,
                    selected: _category == c.name,
                    onTap: () => setState(() =>
                        _category = _category == c.name ? null : c.name),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Space.s4),
          // Contador de resultados.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s4),
            child: Text(
                '${results.length} ${results.length == 1 ? 'resultado' : 'resultados'}',
                style: AppType.caption.copyWith(color: p.textMuted)),
          ),
          const SizedBox(height: Space.s2),
          Expanded(
            child: results.isEmpty
                ? _emptySearch(context, p)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                        Space.s4, Space.s2, Space.s4, Space.s8),
                    itemCount: results.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: Space.s5),
                    itemBuilder: (_, i) {
                      final tag = 'rest-search-${results[i].id}';
                      return RestaurantCard(
                        data: results[i],
                        heroTag: tag,
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => RestaurantScreen(
                                    restaurant: results[i], heroTag: tag))),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _emptySearch(BuildContext context, SendaPalette p) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: p.textMuted),
            const SizedBox(height: Space.s4),
            Text('No encontramos eso por aquí',
                style: AppType.title.copyWith(color: p.textPrimary)),
            const SizedBox(height: 4),
            Text('Probá con otra búsqueda o quitá filtros',
                style: AppType.body.copyWith(color: p.textSecondary)),
          ],
        ),
      );
}

/// Chip de filtro tipo pill (seleccionable).
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.fast,
        curve: Motion.standard,
        padding: const EdgeInsets.symmetric(horizontal: Space.s4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.primary : p.surface,
          borderRadius: Radii.brFull,
          border: Border.all(color: selected ? p.primary : p.border),
        ),
        child: Text(label,
            style: AppType.label.copyWith(
                color: selected ? p.onPrimary : p.textSecondary)),
      ),
    );
  }
}

String _statusLabel(OrderStatus s) => switch (s) {
      OrderStatus.received => 'Pedido recibido',
      OrderStatus.preparing => 'En preparación',
      OrderStatus.ready => 'Listo',
      OrderStatus.onTheWay => 'En camino',
      OrderStatus.delivered => 'Entregado',
    };

const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'set', 'oct', 'nov', 'dic'
];
String _shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sp;
    final ordersAsync = ref.watch(ordersProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Space.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pedidos', style: AppType.h1.copyWith(color: p.textPrimary)),
            const SizedBox(height: Space.s5),
            Expanded(
              child: ordersAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                    child: Text('No pudimos cargar tus pedidos.',
                        style: AppType.body.copyWith(color: p.danger))),
                data: (orders) => orders.isEmpty
                    ? Center(
                        child: Text('Aún no has pedido nada.',
                            style:
                                AppType.body.copyWith(color: p.textSecondary)))
                    : RefreshIndicator(
                        color: p.primary,
                        onRefresh: () async => ref.invalidate(ordersProvider),
                        child: ListView.separated(
                          itemCount: orders.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: Space.s4),
                          itemBuilder: (_, i) {
                            final o = orders[i];
                            return _OrderCard(
                              order: o,
                              onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (_) => TrackingScreen(
                                          orderId: o.id,
                                          isPickup: o.isPickup))),
                            );
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _statusColor(OrderStatus s, SendaPalette p) => switch (s) {
      OrderStatus.delivered => p.success,
      OrderStatus.onTheWay => p.warning,
      _ => p.primary,
    };

class _OrderCard extends ConsumerWidget {
  final AppOrder order;
  final VoidCallback onTap;
  const _OrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sp;
    final color = _statusColor(order.status, p);
    final all = ref.watch(restaurantsProvider).asData?.value ?? const [];
    final match = all.where((r) => r.id == order.restaurantId);
    final img = match.isEmpty ? '' : match.first.imageUrl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(Space.s3),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: Radii.brLg,
          border: Border.all(color: p.border),
          boxShadow: Shadows.e2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: Radii.brMd,
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: CachedNetworkImage(
                      imageUrl: img,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: p.surfaceAlt),
                      errorWidget: (_, __, ___) => Container(
                          color: p.surfaceAlt,
                          child: Icon(Icons.storefront_rounded,
                              color: p.textMuted)),
                    ),
                  ),
                ),
                const SizedBox(width: Space.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(order.restaurantName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.title.copyWith(
                                    color: p.textPrimary, fontSize: 16)),
                          ),
                          const SizedBox(width: Space.s2),
                          _StatusPill(
                              label: _statusLabel(order.status), color: color),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                              order.isPickup
                                  ? Icons.storefront_rounded
                                  : Icons.delivery_dining_rounded,
                              size: 14,
                              color: p.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                              '${order.isPickup ? 'Recoger' : 'Entrega'} · ${_shortDate(order.createdAt)}',
                              style: AppType.caption
                                  .copyWith(color: p.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: Space.s3),
              child: Divider(height: 1),
            ),
            Row(
              children: [
                Text(money(order.total),
                    style: AppType.price(AppType.title)
                        .copyWith(color: p.textPrimary, fontSize: 17)),
                const Spacer(),
                Text('Ver detalle',
                    style: AppType.label.copyWith(color: p.primary)),
                Icon(Icons.chevron_right_rounded, size: 18, color: p.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.s2, vertical: 3),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14), borderRadius: Radii.brFull),
        child: Text(label,
            style: AppType.caption.copyWith(
                color: color, fontWeight: FontWeight.w600, fontSize: 11)),
      );
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sp;
    // Source of truth: la tabla profiles. Fallback al metadata mientras carga.
    final fromTable = ref.watch(profileProvider).asData?.value;
    final user = fromTable ?? ref.watch(authStateProvider).asData?.value;
    const rows = [
      (Icons.receipt_long_outlined, 'Mis pedidos'),
      (Icons.location_on_outlined, 'Direcciones'),
      (Icons.credit_card_outlined, 'Métodos de pago'),
      (Icons.notifications_none_rounded, 'Notificaciones'),
      (Icons.chat_bubble_outline_rounded, 'Ayuda (WhatsApp)'),
      (Icons.settings_outlined, 'Ajustes'),
    ];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Space.s4),
        children: [
          const SizedBox(height: Space.s2),
          // Header limpio: avatar + nombre + correo. Tocar para editar.
          InkWell(
            onTap: user == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const EditProfileScreen())),
            borderRadius: Radii.brLg,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.s2),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: SendaColors.forest100,
                    child: (user?.initials.isNotEmpty ?? false)
                        ? Text(user!.initials,
                            style: AppType.h2
                                .copyWith(color: SendaColors.forest700))
                        : const Icon(Icons.person_rounded,
                            color: SendaColors.forest700),
                  ),
                  const SizedBox(width: Space.s4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            user?.name.isNotEmpty == true
                                ? user!.name
                                : 'Tu cuenta',
                            style:
                                AppType.title.copyWith(color: p.textPrimary)),
                        Text(user?.email ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.body.copyWith(color: p.textMuted)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.textMuted),
                ],
              ),
            ),
          ),
          const SizedBox(height: Space.s6),
          for (final r in rows)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(r.$1, color: p.textSecondary),
              title: Text(r.$2,
                  style: AppType.bodyL.copyWith(color: p.textPrimary)),
              trailing:
                  Icon(Icons.chevron_right_rounded, color: p.textMuted),
              onTap: () {
                if (r.$2 == 'Mis pedidos') {
                  ref.read(homeTabProvider.notifier).set(2);
                }
                if (r.$2 == 'Direcciones') showAddressSheet(context);
                if (r.$2 == 'Ajustes') {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SettingsScreen()));
                }
              },
            ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.logout_rounded, color: p.danger),
            title: Text('Cerrar sesión',
                style: AppType.bodyL.copyWith(color: p.danger)),
            onTap: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }
}
