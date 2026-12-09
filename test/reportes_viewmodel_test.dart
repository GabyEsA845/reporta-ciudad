import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reporta_ciudad/core/constants/app_constants.dart';
import 'package:reporta_ciudad/data/repositories/imagen_repository.dart';
import 'package:reporta_ciudad/data/repositories/reporte_repository.dart';
import 'package:reporta_ciudad/ui/viewmodels/reportes_viewmodel.dart';

Future<bool> _crear(ReportesViewModel vm, {File? foto}) => vm.crearReporte(
      titulo: 'Bache en la avenida',
      descripcion: 'Bache grande frente al mercado',
      categoria: CategoriaReporte.bache,
      latitud: -17.3890,
      longitud: -66.1568,
      usuarioId: 'u1',
      foto: foto,
    );

void main() {
  test('crear un reporte lo agrega a la lista con id y ubicación', () async {
    final vm =
        ReportesViewModel(InMemoryReporteRepository(), FakeImagenRepository());
    expect(await _crear(vm), isTrue);
    expect(vm.reportes, hasLength(1));
    final r = vm.buscarPorId(vm.reportes.first.id)!;
    expect(r.id, isNotEmpty);
    expect(r.titulo, 'Bache en la avenida');
    expect(r.latitud, -17.3890);
    expect(r.longitud, -66.1568);
    expect(r.imagenUrl, isNull);
  });

  test('con foto, primero la sube y guarda la URL de Cloudinary', () async {
    final imagenes = FakeImagenRepository();
    final vm = ReportesViewModel(InMemoryReporteRepository(), imagenes);
    expect(await _crear(vm, foto: File('foto.jpg')), isTrue);
    expect(imagenes.subidas, 1);
    expect(vm.reportes.first.imagenUrl, startsWith('https://res.cloudinary.com'));
  });

  test('si la foto no se sube, el reporte no se guarda y hay mensaje',
      () async {
    final vm = ReportesViewModel(
        InMemoryReporteRepository(), FakeImagenRepository(falla: true));
    expect(await _crear(vm, foto: File('foto.jpg')), isFalse);
    expect(vm.reportes, isEmpty);
    expect(vm.error, contains('El reporte no se guardó'));
    expect(vm.guardando, isFalse);
  });

  test('sin conexión el reporte queda pendiente y se avisa, sin error',
      () async {
    final vm = ReportesViewModel(_RepoSinConexion(), FakeImagenRepository());
    expect(await _crear(vm), isTrue);
    expect(vm.error, isNull);
    expect(vm.aviso, contains('se publicará automáticamente'));
  });

  test('un error del repositorio se muestra como mensaje', () async {
    final vm = ReportesViewModel(_RepoConError(), FakeImagenRepository());
    await vm.cargarReportes();
    expect(vm.cargando, isFalse);
    expect(vm.error, 'Sin conexión');
  });

  test('miniaturaCloudinary agrega la transformación de tamaño', () {
    expect(
      miniaturaCloudinary(
          'https://res.cloudinary.com/demo/image/upload/v1/a.jpg',
          ancho: 100,
          alto: 80),
      'https://res.cloudinary.com/demo/image/upload/c_fill,w_100,h_80,q_auto,f_auto/v1/a.jpg',
    );
  });
}

class _RepoConError implements ReporteRepository {
  @override
  Future<List<Never>> obtenerReportes() async =>
      throw ReporteException('Sin conexión');

  @override
  Future<String> crearReporte(_) async =>
      throw ReporteException('Sin conexión');
}

class _RepoSinConexion extends InMemoryReporteRepository {
  @override
  Future<String> crearReporte(reporte) async =>
      throw ReportePendienteException('pendiente-1');
}
