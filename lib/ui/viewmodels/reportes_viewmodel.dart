import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/reporte.dart';
import '../../data/repositories/reporte_repository.dart';

class ReportesViewModel extends ChangeNotifier {
  ReportesViewModel(this._repo);

  final ReporteRepository _repo;

  List<Reporte> _reportes = [];
  bool _cargando = false;
  bool _guardando = false;
  String? _error;

  List<Reporte> get reportes => _reportes;
  bool get cargando => _cargando;
  bool get guardando => _guardando;
  String? get error => _error;

  Reporte? buscarPorId(String id) {
    for (final r in _reportes) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> cargarReportes() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _reportes = await _repo.obtenerReportes();
    } on ReporteException catch (e) {
      _error = e.mensaje;
    } catch (_) {
      _error = 'No se pudieron cargar los reportes.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> crearReporte({
    required String titulo,
    required String descripcion,
    required CategoriaReporte categoria,
    required String usuarioId,
  }) async {
    _guardando = true;
    _error = null;
    notifyListeners();
    try {
      // Tarea 4 del backlog: coordenadas reales (GPS / mapa) y foto Cloudinary.
      final reporte = Reporte(
        id: '', // lo asigna el repositorio (id del documento en Firestore)
        titulo: titulo.trim(),
        descripcion: descripcion.trim(),
        categoria: categoria,
        latitud: AppConstants.latitudInicial,
        longitud: AppConstants.longitudInicial,
        usuarioId: usuarioId,
        fecha: DateTime.now(),
      );
      await _repo.crearReporte(reporte);
      await cargarReportes();
      return true;
    } on ReporteException catch (e) {
      _error = e.mensaje;
      return false;
    } catch (_) {
      _error = 'No se pudo guardar el reporte.';
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}
