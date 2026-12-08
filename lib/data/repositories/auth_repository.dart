/// Contrato de autenticación. La vista y el ViewModel solo conocen esta
/// interfaz; la implementación real (Firebase Auth) llega en la Tarea 2.
abstract class AuthRepository {
  String? get usuarioActualId;
  String? get emailActual;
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

/// Implementación temporal en memoria (solo para la Tarea 1).
class FakeAuthRepository implements AuthRepository {
  String? _email;

  @override
  String? get usuarioActualId => _email == null ? null : 'local-$_email';

  @override
  String? get emailActual => _email;

  @override
  Future<void> iniciarSesion(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (password.length < 6) {
      throw AuthException('Credenciales incorrectas.');
    }
    _email = email;
  }

  @override
  Future<void> registrar(String email, String password) =>
      iniciarSesion(email, password);

  @override
  Future<void> cerrarSesion() async => _email = null;
}
