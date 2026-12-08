import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

/// Ícono y color de cada categoría, compartidos por la lista, el detalle
/// y los marcadores del mapa.
extension CategoriaEstilo on CategoriaReporte {
  IconData get icono => switch (this) {
        CategoriaReporte.bache => Icons.warning_amber_rounded,
        CategoriaReporte.basura => Icons.delete_outline,
        CategoriaReporte.alumbrado => Icons.lightbulb_outline,
        CategoriaReporte.senalizacion => Icons.traffic_outlined,
        CategoriaReporte.otro => Icons.report_problem_outlined,
      };

  Color get color => switch (this) {
        CategoriaReporte.bache => const Color(0xFFE65100),
        CategoriaReporte.basura => const Color(0xFF2E7D32),
        CategoriaReporte.alumbrado => const Color(0xFFF9A825),
        CategoriaReporte.senalizacion => const Color(0xFF1565C0),
        CategoriaReporte.otro => const Color(0xFF6A1B9A),
      };
}

/// Avatar circular con el ícono de la categoría.
class CategoriaAvatar extends StatelessWidget {
  const CategoriaAvatar(this.categoria, {super.key, this.radio = 20});

  final CategoriaReporte categoria;
  final double radio;

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: radio,
        backgroundColor: categoria.color.withValues(alpha: 0.15),
        child: Icon(categoria.icono, color: categoria.color, size: radio),
      );
}
