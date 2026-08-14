/// Contrato común para las excepciones de los servicios HTTP.
///
/// Expone el status code real (cuando lo hay) para que la capa de
/// presentación pueda clasificar el error sin depender del texto de
/// `message`, que puede contener detalles técnicos (uri, body, etc.).
abstract interface class AppException implements Exception {
  String get message;
  int? get statusCode;
}
