import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../models/reporte.dart';

/// Contrato para guardar y consultar reportes en la nube.
abstract class ReporteRepository {
  Future<List<Reporte>> obtenerReportes();

  /// Guarda el reporte y devuelve el id asignado.
  Future<String> crearReporte(Reporte reporte);
}

/// El reporte quedó guardado en el dispositivo pero aún no llegó al
/// servidor (sin conexión). Firestore lo enviará solo al volver la red.
class ReportePendienteException implements Exception {
  ReportePendienteException(this.id);
  final String id;
}

class ReporteException implements Exception {
  ReporteException(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// Implementación con Cloud Firestore, en la colección `reportes`.
class FirestoreReporteRepository implements ReporteRepository {
  FirestoreReporteRepository([FirebaseFirestore? db])
      : _col = (db ?? FirebaseFirestore.instance).collection('reportes');

  final CollectionReference<Map<String, dynamic>> _col;

  @override
  Future<List<Reporte>> obtenerReportes() async {
    try {
      final snap = await _col
          .orderBy('fecha', descending: true)
          .get()
          .timeout(const Duration(seconds: 15));
      return snap.docs.map(_desdeDocumento).toList();
    } on FirebaseException catch (e) {
      throw ReporteException(_traducir(e.code));
    } on Exception {
      throw ReporteException(
          'No se pudieron cargar los reportes. Revisa tu conexión.');
    }
  }

  @override
  Future<String> crearReporte(Reporte reporte) async {
    try {
      final ref = _col.doc();
      try {
        await ref
            .set(_aDocumento(reporte))
            .timeout(const Duration(seconds: 15));
      } on TimeoutException {
        // Firestore ya lo guardó en su caché local y lo sincronizará luego;
        // no se debe volver a enviar para no duplicarlo.
        throw ReportePendienteException(ref.id);
      }
      return ref.id;
    } on ReportePendienteException {
      rethrow;
    } on FirebaseException catch (e) {
      throw ReporteException(_traducir(e.code));
    } on Exception {
      throw ReporteException(
          'No se pudo guardar el reporte. Revisa tu conexión.');
    }
  }

  static Map<String, dynamic> _aDocumento(Reporte r) => {
        'titulo': r.titulo,
        'descripcion': r.descripcion,
        'categoria': r.categoria.name,
        'latitud': r.latitud,
        'longitud': r.longitud,
        'imagenUrl': r.imagenUrl,
        'usuarioId': r.usuarioId,
        'fecha': Timestamp.fromDate(r.fecha),
      };

  static Reporte _desdeDocumento(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return Reporte(
      id: doc.id,
      titulo: d['titulo'] as String? ?? '',
      descripcion: d['descripcion'] as String? ?? '',
      categoria: CategoriaReporte.fromName(d['categoria'] as String? ?? ''),
      latitud: (d['latitud'] as num?)?.toDouble() ?? 0,
      longitud: (d['longitud'] as num?)?.toDouble() ?? 0,
      imagenUrl: d['imagenUrl'] as String?,
      usuarioId: d['usuarioId'] as String? ?? '',
      fecha: (d['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  static String _traducir(String code) => switch (code) {
        'permission-denied' =>
          'No tienes permiso para esta operación. Inicia sesión de nuevo.',
        'unavailable' => 'El servidor no está disponible. Revisa tu conexión.',
        'unauthenticated' => 'Tu sesión expiró. Inicia sesión de nuevo.',
        _ => 'Error de la base de datos ($code).',
      };
}

/// Implementación en memoria, usada en las pruebas unitarias.
class InMemoryReporteRepository implements ReporteRepository {
  final List<Reporte> _reportes = [];
  int _siguienteId = 1;

  @override
  Future<List<Reporte>> obtenerReportes() async {
    final lista = [..._reportes]..sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }

  @override
  Future<String> crearReporte(Reporte reporte) async {
    final id = 'mem-${_siguienteId++}';
    _reportes.add(Reporte.fromMap({...reporte.toMap(), 'id': id}));
    return id;
  }
}
