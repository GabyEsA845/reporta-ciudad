import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/favoritos_viewmodel.dart';
import '../viewmodels/reportes_viewmodel.dart';

/// Reportes marcados como favoritos, leídos desde SQLite (funciona sin red).
class FavoritosView extends StatelessWidget {
  const FavoritosView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritosViewModel>();
    final usuarioId = context.read<AuthViewModel>().usuarioId!;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: Builder(builder: (context) {
        if (vm.cargando) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.error != null) {
          return Center(child: Text(vm.error!));
        }
        if (vm.favoritos.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aún no tienes favoritos.\n'
                'Abre un reporte y toca la estrella para guardarlo.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.separated(
          itemCount: vm.favoritos.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final f = vm.favoritos[i];
            final enLinea =
                context.read<ReportesViewModel>().buscarPorId(f.reporteId);
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.star)),
              title: Text(f.titulo),
              subtitle: Text(
                '${f.categoria.etiqueta} · '
                '${f.latitud.toStringAsFixed(4)}, '
                '${f.longitud.toStringAsFixed(4)}',
              ),
              trailing: IconButton(
                tooltip: 'Quitar de favoritos',
                icon: const Icon(Icons.delete_outline),
                onPressed: enLinea == null
                    ? null
                    : () => vm.alternar(enLinea, usuarioId),
              ),
              onTap: enLinea == null
                  ? null
                  : () => context.push(AppRoutes.detalle(f.reporteId)),
            );
          },
        );
      }),
    );
  }
}
