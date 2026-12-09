import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reporta_ciudad/data/repositories/auth_repository.dart';
import 'package:reporta_ciudad/data/repositories/imagen_repository.dart';
import 'package:reporta_ciudad/data/repositories/reporte_repository.dart';
import 'package:reporta_ciudad/data/services/ubicacion_service.dart';
import 'package:reporta_ciudad/ui/viewmodels/auth_viewmodel.dart';
import 'package:reporta_ciudad/ui/viewmodels/reportes_viewmodel.dart';
import 'package:reporta_ciudad/ui/views/nuevo_reporte_view.dart';

void main() {
  testWidgets('el formulario no se envía si faltan datos o ubicación',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final repo = InMemoryReporteRepository();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => AuthViewModel(FakeAuthRepository())),
        ChangeNotifierProvider(
            create: (_) => ReportesViewModel(repo, FakeImagenRepository())),
        Provider<UbicacionService>(
            create: (_) =>
                FakeUbicacionService(const Coordenadas(-17.39, -66.15))),
      ],
      child: const MaterialApp(home: NuevoReporteView()),
    ));

    await tester.tap(find.text('Publicar reporte'));
    await tester.pump();

    expect(find.text('El título debe tener al menos 5 caracteres.'),
        findsOneWidget);
    expect(find.text('Describe el problema (mínimo 10 caracteres).'),
        findsOneWidget);
    expect(find.text('Marca la ubicación del problema.'), findsOneWidget);
    expect(await repo.obtenerReportes(), isEmpty);

    // Con el GPS (falso) se fija la ubicación y desaparece el error.
    await tester.tap(find.text('Usar mi ubicación'));
    await tester.pumpAndSettle();
    expect(find.text('Marca la ubicación del problema.'), findsNothing);
    expect(find.textContaining('Lat -17.39000'), findsOneWidget);
  });
}
