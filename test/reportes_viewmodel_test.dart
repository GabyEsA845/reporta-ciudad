import 'package:flutter_test/flutter_test.dart';
import 'package:reporta_ciudad/core/constants/app_constants.dart';
import 'package:reporta_ciudad/data/repositories/reporte_repository.dart';
import 'package:reporta_ciudad/ui/viewmodels/reportes_viewmodel.dart';

void main() {
  test('crear un reporte lo agrega a la lista con id asignado', () async {
    final vm = ReportesViewModel(InMemoryReporteRepository());
    final ok = await vm.crearReporte(
      titulo: 'Bache en la avenida',
      descripcion: 'Bache grande frente al mercado',
      categoria: CategoriaReporte.bache,
      usuarioId: 'u1',
    );
    expect(ok, isTrue);
    expect(vm.reportes, hasLength(1));
    expect(vm.reportes.first.id, isNotEmpty);
    expect(vm.buscarPorId(vm.reportes.first.id)?.titulo, 'Bache en la avenida');
  });

  test('un error del repositorio se muestra como mensaje', () async {
    final vm = ReportesViewModel(_RepoConError());
    await vm.cargarReportes();
    expect(vm.cargando, isFalse);
    expect(vm.error, 'Sin conexión');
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
