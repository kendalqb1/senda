// Senda — Shell raíz: bottom nav de 4 tabs + barra de carrito flotante.
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/format.dart';
import 'package:senda/features/cart/cart_controller.dart';
import 'package:senda/features/cart/cart_screen.dart';
import 'package:senda/features/home/home_screen.dart';
import 'package:senda/features/placeholder/simple_screens.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';

/// Pestaña activa del shell (0 Inicio · 1 Buscar · 2 Pedidos · 3 Perfil).
/// Como provider, cualquier pantalla puede cambiar de pestaña.
class HomeTab extends Notifier<int> {
  @override
  int build() => 0;
  void set(int i) => state = i;
}

final homeTabProvider = NotifierProvider<HomeTab, int>(HomeTab.new);

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});
  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  static const _tabs = [
    HomeScreen(),
    SearchScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final index = ref.watch(homeTabProvider);
    final count = ref.watch(cartCountProvider);
    final subtotal = ref.watch(cartSubtotalProvider);

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: index, children: _tabs),
          // Barra de carrito flotante (sobre el contenido, encima del nav).
          if (count > 0)
            Positioned(
              left: Space.s4,
              right: Space.s4,
              bottom: Space.s3,
              child: _CartBar(
                count: count,
                subtotal: subtotal,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const CartScreen())),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _SendaTabBar(
        index: index,
        cartCount: count,
        onTap: (i) => ref.read(homeTabProvider.notifier).set(i),
        palette: p,
      ),
    );
  }
}

class _SendaTabBar extends StatelessWidget {
  final int index;
  final int cartCount;
  final ValueChanged<int> onTap;
  final SendaPalette palette;
  const _SendaTabBar({
    required this.index,
    required this.cartCount,
    required this.onTap,
    required this.palette,
  });

  static const _items = [
    (Icons.home_rounded, Icons.home_outlined, 'Inicio'),
    (Icons.search_rounded, Icons.search_outlined, 'Buscar'),
    (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Pedidos'),
    (Icons.person_rounded, Icons.person_outline_rounded, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: Sizes.tabBarHeight + bottomInset,
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: 0.85),
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: List.generate(_items.length, (i) {
              final active = i == index;
              final item = _items[i];
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedScale(
                        scale: active ? 1.12 : 1,
                        duration: Motion.fast,
                        curve: Curves.easeOutBack,
                        child: Icon(
                          active ? item.$1 : item.$2,
                          size: Sizes.iconNav,
                          color:
                              active ? palette.primary : palette.textMuted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(item.$3,
                          style: AppType.overline.copyWith(
                            fontSize: 10,
                            letterSpacing: 0.2,
                            color: active
                                ? palette.primary
                                : palette.textMuted,
                          )),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _CartBar extends StatelessWidget {
  final int count, subtotal;
  final VoidCallback onTap;
  const _CartBar(
      {required this.count, required this.subtotal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: Space.s4),
        decoration: BoxDecoration(
          color: SendaColors.forest700,
          borderRadius: Radii.brFull,
          boxShadow: Shadows.e3,
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: SendaColors.forest500,
                shape: BoxShape.circle,
              ),
              child: Text('$count',
                  style: AppType.price(AppType.label)
                      .copyWith(color: SendaColors.paper0)),
            ),
            const SizedBox(width: Space.s3),
            Text('Ver carrito',
                style: AppType.label.copyWith(color: SendaColors.paper0)),
            const Spacer(),
            Text(money(subtotal),
                style: AppType.price(AppType.title)
                    .copyWith(color: SendaColors.paper0, fontSize: 17)),
            const SizedBox(width: Space.s2),
            const Icon(Icons.arrow_forward_rounded,
                color: SendaColors.paper0, size: 20),
          ],
        ),
      ),
    );
  }
}
