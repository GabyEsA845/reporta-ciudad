import 'package:flutter/material.dart';

/// Mapa de reportes (OSM + flutter_map). Se implementa en el día 4.
class MapaView extends StatelessWidget {
  const MapaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de reportes')),
      body: const Center(
        child: Text('Aquí irá el mapa OSM con los marcadores de reportes.'),
      ),
    );
  }
}
