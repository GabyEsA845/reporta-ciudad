import 'package:flutter_test/flutter_test.dart';
import 'package:reporta_ciudad/core/constants/app_constants.dart';
import 'package:reporta_ciudad/data/models/reporte.dart';

void main() {
  test('Reporte se serializa y deserializa sin perder datos', () {
    final original = Reporte(
      id: '1',
      titulo: 'Bache',
      descripcion: 'Bache grande en la calle',
      categoria: CategoriaReporte.bache,
      latitud: -17.3935,
      longitud: -66.1570,
      usuarioId: 'u1',
      fecha: DateTime(2026, 12, 8),
    );
    final copia = Reporte.fromMap(original.toMap());
    expect(copia.titulo, original.titulo);
    expect(copia.categoria, CategoriaReporte.bache);
    expect(copia.latitud, original.latitud);
    expect(copia.fecha, original.fecha);
  });
}
