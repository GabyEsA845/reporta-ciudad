import '../../core/constants/app_constants.dart';
import '../models/reporte.dart';

/// Contrato para guardar y consultar reportes en la nube.
/// Tarea 2: FirestoreReporteRepository implementará esta interfaz.
abstract class ReporteRepository {
  Future<List<Reporte>> obtenerReportes();
  Future<void> crearReporte(Reporte reporte);
}

/// Implementación temporal en memoria con datos de ejemplo.
class InMemoryReporteRepository implements ReporteRepository {
  final List<Reporte> _reportes = [
    Reporte(
      id: 'demo-1',
      titulo: 'Bache profundo en la avenida',
      descripcion: 'Bache de aprox. 1 m de diámetro en el carril derecho.',
      categoria: CategoriaReporte.bache,
      latitud: AppConstants.latitudInicial + 0.002,
      longitud: AppConstants.longitudInicial + 0.001,
      usuarioId: 'demo',
      fecha: DateTime(2026, 12, 8),
    ),
    Reporte(
      id: 'demo-2',
      titulo: 'Luminaria apagada',
      descripcion: 'El poste de la esquina lleva una semana sin luz.',
      categoria: CategoriaReporte.alumbrado,
      latitud: AppConstants.latitudInicial - 0.001,
      longitud: AppConstants.longitudInicial - 0.002,
      usuarioId: 'demo',
      fecha: DateTime(2026, 12, 7),
    ),
  ];

  @override
  Future<List<Reporte>> obtenerReportes() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return List.unmodifiable(_reportes.reversed);
  }

  @override
  Future<void> crearReporte(Reporte reporte) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _reportes.add(reporte);
  }
}
