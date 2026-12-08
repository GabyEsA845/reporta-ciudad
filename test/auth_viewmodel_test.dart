import 'package:flutter_test/flutter_test.dart';
import 'package:reporta_ciudad/data/repositories/auth_repository.dart';
import 'package:reporta_ciudad/ui/viewmodels/auth_viewmodel.dart';

void main() {
  test('login correcto deja la sesión iniciada', () async {
    final vm = AuthViewModel(FakeAuthRepository());
    final ok = await vm.iniciarSesion('ana@demo.test', 'secreto1');
    expect(ok, isTrue);
    expect(vm.isLoggedIn, isTrue);
    expect(vm.error, isNull);
  });

  test('credenciales inválidas muestran un error comprensible', () async {
    final vm = AuthViewModel(FakeAuthRepository());
    final ok = await vm.iniciarSesion('ana@demo.test', '123');
    expect(ok, isFalse);
    expect(vm.isLoggedIn, isFalse);
    expect(vm.error, 'Correo o contraseña incorrectos.');
  });

  test('cerrar sesión notifica a los oyentes', () async {
    final vm = AuthViewModel(FakeAuthRepository());
    await vm.iniciarSesion('ana@demo.test', 'secreto1');
    var notificado = false;
    vm.addListener(() => notificado = true);
    await vm.cerrarSesion();
    await Future<void>.delayed(Duration.zero);
    expect(vm.isLoggedIn, isFalse);
    expect(notificado, isTrue);
  });
}
