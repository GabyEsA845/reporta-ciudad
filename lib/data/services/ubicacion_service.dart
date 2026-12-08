import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Coordenadas simples, independientes del paquete de mapas.
class Coordenadas {
  const Coordenadas(this.latitud, this.longitud);
  final double latitud;
  final double longitud;
}

class UbicacionException implements Exception {
  UbicacionException(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// Contrato para obtener la ubicación actual del dispositivo.
abstract class UbicacionService {
  Future<Coordenadas> obtenerUbicacionActual();
}

/// Implementación con el GPS del dispositivo (paquete geolocator).
class GpsUbicacionService implements UbicacionService {
  @override
  Future<Coordenadas> obtenerUbicacionActual() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw UbicacionException(
          'El GPS está desactivado. Actívalo o elige el punto en el mapa.');
    }
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied) {
      throw UbicacionException(
          'Permiso de ubicación denegado. Puedes elegir el punto en el mapa.');
    }
    if (permiso == LocationPermission.deniedForever) {
      throw UbicacionException('El permiso de ubicación está bloqueado. '
          'Actívalo en los ajustes o elige el punto en el mapa.');
    }
    try {
      // En Android se lee el GPS del sistema (LocationManager) para no
      // depender de Google Play ni pedir el consentimiento de "Location Accuracy".
      final ajustes = defaultTargetPlatform == TargetPlatform.android
          ? AndroidSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: const Duration(seconds: 15),
              forceLocationManager: true,
            )
          : const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 15),
            );
      final p = await Geolocator.getCurrentPosition(locationSettings: ajustes);
      return Coordenadas(p.latitude, p.longitude);
    } on Exception {
      final ultima = await Geolocator.getLastKnownPosition(
          forceAndroidLocationManager: true);
      if (ultima != null) return Coordenadas(ultima.latitude, ultima.longitude);
      throw UbicacionException(
          'No se pudo obtener tu ubicación. Elige el punto en el mapa.');
    }
  }
}

/// Implementación fija, usada en las pruebas.
class FakeUbicacionService implements UbicacionService {
  FakeUbicacionService(this.resultado);
  final Coordenadas resultado;
  @override
  Future<Coordenadas> obtenerUbicacionActual() async => resultado;
}
