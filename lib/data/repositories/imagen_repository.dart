import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';

class ImagenException implements Exception {
  ImagenException(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// Contrato para subir la foto de un reporte y obtener su URL pública.
abstract class ImagenRepository {
  bool get disponible;

  /// Sube la imagen y devuelve la URL segura (https) para mostrarla.
  Future<String> subirImagen(File archivo);
}

/// Subida a Cloudinary con un *upload preset* sin firma (unsigned).
///
/// Solo se usan el `cloud name` y el nombre del preset, que no son secretos;
/// el API Secret de Cloudinary nunca se incluye en la app.
class CloudinaryImagenRepository implements ImagenRepository {
  CloudinaryImagenRepository({http.Client? cliente})
      : _cliente = cliente ?? http.Client();

  final http.Client _cliente;
  static const _carpeta = 'reporta_ciudad';

  @override
  bool get disponible => AppConfig.cloudinaryConfigurado;

  @override
  Future<String> subirImagen(File archivo) async {
    if (!disponible) {
      throw ImagenException('La subida de fotos no está configurada.');
    }
    final uri = Uri.parse('https://api.cloudinary.com/v1_1/'
        '${AppConfig.cloudinaryCloudName}/image/upload');
    final peticion = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..fields['folder'] = _carpeta
      ..files.add(await http.MultipartFile.fromPath('file', archivo.path));

    try {
      final respuesta = await http.Response.fromStream(
        await _cliente.send(peticion).timeout(const Duration(seconds: 60)),
      );
      final cuerpo = jsonDecode(respuesta.body) as Map<String, dynamic>;
      if (respuesta.statusCode != 200) {
        final detalle = (cuerpo['error'] as Map?)?['message'];
        throw ImagenException('Cloudinary rechazó la foto'
            '${detalle != null ? ': $detalle' : '.'}');
      }
      return cuerpo['secure_url'] as String;
    } on ImagenException {
      rethrow;
    } on Exception {
      throw ImagenException(
          'No se pudo subir la foto. Revisa tu conexión e intenta de nuevo.');
    }
  }
}

/// Implementación falsa para pruebas: devuelve una URL fija.
class FakeImagenRepository implements ImagenRepository {
  FakeImagenRepository({this.falla = false});
  final bool falla;
  int subidas = 0;

  @override
  bool get disponible => true;

  @override
  Future<String> subirImagen(File archivo) async {
    if (falla) throw ImagenException('Sin conexión');
    subidas++;
    return 'https://res.cloudinary.com/demo/image/upload/v1/foto$subidas.jpg';
  }
}

/// Construye la URL de una miniatura usando transformaciones de Cloudinary.
String miniaturaCloudinary(String url, {int ancho = 400, int alto = 300}) {
  const marca = '/image/upload/';
  if (!url.contains('res.cloudinary.com') || !url.contains(marca)) return url;
  return url.replaceFirst(
      marca, '${marca}c_fill,w_$ancho,h_$alto,q_auto,f_auto/');
}
