// Senda — Repository: única fuente de verdad de auth. Expone modelos de dominio.
import 'package:senda/data/services/auth_service.dart';
import 'package:senda/domain/models/app_user.dart';

/// Resultado de un registro: si quedó con sesión activa o requiere confirmar correo.
class SignUpResult {
  final bool signedIn; // true = sesión activa; false = falta confirmar email
  const SignUpResult(this.signedIn);
}

class AuthRepository {
  final AuthService _service;
  AuthRepository(this._service);

  AppUser? get currentUser {
    final u = _service.currentUser;
    return u == null ? null : AppUser.fromSupabase(u);
  }

  /// Emite el usuario de dominio (o null) en cada cambio de sesión.
  Stream<AppUser?> authStateChanges() => _service.authStateChanges().map((s) {
        final u = s.session?.user;
        return u == null ? null : AppUser.fromSupabase(u);
      });

  Future<void> signIn({required String email, required String password}) =>
      _service.signIn(email: email, password: password);

  Future<SignUpResult> signUp({
    required String name,
    required String cedula,
    required String phone,
    required String email,
    required String password,
  }) async {
    final res = await _service.signUp(
      email: email,
      password: password,
      data: {'full_name': name, 'cedula': cedula, 'phone': phone},
    );
    return SignUpResult(res.session != null);
  }

  Future<void> signOut() => _service.signOut();
}
