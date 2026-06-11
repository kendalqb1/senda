// Senda — Mapa para ver/ajustar el punto de entrega (OpenStreetMap, sin API key).
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:senda/theme/app_tokens.dart';

/// Centro por defecto: San Marcos de Tarrazú (Zona de los Santos).
const _losSantos = LatLng(9.6608, -84.0211);

class LocationPickerMap extends StatefulWidget {
  final double? lat;
  final double? lng;
  final ValueChanged<LatLng> onPicked;
  final double height;

  const LocationPickerMap({
    super.key,
    required this.onPicked,
    this.lat,
    this.lng,
    this.height = 180,
  });

  @override
  State<LocationPickerMap> createState() => _LocationPickerMapState();
}

class _LocationPickerMapState extends State<LocationPickerMap> {
  final _controller = MapController();

  LatLng? get _point =>
      (widget.lat != null && widget.lng != null)
          ? LatLng(widget.lat!, widget.lng!)
          : null;

  @override
  void didUpdateWidget(LocationPickerMap old) {
    super.didUpdateWidget(old);
    // Si cambió el punto (ej. por GPS), recentra el mapa.
    final pt = _point;
    if (pt != null && (old.lat != widget.lat || old.lng != widget.lng)) {
      _controller.move(pt, 16);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pt = _point;
    return ClipRRect(
      borderRadius: Radii.brMd,
      child: SizedBox(
        height: widget.height,
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: pt ?? _losSantos,
            initialZoom: pt != null ? 16 : 13,
            onTap: (_, latlng) => widget.onPicked(latlng),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
              userAgentPackageName: 'cr.abclabs.senda',
            ),
            if (pt != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: pt,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.location_on_rounded,
                        size: 40, color: SendaColors.forest700),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
