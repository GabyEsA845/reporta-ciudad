import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/favorito_repository.dart';
import 'data/repositories/imagen_repository.dart';
import 'data/repositories/reporte_repository.dart';
import 'data/services/ubicacion_service.dart';
import 'ui/viewmodels/auth_viewmodel.dart';
import 'ui/viewmodels/favoritos_viewmodel.dart';
import 'ui/viewmodels/reportes_viewmodel.dart';
import 'ui/views/config_error_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!AppConfig.firebaseConfigurado) {
    runApp(const ConfigErrorView());
    return;
  }

  await Firebase.initializeApp(options: AppConfig.firebaseOptions);

  final AuthRepository authRepository = FirebaseAuthRepository();
  final ReporteRepository reporteRepository = FirestoreReporteRepository();

  runApp(
    MultiProvider(
      providers: [
        Provider<UbicacionService>(create: (_) => GpsUbicacionService()),
        ChangeNotifierProvider(create: (_) => AuthViewModel(authRepository)),
        ChangeNotifierProvider(
          create: (_) => ReportesViewModel(
            reporteRepository,
            CloudinaryImagenRepository(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritosViewModel(SqliteFavoritoRepository()),
        ),
      ],
      child: const ReportaCiudadApp(),
    ),
  );
}
