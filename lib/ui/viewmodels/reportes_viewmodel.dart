import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/reporte.dart';
import '../../data/repositories/imagen_repository.dart';
import '../../data/repositories/reporte_repository.dart';

class ReportesViewModel extends ChangeNotifier {
  ReportesViewModel(this._repo, this._imagenes);

  final ReporteRepository _repo;
  final ImagenRepository _imagenes;

  /// Si la app tiene configurada la subida de fotos.
  bool get fotosDisponibles => _imagenes.disponible;

  List<Reporte> _reportes = [];
  bool _cargando = false;
  bool _guardando = false;
  String? _etapa;
  String? _aviso;
  String? _error;

  List<Reporte> get reportes => _reportes;
  bool get cargando => _cargando;
  bool get guardando => _guardando;

  /// Texto del paso actual mientras se guarda ("Subiendo foto…").
  String? get etapa => _etapa;

  /// Mensaje informativo tras guardar (por ejemplo, pendiente de sincronizar).
  String? get aviso => _aviso;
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
    required double latitud,
    required double longitud,
    required String usuarioId,
    File? foto,
  }) async {
    _guardando = true;
    _error = null;
    _aviso = null;
    notifyListeners();
    try {
      String? imagenUrl;
      if (foto != null) {
        _etapa = 'Subiendo foto…';
        notifyListeners();
        imagenUrl = await _imagenes.subirImagen(foto);
      }
      _etapa = 'Guardando reporte…';
      notifyListeners();
      final reporte = Reporte(
        id: '', // lo asigna el repositorio (id del documento en Firestore)
        titulo: titulo.trim(),
        descripcion: descripcion.trim(),
        categoria: categoria,
        latitud: latitud,
        longitud: longitud,
        usuarioId: usuarioId,
        fecha: DateTime.now(),
        imagenUrl: imagenUrl,
      );
      await _repo.crearReporte(reporte);
      await cargarReportes();
      return true;
    } on ReportePendienteException {
      _aviso = 'Sin conexión: el reporte se guardó en el teléfono y se '
          'publicará automáticamente al volver la red.';
      await cargarReportes(); // la caché local ya lo incluye
      return true;
    } on ReporteException catch (e) {
      _error = e.mensaje;
      return false;
    } on ImagenException catch (e) {
      _error = '${e.mensaje} El reporte no se guardó.';
      return false;
    } catch (_) {
      _error = 'No se pudo guardar el reporte.';
      return false;
    } finally {
      _guardando = false;
      _etapa = null;
      notifyListeners();
    }
  }
}
