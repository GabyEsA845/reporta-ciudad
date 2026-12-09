import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Mapa base de OpenStreetMap con la atribución obligatoria visible.
/// Se usa en la pantalla del mapa y para elegir la ubicación de un reporte.
class MapaOsm extends StatelessWidget {
  const MapaOsm({
    super.key,
    required this.centro,
    this.zoom = 15,
    this.marcadores = const [],
    this.alTocar,
    this.controller,
    this.interactivo = true,
    this.pantallaCompleta = false,
  });

  final LatLng centro;
  final double zoom;
  final List<Marker> marcadores;
  final void Function(LatLng punto)? alTocar;
  final MapController? controller;
  final bool interactivo;

  /// Si el mapa llega al borde inferior de la pantalla, la atribución se
  /// separa de la barra de navegación del sistema.
  final bool pantallaCompleta;

  static const _paquete = 'com.reportaciudad.reporta_ciudad';

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: centro,
        initialZoom: zoom,
        minZoom: 3,
        maxZoom: 19,
        onTap: alTocar == null ? null : (_, punto) => alTocar!(punto),
        interactionOptions: InteractionOptions(
          flags: interactivo ? InteractiveFlag.all : InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: _paquete,
        ),
        MarkerLayer(markers: marcadores),
        SafeArea(
          top: false,
          bottom: pantallaCompleta,
          child: SimpleAttributionLayer(
            builder: (_) => const Text('© OpenStreetMap contributors'),
          ),
        ),
      ],
    );
  }
}
