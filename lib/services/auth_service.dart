import '../models/user_session.dart';

/// Resultado de un intento de login.
class AuthResult {
  final bool success;
  final UserSession? session;
  final String? errorMessage;

  const AuthResult.success(UserSession session)
      : success = true,
        session = session,
        errorMessage = null;

  const AuthResult.failure(String message)
      : success = false,
        session = null,
        errorMessage = message;
}

/// Contrato de autenticación. El resto de la app debe depender de esta
/// abstracción (o de [AuthService.instance]), nunca de una implementación
/// concreta, para que el equipo de auth pueda sustituirla sin tocar
/// pantallas ni rutas.
abstract class AuthService {
  /// Instancia activa usada por la app. Hoy es un singleton simple a
  /// propósito: el proyecto no usa Provider/Riverpod/Bloc en ningún otro
  /// lado, así que no se introduce aquí una decisión de arquitectura que
  /// no corresponde a este cambio.
  ///
  /// El equipo de auth es libre de sustituir este singleton por su
  /// solución de gestión de estado preferida (Provider, Riverpod, Bloc,
  /// etc.) al construir el módulo real; lo único que deben preservar es
  /// el contrato [AuthService] para que las pantallas que ya lo consumen
  /// no necesiten cambios.
  static AuthService instance = PlaceholderAuthService();

  Future<AuthResult> login(String email, String password);

  Future<void> logout();

  UserSession? get currentSession;
}

/// Implementación placeholder: no valida credenciales, siempre "autentica"
/// con éxito y entrega una sesión dummy.
///
/// TODO: el equipo de auth conectará la lógica real aquí (validación de
/// credenciales contra el backend, manejo de errores, persistencia de
/// sesión, etc.) reemplazando esta clase o el contenido de sus métodos.
class PlaceholderAuthService implements AuthService {
  UserSession? _currentSession;

  @override
  Future<AuthResult> login(String email, String password) async {
    // TODO: el equipo de auth conectará la lógica real aquí.
    _currentSession = UserSession.dummy(email: email);
    return AuthResult.success(_currentSession!);
  }

  @override
  Future<void> logout() async {
    _currentSession = null;
  }

  @override
  UserSession? get currentSession => _currentSession;
}
