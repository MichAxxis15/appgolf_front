/// Forma de pago del pase de un invitado.
enum FormaPagoPase { pase, tarjeta }

/// Invitado agregado a una reserva (paso 3 del flujo).
///
/// Refleja el modelo `Invitado` del backend: nombre, apellidos,
/// forma de pago del pase y su costo (0 si es con pase, precio fijo si es
/// con tarjeta).
class Invitado {
  const Invitado({
    required this.nombre,
    required this.apellidoPaterno,
    this.apellidoMaterno = '',
    required this.formaPagoPase,
    required this.costoPase,
  });

  final String nombre;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final FormaPagoPase formaPagoPase;
  final double costoPase;

  String get nombreCompleto => [
        nombre,
        apellidoPaterno,
        if (apellidoMaterno.isNotEmpty) apellidoMaterno,
      ].join(' ');
}
