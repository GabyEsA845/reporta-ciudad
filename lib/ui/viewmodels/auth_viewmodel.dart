import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repo) {
    // Cualquier cambio de sesión (login, logout, sesión expirada) refresca
    // la UI y hace que go_router vuelva a evaluar sus redirecciones.
    _sub = _repo.cambiosDeSesion.listen((_) => notifyListeners());
  }

  final AuthRepository _repo;
  late final StreamSubscription<String?> _sub;

  bool _cargando = false;
  String? _error;

  bool get cargando => _cargando;
  String? get error => _error;
  bool get isLoggedIn => _repo.usuarioActualId != null;
  String? get usuarioId => _repo.usuarioActualId;
  String? get email => _repo.emailActual;

  Future<bool> iniciarSesion(String email, String password) =>
      _ejecutar(() => _repo.iniciarSesion(email.trim(), password));

  Future<bool> registrar(String email, String password) =>
      _ejecutar(() => _repo.registrar(email.trim(), password));

  Future<void> cerrarSesion() => _repo.cerrarSesion();

  Future<bool> _ejecutar(Future<void> Function() accion) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      await accion();
      return true;
    } on AuthException catch (e) {
      _error = e.mensaje;
      return false;
    } catch (_) {
      _error = 'Ocurrió un error inesperado. Intenta de nuevo.';
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
