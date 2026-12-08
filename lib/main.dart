import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/reporte_repository.dart';
import 'ui/viewmodels/auth_viewmodel.dart';
import 'ui/viewmodels/reportes_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Tarea 1: repositorios en memoria. En la Tarea 2 se reemplazan por
  // FirebaseAuthRepository / FirestoreReporteRepository sin tocar las vistas.
  final AuthRepository authRepository = FakeAuthRepository();
  final ReporteRepository reporteRepository = InMemoryReporteRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel(authRepository)),
        ChangeNotifierProvider(
          create: (_) => ReportesViewModel(reporteRepository),
        ),
      ],
      child: const ReportaCiudadApp(),
    ),
  );
}
