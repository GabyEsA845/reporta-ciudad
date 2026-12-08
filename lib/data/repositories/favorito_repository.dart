import 'package:sqflite/sqflite.dart';

import '../models/favorito.dart';
import '../services/local_database.dart';

/// Contrato para los favoritos guardados en el dispositivo.
abstract class FavoritoRepository {
  Future<List<Favorito>> obtenerFavoritos(String usuarioId);
  Future<void> guardar(Favorito favorito);
  Future<void> eliminar(String usuarioId, String reporteId);
}

/// Implementación con SQLite (sqflite), tabla `favoritos`.
class SqliteFavoritoRepository implements FavoritoRepository {
  Future<Database> get _db => LocalDatabase.instancia;

  @override
  Future<List<Favorito>> obtenerFavoritos(String usuarioId) async {
    final filas = await (await _db).query(
      'favoritos',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'guardado_en DESC',
    );
    return filas.map(Favorito.fromRow).toList();
  }

  @override
  Future<void> guardar(Favorito favorito) async {
    await (await _db).insert(
      'favoritos',
      favorito.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> eliminar(String usuarioId, String reporteId) async {
    await (await _db).delete(
      'favoritos',
      where: 'usuario_id = ? AND id = ?',
      whereArgs: [usuarioId, reporteId],
    );
  }
}

/// Implementación en memoria, usada en las pruebas unitarias.
class InMemoryFavoritoRepository implements FavoritoRepository {
  final List<Favorito> _favoritos = [];

  @override
  Future<List<Favorito>> obtenerFavoritos(String usuarioId) async =>
      _favoritos.where((f) => f.usuarioId == usuarioId).toList();

  @override
  Future<void> guardar(Favorito favorito) async {
    await eliminar(favorito.usuarioId, favorito.reporteId);
    _favoritos.add(favorito);
  }

  @override
  Future<void> eliminar(String usuarioId, String reporteId) async =>
      _favoritos.removeWhere(
          (f) => f.usuarioId == usuarioId && f.reporteId == reporteId);
}
