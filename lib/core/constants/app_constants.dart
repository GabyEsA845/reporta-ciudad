/// Constantes generales de la app.
abstract class AppConstants {
  /// Centro inicial del mapa: Plaza 14 de Septiembre,
  /// Cercado, Cochabamba, Bolivia.
  static const double latitudInicial = -17.3935;
  static const double longitudInicial = -66.1570;
}

/// Categorías de problemas urbanos que se pueden reportar.
enum CategoriaReporte {
  bache('Bache'),
  basura('Basura'),
  alumbrado('Alumbrado'),
  senalizacion('Señalización'),
  otro('Otro');

  const CategoriaReporte(this.etiqueta);
  final String etiqueta;

  static CategoriaReporte fromName(String name) => CategoriaReporte.values
      .firstWhere((c) => c.name == name, orElse: () => CategoriaReporte.otro);
}
