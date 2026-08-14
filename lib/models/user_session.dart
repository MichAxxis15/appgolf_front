/// Sesión mínima de usuario autenticado.
///
/// Placeholder hasta que el equipo de auth implemente el modelo real
/// (probablemente con más campos: nombre, membresía, foto, etc.).
class UserSession {
  final String socioId;
  final String email;
  final String nombre;

  const UserSession({
    required this.socioId,
    required this.email,
    required this.nombre,
  });

  factory UserSession.dummy({String email = 'socio@paraiso.com'}) {
    return UserSession(
      socioId: 'SOCIO-0001',
      email: email,
      nombre: 'Socio Paraíso',
    );
  }
}
