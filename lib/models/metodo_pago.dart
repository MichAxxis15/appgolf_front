/// Método de pago elegido al confirmar una reserva (paso 7 -> modal de
/// pago). [valorBackend] debe coincidir exactamente con el enum que
/// espera el backend: MASTERCARD | VISA | PROSHOP.
enum MetodoPago {
  mastercard,
  visa,
  proshop;

  String get valorBackend {
    switch (this) {
      case MetodoPago.mastercard:
        return 'MASTERCARD';
      case MetodoPago.visa:
        return 'VISA';
      case MetodoPago.proshop:
        return 'PROSHOP';
    }
  }

  /// Parseo inverso: del valor que devuelve el backend al enum. `null` si
  /// no llega o no coincide con ninguno conocido (no lanza — el llamador
  /// decide cómo mostrar un método de pago desconocido).
  static MetodoPago? fromString(String? value) {
    switch (value) {
      case 'MASTERCARD':
        return MetodoPago.mastercard;
      case 'VISA':
        return MetodoPago.visa;
      case 'PROSHOP':
        return MetodoPago.proshop;
      default:
        return null;
    }
  }
}
