import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../data/services/ubicacion_service.dart';
import 'mapa_osm.dart';

/// Permite fijar la ubicación del problema: con el GPS del dispositivo
/// o tocando un punto del mapa.
class SelectorUbicacion extends StatefulWidget {
  const SelectorUbicacion({
    super.key,
    required this.valor,
    required this.alCambiar,
    this.errorTexto,
  });

  final Coordenadas? valor;
  final ValueChanged<Coordenadas> alCambiar;
  final String? errorTexto;

  @override
  State<SelectorUbicacion> createState() => _SelectorUbicacionState();
}

class _SelectorUbicacionState extends State<SelectorUbicacion> {
  final _mapa = MapController();
  bool _buscando = false;

  Future<void> _usarGps() async {
    setState(() => _buscando = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final c =
          await context.read<UbicacionService>().obtenerUbicacionActual();
      widget.alCambiar(c);
      _mapa.move(LatLng(c.latitud, c.longitud), 17);
    } on UbicacionException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.mensaje)));
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.valor;
    final t = Theme.of(context);
    final punto = v == null ? null : LatLng(v.latitud, v.longitud);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Ubicación del problema', style: t.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          v == null
              ? 'Toca el mapa para marcar el lugar o usa tu GPS.'
              : 'Lat ${v.latitud.toStringAsFixed(5)}, '
                  'Lng ${v.longitud.toStringAsFixed(5)}',
          style: t.textTheme.bodySmall?.copyWith(
            color: widget.errorTexto != null ? t.colorScheme.error : null,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 220,
            child: MapaOsm(
              controller: _mapa,
              centro: punto ??
                  const LatLng(
                      AppConstants.latitudInicial, AppConstants.longitudInicial),
              zoom: 15,
              alTocar: (p) => widget.alCambiar(Coordenadas(p.latitude, p.longitude)),
              marcadores: [
                if (punto != null)
                  Marker(
                    point: punto,
                    width: 40,
                    height: 40,
                    alignment: Alignment.topCenter,
                    child: Icon(Icons.location_on,
                        size: 40, color: t.colorScheme.error),
                  ),
              ],
            ),
          ),
        ),
        if (widget.errorTexto != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12),
            child: Text(widget.errorTexto!,
                style: t.textTheme.bodySmall
                    ?.copyWith(color: t.colorScheme.error)),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _buscando ? null : _usarGps,
          icon: _buscando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.gps_fixed),
          label: Text(_buscando ? 'Buscando señal GPS…' : 'Usar mi ubicación'),
        ),
      ],
    );
  }
}
