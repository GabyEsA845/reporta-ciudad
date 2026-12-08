import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Contrato de autenticación. La vista y el ViewModel solo conocen esta
/// interfaz, así se puede cambiar Firebase por otra implementación.
abstract class AuthRepository {
  String? get usuarioActualId;
  String? get emailActual;

  /// Emite cada vez que el usuario inicia o cierra sesión.
  Stream<String?> get cambiosDeSesion;

  Future<void> iniciarSesion(String email, String password);
  Future<void> registrar(String email, String password);
  Future<void> cerrarSesion();
}

class AuthException implements Exception {
  AuthException(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// Implementación real con Firebase Authentication (correo y contraseña).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository([FirebaseAuth? auth])
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  String? get usuarioActualId => _auth.currentUser?.uid;

  @override
  String? get emailActual => _auth.currentUser?.email;

  @override
  Stream<String?> get cambiosDeSesion =>
      _auth.authStateChanges().map((u) => u?.uid);

  @override
  Future<void> iniciarSesion(String email, String password) =>
      _ejecutar(() => _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          ));

  @override
  Future<void> registrar(String email, String password) =>
      _ejecutar(() => _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          ));

  @override
  Future<void> cerrarSesion() => _auth.signOut();

  Future<void> _ejecutar(Future<UserCredential> Function() accion) async {
    try {
      await accion();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_traducir(e.code));
    }
  }

  /// Convierte los códigos de Firebase en mensajes comprensibles.
  static String _traducir(String code) => switch (code) {
        'invalid-email' => 'El correo no tiene un formato válido.',
        'user-disabled' => 'Esta cuenta fue deshabilitada.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Correo o contraseña incorrectos.',
        'email-already-in-use' => 'Ya existe una cuenta con ese correo.',
        'weak-password' => 'La contraseña es muy débil (mínimo 6 caracteres).',
        'too-many-requests' =>
          'Demasiados intentos. Espera un momento e intenta de nuevo.',
        'network-request-failed' =>
          'Sin conexión a internet. Revisa tu red e intenta de nuevo.',
        'operation-not-allowed' =>
          'El inicio de sesión con correo no está habilitado en Firebase.',
        _ => 'No se pudo completar la operación ($code).',
      };
}

/// Implementación en memoria, usada en las pruebas unitarias.
class FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<String?>.broadcast();
  String? _email;

  @override
  String? get usuarioActualId => _email == null ? null : 'local-$_email';

  @override
  String? get emailActual => _email;

  @override
  Stream<String?> get cambiosDeSesion => _controller.stream;

  @override
  Future<void> iniciarSesion(String email, String password) async {
    if (password.length < 6) {
      throw AuthException('Correo o contraseña incorrectos.');
    }
    _email = email;
    _controller.add(usuarioActualId);
  }

  @override
  Future<void> registrar(String email, String password) =>
      iniciarSesion(email, password);

  @override
  Future<void> cerrarSesion() async {
    _email = null;
    _controller.add(null);
  }
}
