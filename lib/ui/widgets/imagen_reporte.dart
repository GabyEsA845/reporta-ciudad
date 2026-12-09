import 'package:flutter/material.dart';

import '../../data/repositories/imagen_repository.dart';

/// Muestra la foto de un reporte desde Cloudinary, con indicador de carga
/// y un aviso si no se puede descargar (por ejemplo, sin conexión).
class ImagenReporte extends StatelessWidget {
  const ImagenReporte({
    super.key,
    required this.url,
    this.ancho,
    this.alto,
    this.icono = Icons.image_outlined,
  });

  final String? url;
  final int? ancho;
  final int? alto;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget vacio(IconData i, [String? texto]) => Container(
          color: cs.surfaceContainerHighest,
          alignment: Alignment.center,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, color: cs.onSurfaceVariant),
            if (texto != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(texto, style: Theme.of(context).textTheme.bodySmall),
              ),
          ]),
        );

    if (url == null || url!.isEmpty) return vacio(icono);
    final fuente = (ancho != null && alto != null)
        ? miniaturaCloudinary(url!, ancho: ancho!, alto: alto!)
        : url!;
    return Image.network(
      fuente,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progreso) => progreso == null
          ? child
          : Container(
              color: cs.surfaceContainerHighest,
              alignment: Alignment.center,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
      errorBuilder: (_, _, _) => vacio(Icons.broken_image_outlined,
          ancho == null ? 'No se pudo cargar la foto' : null),
    );
  }
}
