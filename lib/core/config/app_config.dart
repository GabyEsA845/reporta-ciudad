import 'package:firebase_core/firebase_core.dart';

/// Configuración leída en tiempo de compilación desde `env.json`
/// (`flutter run --dart-define-from-file=env.json`).
///
/// `env.json` está en .gitignore: en el repositorio solo se sube
/// `env.example.json` con valores de ejemplo, sin credenciales reales.
abstract class AppConfig {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _senderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _storageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  /// Cloudinary (subida sin firma). Ninguno de los dos es un secreto:
  /// el API Secret nunca se usa en la app.
  static const cloudinaryCloudName =
      String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
  static const cloudinaryUploadPreset =
      String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET');

  static bool get cloudinaryConfigurado =>
      cloudinaryCloudName.isNotEmpty && cloudinaryUploadPreset.isNotEmpty;

  /// true si se pasaron los valores de Firebase al compilar.
  static bool get firebaseConfigurado =>
      _apiKey.isNotEmpty && _appId.isNotEmpty && _projectId.isNotEmpty;

  static FirebaseOptions get firebaseOptions => const FirebaseOptions(
        apiKey: _apiKey,
        appId: _appId,
        messagingSenderId: _senderId,
        projectId: _projectId,
        storageBucket: _storageBucket,
      );
}
