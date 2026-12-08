import '../../core/constants/app_constants.dart';

/// Un problema urbano reportado por un usuario.
/// Se guarda en la nube (Firestore) y, si es favorito, en local (SQLite).
class Reporte {
  const Reporte({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    required this.latitud,
    required this.longitud,
    required this.usuarioId,
    required this.fecha,
    this.imagenUrl,
  });

  final String id;
  final String titulo;
  final String descripcion;
  final CategoriaReporte categoria;
  final double latitud;
  final double longitud;
  final String? imagenUrl; // URL segura de Cloudinary
  final String usuarioId;
  final DateTime fecha;

  Map<String, dynamic> toMap() => {
        'id': id,
        'titulo': titulo,
        'descripcion': descripcion,
        'categoria': categoria.name,
        'latitud': latitud,
        'longitud': longitud,
        'imagenUrl': imagenUrl,
        'usuarioId': usuarioId,
        'fecha': fecha.toIso8601String(),
      };

  factory Reporte.fromMap(Map<String, dynamic> map) => Reporte(
        id: map['id'] as String,
        titulo: map['titulo'] as String,
        descripcion: map['descripcion'] as String,
        categoria: CategoriaReporte.fromName(map['categoria'] as String),
        latitud: (map['latitud'] as num).toDouble(),
        longitud: (map['longitud'] as num).toDouble(),
        imagenUrl: map['imagenUrl'] as String?,
        usuarioId: map['usuarioId'] as String,
        fecha: DateTime.parse(map['fecha'] as String),
      );
}
