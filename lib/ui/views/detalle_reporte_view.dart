import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/reportes_viewmodel.dart';

class DetalleReporteView extends StatelessWidget {
  const DetalleReporteView({super.key, required this.reporteId});

  final String reporteId;

  @override
  Widget build(BuildContext context) {
    final r = context.watch<ReportesViewModel>().buscarPorId(reporteId);
    if (r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('El reporte no existe.')),
      );
    }
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 200,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Center(child: Icon(Icons.image, size: 64)),
          ),
          const SizedBox(height: 16),
          Text(r.titulo, style: t.headlineSmall),
          const SizedBox(height: 8),
          Chip(label: Text(r.categoria.etiqueta)),
          const SizedBox(height: 8),
          Text(r.descripcion, style: t.bodyLarge),
          const SizedBox(height: 16),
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
