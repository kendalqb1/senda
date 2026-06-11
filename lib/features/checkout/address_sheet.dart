// Senda — Sheet de dirección: guardadas + nueva con GPS y señas (referencia).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:senda/data/models.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:senda/features/checkout/address_controller.dart';
import 'package:senda/features/checkout/checkout_controller.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/location_picker_map.dart';
import 'package:senda/widgets/senda_button.dart';

Future<void> showAddressSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const AddressSheet(),
  );
}

class AddressSheet extends ConsumerStatefulWidget {
  const AddressSheet({super.key});
  @override
  ConsumerState<AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends ConsumerState<AddressSheet> {
  bool _adding = false;
  String _label = 'Casa';
  final _refCtrl = TextEditingController();
  double? _lat, _lng;
  bool _locating = false;
  bool _saving = false;
  bool _makeDefault = false;

  @override
  void dispose() {
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _useGps() async {
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _snack('Activá la ubicación del dispositivo');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _snack('Permiso de ubicación denegado');
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
      _snack('Ubicación tomada por GPS');
    } catch (_) {
      _snack('No pudimos obtener tu ubicación');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  void _select(Address a) {
    ref.read(checkoutProvider.notifier).setAddress(a);
    Navigator.pop(context);
  }

  Future<void> _saveNew() async {
    if (_refCtrl.text.trim().isEmpty) {
      _snack('Escribí las señas para encontrarte');
      return;
    }
    final user = ref.read(authStateProvider).asData?.value;
    if (user == null) {
      _snack('Iniciá sesión para guardar direcciones');
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(addressRepositoryProvider);
      final created = await repo.create(
        userId: user.id,
        label: _label,
        reference: _refCtrl.text.trim(),
        lat: _lat,
        lng: _lng,
      );
      // Marcarla por defecto si el usuario lo eligió (atómico en la base).
      if (_makeDefault) await repo.setDefault(created.id);
      ref.invalidate(addressesProvider); // refresca la lista
      if (!mounted) return;
      _select(created); // setAddress + cierra el sheet
    } catch (_) {
      if (!mounted) return;
      _snack('No pudimos guardar la dirección');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // Marca una dirección existente como predeterminada.
  Future<void> _setDefault(Address a) async {
    try {
      await ref.read(addressRepositoryProvider).setDefault(a.id);
      ref.invalidate(addressesProvider);
    } catch (_) {
      _snack('No pudimos cambiar la predeterminada');
    }
  }

  // Elimina una dirección; si era la seleccionada, la limpia del checkout.
  Future<void> _delete(Address a) async {
    try {
      await ref.read(addressRepositoryProvider).delete(a.id);
      if (ref.read(checkoutProvider).address?.id == a.id) {
        ref.read(checkoutProvider.notifier).clearAddress();
      }
      ref.invalidate(addressesProvider);
    } catch (_) {
      _snack('No pudimos eliminar la dirección');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final selected = ref.watch(checkoutProvider).address;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.vertical(top: Radii.xxl),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(
              Space.s5, Space.s6, Space.s5, Space.s8),
          children: [
            Text('Dirección de entrega',
                style: AppType.h2.copyWith(color: p.textPrimary)),
            const SizedBox(height: Space.s5),
            if (!_adding) ...[
              ...ref.watch(addressesProvider).when(
                data: (list) => list.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: Space.s4),
                          child: Text('Todavía no tenés direcciones guardadas.',
                              style: AppType.body
                                  .copyWith(color: p.textSecondary)),
                        ),
                      ]
                    : [
                        for (final a in list)
                          _AddressTile(
                            address: a,
                            selected: selected?.id == a.id,
                            onTap: () => _select(a),
                            onSetDefault:
                                a.isDefault ? null : () => _setDefault(a),
                            onDelete: () => _delete(a),
                          ),
                      ],
                loading: () => const [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: Space.s6),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (_, __) => [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.s4),
                    child: Text('No pudimos cargar tus direcciones.',
                        style: AppType.body.copyWith(color: p.danger)),
                  ),
                ],
              ),
              const SizedBox(height: Space.s4),
              SendaButton(
                'Agregar nueva dirección',
                variant: SendaButtonVariant.outline,
                icon: Icons.add_location_alt_outlined,
                onPressed: () => setState(() => _adding = true),
              ),
            ] else ...[
              // Etiqueta
              Text('ETIQUETA',
                  style: AppType.overline.copyWith(color: p.textMuted)),
              const SizedBox(height: Space.s2),
              Wrap(
                spacing: Space.s2,
                children: ['Casa', 'Trabajo', 'Otro'].map((l) {
                  final active = _label == l;
                  return ChoiceChip(
                    label: Text(l),
                    selected: active,
                    onSelected: (_) => setState(() => _label = l),
                    showCheckmark: false,
                    labelStyle: AppType.label.copyWith(
                        color: active ? p.onPrimary : p.textSecondary),
                    selectedColor: p.primary,
                    backgroundColor: p.surfaceAlt,
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
              const SizedBox(height: Space.s5),
              // GPS
              InkWell(
                onTap: _locating ? null : _useGps,
                borderRadius: Radii.brMd,
                child: Container(
                  padding: const EdgeInsets.all(Space.s4),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: Radii.brMd,
                    border: Border.all(
                        color: _lat != null ? p.success : p.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                          _lat != null
                              ? Icons.check_circle_rounded
                              : Icons.my_location_rounded,
                          color: _lat != null ? p.success : p.primary),
                      const SizedBox(width: Space.s3),
                      Expanded(
                        child: Text(
                          _locating
                              ? 'Obteniendo ubicación…'
                              : _lat != null
                                  ? 'Ubicación tomada por GPS'
                                  : 'Usar mi ubicación actual (GPS)',
                          style: AppType.bodyL.copyWith(color: p.textPrimary),
                        ),
                      ),
                      if (_locating)
                        const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Space.s4),
              // Mapa: ver/ajustar el punto exacto de entrega.
              LocationPickerMap(
                lat: _lat,
                lng: _lng,
                onPicked: (pt) => setState(() {
                  _lat = pt.latitude;
                  _lng = pt.longitude;
                }),
              ),
              const SizedBox(height: 6),
              Text('Tocá el mapa para marcar dónde entregar.',
                  style: AppType.caption.copyWith(color: p.textMuted)),
              const SizedBox(height: Space.s5),
              // Señas (obligatorio en Los Santos)
              Row(
                children: [
                  Text('SEÑAS / REFERENCIA',
                      style: AppType.overline.copyWith(color: p.textMuted)),
                  const SizedBox(width: Space.s2),
                  Text('· obligatorio',
                      style: AppType.caption.copyWith(color: p.danger)),
                ],
              ),
              const SizedBox(height: Space.s2),
              TextField(
                controller: _refCtrl,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Ej. 100m sur de la iglesia, casa portón verde',
                  fillColor: p.surfaceAlt,
                ),
              ),
              const SizedBox(height: Space.s3),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _makeDefault,
                onChanged: (v) => setState(() => _makeDefault = v),
                activeThumbColor: p.primary,
                title: Text('Usar como predeterminada',
                    style: AppType.bodyL.copyWith(color: p.textPrimary)),
              ),
              const SizedBox(height: Space.s4),
              Row(
                children: [
                  Expanded(
                    child: SendaButton('Cancelar',
                        variant: SendaButtonVariant.ghost,
                        onPressed: () => setState(() => _adding = false)),
                  ),
                  const SizedBox(width: Space.s3),
                  Expanded(
                    flex: 2,
                    child: SendaButton('Guardar y usar',
                        loading: _saving, onPressed: _saveNew),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  final Address address;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onSetDefault; // null si ya es la predeterminada
  final VoidCallback onDelete;
  const _AddressTile({
    required this.address,
    required this.selected,
    required this.onTap,
    required this.onSetDefault,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return InkWell(
      onTap: onTap,
      borderRadius: Radii.brLg,
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.s3),
        padding: const EdgeInsets.fromLTRB(Space.s4, Space.s4, Space.s2, Space.s4),
        decoration: BoxDecoration(
          color: selected ? SendaColors.forest50 : p.surface,
          borderRadius: Radii.brLg,
          border: Border.all(color: selected ? p.primary : p.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
                address.label == 'Trabajo'
                    ? Icons.work_outline_rounded
                    : Icons.home_outlined,
                color: p.primary),
            const SizedBox(width: Space.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(address.label,
                          style: AppType.label
                              .copyWith(color: p.textPrimary, fontSize: 15)),
                      if (address.isDefault) ...[
                        const SizedBox(width: Space.s2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: Space.s2, vertical: 2),
                          decoration: BoxDecoration(
                              color: SendaColors.forest100,
                              borderRadius: Radii.brSm),
                          child: Text('Predeterminada',
                              style: AppType.caption.copyWith(
                                  color: SendaColors.forest700,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                      if (address.hasGps) ...[
                        const SizedBox(width: Space.s2),
                        Icon(Icons.gps_fixed_rounded,
                            size: 13, color: p.success),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(address.reference,
                      style: AppType.caption.copyWith(color: p.textSecondary)),
                ],
              ),
            ),
            if (selected)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(Icons.check_circle_rounded,
                    color: p.primary, size: 20),
              ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: p.textMuted, size: 20),
              onSelected: (v) {
                if (v == 'default') onSetDefault?.call();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                if (onSetDefault != null)
                  const PopupMenuItem(
                      value: 'default',
                      child: Text('Marcar como predeterminada')),
                const PopupMenuItem(
                    value: 'delete', child: Text('Eliminar')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
