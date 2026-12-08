import '../../core/constants/app_constants.dart';
import 'reporte.dart';

/// Copia local (SQLite) de un reporte marcado como favorito.
/// Guarda lo necesario para mostrarlo aunque no haya conexión.
class Favorito {
  const Favorito({
    required this.reporteId,
    required this.usuarioId,
    required this.titulo,
    required this.categoria,
    required this.latitud,
    required this.longitud,
    required this.guardadoEn,
    this.imagenUrl,
  });

  final String reporteId;
  final String usuarioId;
  final String titulo;
  final CategoriaReporte categoria;
  final double latitud;
  final double longitud;
  final String? imagenUrl;
  final DateTime guardadoEn;

  factory Favorito.desdeReporte(Reporte r, String usuarioId) => Favorito(
        reporteId: r.id,
        usuarioId: usuarioId,
        titulo: r.titulo,
        categoria: r.categoria,
        latitud: r.latitud,
        longitud: r.longitud,
        imagenUrl: r.imagenUrl,
        guardadoEn: DateTime.now(),
      );

  Map<String, Object?> toRow() => {
        'id': reporteId,
        'usuario_id': usuarioId,
        'titulo': titulo,
        'categoria': categoria.name,
        'latitud': latitud,
        'longitud': longitud,
        'imagen_url': imagenUrl,
        'guardado_en': guardadoEn.toIso8601String(),
      };

  factory Favorito.fromRow(Map<String, Object?> row) => Favorito(
        reporteId: row['id'] as String,
        usuarioId: row['usuario_id'] as String,
        titulo: row['titulo'] as String,
        categoria: CategoriaReporte.fromName(row['categoria'] as String),
        latitud: (row['latitud'] as num).toDouble(),
        longitud: (row['longitud'] as num).toDouble(),
        imagenUrl: row['imagen_url'] as String?,
        guardadoEn: DateTime.parse(row['guardado_en'] as String),
      );
}
