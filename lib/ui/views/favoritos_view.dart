import 'package:flutter/material.dart';

/// Reportes marcados como favoritos (SQLite local). Se implementa en el día 3.
class FavoritosView extends StatelessWidget {
  const FavoritosView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: const Center(
        child: Text('Aquí se listarán los reportes guardados localmente.'),
      ),
    );
  }
}
