import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/favoritos_viewmodel.dart';
import '../viewmodels/reportes_viewmodel.dart';
import '../widgets/categoria_estilo.dart';
import '../widgets/imagen_reporte.dart';

/// Pantalla principal: lista de reportes de la comunidad.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportesViewModel>().cargarReportes();
      context
          .read<FavoritosViewModel>()
          .cargar(context.read<AuthViewModel>().usuarioId!);
    });
  }

  Future<void> _cerrarSesion() async {
    context.read<FavoritosViewModel>().limpiar();
    await context.read<AuthViewModel>().cerrarSesion();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportesViewModel>();
    final auth = context.read<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Reportes'),
          subtitle: Text(auth.email ?? '', overflow: TextOverflow.ellipsis),
        ),
        actions: [
          IconButton(
            tooltip: 'Mapa',
            icon: const Icon(Icons.map),
            onPressed: () => context.push(AppRoutes.mapa),
          ),
          IconButton(
            tooltip: 'Favoritos',
            icon: const Icon(Icons.star),
            onPressed: () => context.push(AppRoutes.favoritos),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.nuevoReporte),
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Reportar'),
      ),
      body: RefreshIndicator(
        onRefresh: vm.cargarReportes,
        child: _buildBody(vm),
      ),
    );
  }

  Widget _buildBody(ReportesViewModel vm) {
    if (vm.cargando && vm.reportes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.error != null && vm.reportes.isEmpty) {
      return ListView(padding: const EdgeInsets.all(24), children: [
        const SizedBox(height: 80),
        const Icon(Icons.cloud_off, size: 56),
        const SizedBox(height: 12),
        Text(vm.error!, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Center(
          child: FilledButton.tonalIcon(
            onPressed: vm.cargarReportes,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => context.push(AppRoutes.favoritos),
            child: const Text('Ver mis favoritos guardados'),
          ),
        ),
      ]);
    }
    if (vm.reportes.isEmpty) {
      return ListView(children: const [
        SizedBox(height: 120),
        Center(child: Text('Aún no hay reportes. ¡Crea el primero!')),
      ]);
    }
    final lista = ListView.separated(
      itemCount: vm.reportes.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final r = vm.reportes[i];
        return ListTile(
          leading: r.imagenUrl == null
              ? CategoriaAvatar(r.categoria, radio: 24)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: ImagenReporte(url: r.imagenUrl, ancho: 96, alto: 96),
                  ),
                ),
          title: Text(r.titulo),
          subtitle: Row(children: [
            Icon(r.categoria.icono, size: 14, color: r.categoria.color),
            const SizedBox(width: 4),
            Text(r.categoria.etiqueta),
          ]),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.detalle(r.id)),
        );
      },
    );
    if (vm.error == null) return lista;
    // Hay datos anteriores pero la última actualización falló.
    return Column(children: [
      MaterialBanner(
        leading: const Icon(Icons.wifi_off),
        content: Text(vm.error!),
        actions: [
          TextButton(
              onPressed: vm.cargarReportes, child: const Text('Reintentar')),
        ],
      ),
      Expanded(child: lista),
    ]);
  }
}
