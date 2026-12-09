import 'package:flutter/foundation.dart';

import '../../data/models/favorito.dart';
import '../../data/models/reporte.dart';
import '../../data/repositories/favorito_repository.dart';

class FavoritosViewModel extends ChangeNotifier {
  FavoritosViewModel(this._repo);

  final FavoritoRepository _repo;

  List<Favorito> _favoritos = [];
  bool _cargando = false;
  String? _error;

  List<Favorito> get favoritos => _favoritos;
  bool get cargando => _cargando;
  String? get error => _error;

  bool esFavorito(String reporteId) =>
      _favoritos.any((f) => f.reporteId == reporteId);

  Future<void> cargar(String usuarioId) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _favoritos = await _repo.obtenerFavoritos(usuarioId);
    } catch (_) {
      _error = 'No se pudieron leer los favoritos guardados.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Marca o desmarca un reporte. Devuelve true si quedó como favorito.
  Future<bool> alternar(Reporte reporte, String usuarioId) async {
    _error = null;
    final eraFavorito = esFavorito(reporte.id);
    try {
      if (eraFavorito) {
        await _repo.eliminar(usuarioId, reporte.id);
      } else {
        await _repo.guardar(Favorito.desdeReporte(reporte, usuarioId));
      }
      _favoritos = await _repo.obtenerFavoritos(usuarioId);
    } catch (_) {
      _error = 'No se pudo actualizar el favorito.';
    }
    notifyListeners();
    return esFavorito(reporte.id);
  }

  /// Quita un favorito usando solo su id (funciona sin conexión).
  Future<void> quitar(String usuarioId, String reporteId) async {
    _error = null;
    try {
      await _repo.eliminar(usuarioId, reporteId);
      _favoritos = await _repo.obtenerFavoritos(usuarioId);
    } catch (_) {
      _error = 'No se pudo quitar el favorito.';
    }
    notifyListeners();
  }

  /// Al cerrar sesión se limpian los favoritos en memoria.
  void limpiar() {
    _favoritos = [];
    notifyListeners();
  }
}
