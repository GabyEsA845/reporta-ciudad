import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/favoritos_viewmodel.dart';
import '../viewmodels/reportes_viewmodel.dart';
import '../widgets/categoria_estilo.dart';
import '../widgets/imagen_reporte.dart';
import '../widgets/mapa_osm.dart';

class DetalleReporteView extends StatelessWidget {
  const DetalleReporteView({super.key, required this.reporteId});

  final String reporteId;

  @override
  Widget build(BuildContext context) {
    final r = context.watch<ReportesViewModel>().buscarPorId(reporteId);
    final favoritos = context.watch<FavoritosViewModel>();

    if (r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('El reporte no existe.')),
      );
    }

    final esFavorito = favoritos.esFavorito(r.id);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [
          IconButton(
            tooltip: esFavorito ? 'Quitar de favoritos' : 'Guardar en favoritos',
            icon: Icon(esFavorito ? Icons.star : Icons.star_border),
            onPressed: () async {
              final usuarioId = context.read<AuthViewModel>().usuarioId!;
              final messenger = ScaffoldMessenger.of(context);
              final ahora = await favoritos.alternar(r, usuarioId);
              messenger.showSnackBar(SnackBar(
                content: Text(favoritos.error ??
                    (ahora
                        ? 'Guardado en favoritos (disponible sin conexión).'
                        : 'Quitado de favoritos.')),
              ));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 240,
              child: ImagenReporte(
                url: r.imagenUrl,
                icono: Icons.no_photography_outlined,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(r.titulo, style: t.headlineSmall),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              avatar: Icon(r.categoria.icono, color: r.categoria.color),
              label: Text(r.categoria.etiqueta),
            ),
          ),
          const SizedBox(height: 8),
          Text(r.descripcion, style: t.bodyLarge),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 180,
              child: MapaOsm(
                centro: LatLng(r.latitud, r.longitud),
                zoom: 16,
                interactivo: false,
                marcadores: [
                  Marker(
                    point: LatLng(r.latitud, r.longitud),
                    width: 40,
                    height: 40,
                    alignment: Alignment.topCenter,
                    child: Icon(Icons.location_on,
                        size: 40, color: r.categoria.color),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ubicación: ${r.latitud.toStringAsFixed(5)}, '
            '${r.longitud.toStringAsFixed(5)}',
            style: t.bodySmall,
          ),
          Text(
            'Fecha: ${r.fecha.day}/${r.fecha.month}/${r.fecha.year}',
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }
}
