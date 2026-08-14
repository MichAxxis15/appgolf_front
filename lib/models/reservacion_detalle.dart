import 'invitado.dart';
import 'producto.dart';
import 'reservacion.dart';
import 'reserva_slot_detalle.dart';

/// Un invitado tal como lo devuelve GET /reservaciones/:id — distinto del
/// `Invitado` del wizard de creación: aquí ya trae su propio id y, si el
/// invitado es socio, su número de socio.
class InvitadoDetalle {
  const InvitadoDetalle({
    required this.id,
    required this.nombre,
    required this.apellidoPaterno,
    this.apellidoMaterno = '',
    required this.formaPagoPase,
    this.numeroSocio,
  });

  final String id;
  final String nombre;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final FormaPagoPase formaPagoPase;
  final String? numeroSocio;

  String get nombreCompleto => [
        nombre,
        apellidoPaterno,
        if (apellidoMaterno.isNotEmpty) apellidoMaterno,
      ].join(' ');

  factory InvitadoDetalle.fromJson(Map<String, dynamic> json) {
    return InvitadoDetalle(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      apellidoPaterno: json['apellidoPaterno'] as String,
      apellidoMaterno: json['apellidoMaterno'] as String? ?? '',
      formaPagoPase: _parseFormaPagoPase(json['formaPagoPase']),
      numeroSocio: json['numeroSocio'] as String?,
    );
  }

  static FormaPagoPase _parseFormaPagoPase(Object? value) {
    switch (value) {
      case 'PASE':
        return FormaPagoPase.pase;
      case 'TARJETA':
        return FormaPagoPase.tarjeta;
      default:
        throw FormatException('formaPagoPase inválido: $value');
    }
  }
}

/// Un producto (equipo/caddie/accesorio) ya asociado a la reserva, con el
/// precio unitario congelado al momento de la reservación.
class ProductoDetalle {
  const ProductoDetalle({
    required this.id,
    required this.cantidad,
    required this.precioUnitario,
    required this.producto,
  });

  final String id;
  final int cantidad;
  final double precioUnitario;
  final Producto producto;

  double get subtotal => precioUnitario * cantidad;

  factory ProductoDetalle.fromJson(Map<String, dynamic> json) {
    return ProductoDetalle(
      id: json['id'] as String,
      cantidad: json['cantidad'] as int,
      precioUnitario: _parseDecimal(json['precioUnitario']),
      producto: Producto.fromJson(json['producto'] as Map<String, dynamic>),
    );
  }

  // El backend serializa el campo Decimal como número o como string según
  // el ORM; se acepta cualquiera de las dos formas (mismo criterio que
  // Producto._parsePrecio).
  static double _parseDecimal(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.parse(value);
    throw FormatException('precioUnitario inválido: $value');
  }
}

/// Detalle completo de una reserva, tal como lo devuelve
/// GET /reservaciones/:id: la reserva junto con sus relaciones anidadas.
class ReservacionDetalle {
  const ReservacionDetalle({
    required this.reservacion,
    this.slot,
    required this.invitados,
    required this.productos,
  });

  final Reservacion reservacion;
  final ReservaSlotDetalle? slot;
  final List<InvitadoDetalle> invitados;
  final List<ProductoDetalle> productos;

  factory ReservacionDetalle.fromJson(Map<String, dynamic> json) {
    return ReservacionDetalle(
      reservacion: Reservacion.fromJson(json),
      slot: json['slot'] != null
          ? ReservaSlotDetalle.fromJson(json['slot'] as Map<String, dynamic>)
          : null,
      invitados: (json['invitados'] as List<dynamic>? ?? [])
          .map((e) => InvitadoDetalle.fromJson(e as Map<String, dynamic>))
          .toList(),
      productos: (json['productos'] as List<dynamic>? ?? [])
          .map((e) => ProductoDetalle.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
