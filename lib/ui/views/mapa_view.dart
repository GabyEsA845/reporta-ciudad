import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../data/models/reporte.dart';
import '../viewmodels/reportes_viewmodel.dart';
import '../widgets/categoria_estilo.dart';
import '../widgets/mapa_osm.dart';

/// Mapa OSM con un marcador por cada reporte de la comunidad.
/// Al tocar un marcador se muestra un resumen y se puede abrir el detalle.
class MapaView extends StatefulWidget {
  const MapaView({super.key});

  @override
  State<MapaView> createState() => _MapaViewState();
}

class _MapaViewState extends State<MapaView> {
  final _mapa = MapController();
  static const _cochabamba =
      LatLng(AppConstants.latitudInicial, AppConstants.longitudInicial);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<ReportesViewModel>();
      if (vm.reportes.isEmpty) vm.cargarReportes();
    });
  }

  void _mostrarResumen(Reporte r) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CategoriaAvatar(r.categoria),
                title: Text(r.titulo),
                subtitle: Text(r.categoria.etiqueta),
              ),
              Text(r.descripcion, maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: const Text('Ver detalle'),
                onPressed: () {
                  Navigator.pop(sheet);
                  context.push(AppRoutes.detalle(r.id));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Marker _marcador(Reporte r) => Marker(
        point: LatLng(r.latitud, r.longitud),
        width: 44,
        height: 44,
        alignment: Alignment.topCenter,
        child: GestureDetector(
          onTap: () => _mostrarResumen(r),
          child: Tooltip(
            message: r.titulo,
            child: Icon(Icons.location_on, size: 44, color: r.categoria.color),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportesViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa de reportes (${vm.reportes.length})'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: vm.cargando ? null : vm.cargarReportes,
          ),
        ],
      ),
      body: Stack(
        children: [
          MapaOsm(
            controller: _mapa,
            centro: _cochabamba,
            zoom: 14,
            pantallaCompleta: true,
            marcadores: vm.reportes.map(_marcador).toList(),
          ),
          if (vm.cargando) const LinearProgressIndicator(),
          if (vm.error != null)
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: Material(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
                child: ListTile(
                  leading: const Icon(Icons.wifi_off),
                  title: Text(vm.error!),
                  trailing: TextButton(
                    onPressed: vm.cargarReportes,
                    child: const Text('Reintentar'),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Centrar en Cochabamba',
        onPressed: () => _mapa.move(_cochabamba, 14),
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
