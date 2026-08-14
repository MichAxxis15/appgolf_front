/// URL base del backend. Único lugar a editar al cambiar de entorno:
///
/// - Chrome / Flutter web (localhost): 'http://localhost:3000'
/// - Emulador Android: 'http://10.0.2.2:3000' (localhost del host visto
///   desde el emulador)
/// - Teléfono físico en la misma red: `http://IP-LAN-de-tu-PC:3000`
///   (ej. `http://192.168.1.50:3000`)
class ApiConfig {
  static const String baseUrl = 'http://localhost:3000';
}
