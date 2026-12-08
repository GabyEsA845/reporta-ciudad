import 'package:go_router/go_router.dart';

import '../../ui/viewmodels/auth_viewmodel.dart';
import '../../ui/views/detalle_reporte_view.dart';
import '../../ui/views/favoritos_view.dart';
import '../../ui/views/home_view.dart';
import '../../ui/views/login_view.dart';
import '../../ui/views/mapa_view.dart';
import '../../ui/views/nuevo_reporte_view.dart';

/// Nombres de rutas centralizados para evitar strings sueltos.
abstract class AppRoutes {
  static const login = '/login';
  static const home = '/';
  static const nuevoReporte = '/reportes/nuevo';
  static const detalleReporte = '/reportes/:id';
  static const mapa = '/mapa';
  static const favoritos = '/favoritos';

  static String detalle(String id) => '/reportes/$id';
}

GoRouter createAppRouter(AuthViewModel auth) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: auth,
    // Acceso protegido: sin sesión solo se puede ver /login.
    redirect: (context, state) {
      final enLogin = state.matchedLocation == AppRoutes.login;
      if (!auth.isLoggedIn) return enLogin ? null : AppRoutes.login;
      if (enLogin) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeView(),
      ),
      GoRoute(
        path: AppRoutes.nuevoReporte,
        builder: (context, state) => const NuevoReporteView(),
      ),
      GoRoute(
        path: AppRoutes.detalleReporte,
        builder: (context, state) =>
            DetalleReporteView(reporteId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.mapa,
        builder: (context, state) => const MapaView(),
      ),
      GoRoute(
        path: AppRoutes.favoritos,
        builder: (context, state) => const FavoritosView(),
      ),
    ],
  );
}
