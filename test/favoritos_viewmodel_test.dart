import 'package:flutter_test/flutter_test.dart';
import 'package:reporta_ciudad/core/constants/app_constants.dart';
import 'package:reporta_ciudad/data/models/reporte.dart';
import 'package:reporta_ciudad/data/repositories/favorito_repository.dart';
import 'package:reporta_ciudad/ui/viewmodels/favoritos_viewmodel.dart';

void main() {
  final reporte = Reporte(
    id: 'r1',
    titulo: 'Luminaria apagada',
    descripcion: 'Poste sin luz en la esquina',
    categoria: CategoriaReporte.alumbrado,
    latitud: -17.39,
    longitud: -66.15,
    usuarioId: 'autor',
    fecha: DateTime(2026, 12, 9),
  );

  test('alternar marca y desmarca un favorito', () async {
    final vm = FavoritosViewModel(InMemoryFavoritoRepository());
    expect(await vm.alternar(reporte, 'u1'), isTrue);
    expect(vm.esFavorito('r1'), isTrue);
    expect(await vm.alternar(reporte, 'u1'), isFalse);
    expect(vm.favoritos, isEmpty);
  });

  test('los favoritos son independientes por usuario', () async {
    final repo = InMemoryFavoritoRepository();
    final vm = FavoritosViewModel(repo);
    await vm.alternar(reporte, 'u1');
    await vm.cargar('u2');
    expect(vm.favoritos, isEmpty);
    await vm.cargar('u1');
    expect(vm.favoritos.single.titulo, 'Luminaria apagada');
  });

  test('quitar funciona solo con el id (sin conexión a la nube)', () async {
    final vm = FavoritosViewModel(InMemoryFavoritoRepository());
    await vm.alternar(reporte, 'u1');
    await vm.quitar('u1', 'r1');
    expect(vm.favoritos, isEmpty);
    expect(vm.error, isNull);
  });
}
