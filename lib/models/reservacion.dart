import 'metodo_pago.dart';

/// Estado de una reserva, tal como lo reporta el backend.
///
/// [desconocido] es el valor de reserva ante estados que el backend agregue
/// en el futuro y esta app todavía no conozca — evita que un string nuevo
/// tire una excepción al parsear.
enum EstadoReserva {
  confirmada,
  pendienteSincronizacion,
  cancelada,
  cancelacionPendiente,
  desconocido;

  static EstadoReserva fromString(String value) {
    switch (value) {
      case 'CONFIRMADA':
        return EstadoReserva.confirmada;
      case 'PENDIENTE_SINCRONIZACION':
        return EstadoReserva.pendienteSincronizacion;
      case 'CANCELADA':
        return EstadoReserva.cancelada;
      case 'CANCELACION_PENDIENTE':
        return EstadoReserva.cancelacionPendiente;
      default:
        return EstadoReserva.desconocido;
    }
  }
}

/// Estado de sincronización de los invitados de una reserva hacia DATUM,
/// tal como lo reporta el backend.
///
/// [desconocido] cubre valores futuros que esta app todavía no conozca —
/// mismo criterio que [EstadoReserva.desconocido].
enum EstadoInvitados {
  sinInvitados,
  pendiente,
  sincronizados,
  fallidos,
  desconocido;

  static EstadoInvitados fromString(String value) {
    switch (value) {
      case 'SIN_INVITADOS':
        return EstadoInvitados.sinInvitados;
      case 'PENDIENTE':
        return EstadoInvitados.pendiente;
      case 'SINCRONIZADOS':
        return EstadoInvitados.sincronizados;
      case 'FALLIDOS':
        return EstadoInvitados.fallidos;
      default:
        return EstadoInvitados.desconocido;
    }
  }
}

/// Estado de pago de una reserva, tal como lo reporta el backend.
///
/// [desconocido] cubre valores futuros que esta app todavía no conozca —
/// mismo criterio que [EstadoReserva.desconocido].
enum EstadoPago {
  pagado,
  pendiente,
  fallido,
  desconocido;

  static EstadoPago fromString(String value) {
    switch (value) {
      case 'PAGADO':
        return EstadoPago.pagado;
      case 'PENDIENTE':
        return EstadoPago.pendiente;
      case 'FALLIDO':
        return EstadoPago.fallido;
      default:
        return EstadoPago.desconocido;
    }
  }
}

/// Una reserva del socio, tal como la devuelve GET /reservaciones.
///
/// Los campos `datumFolio` y `codigoQr` vienen nulos hasta que la reserva se
/// sincroniza con DATUM; esa integración es posterior.
class Reservacion {
  const Reservacion({
    required this.id,
    required this.socioId,
    this.dependienteId,
    this.dependienteNombre,
    this.datumHoraId,
    this.datumFolio,
    required this.fecha,
    required this.hora,
    required this.actividad,
    this.actividadId,
    this.codigoQr,
    required this.estado,
    this.estadoPago,
    required this.estadoInvitados,
    this.metodoPago,
    required this.creadoEn,
    required this.actualizadoEn,
    this.canceladaEn,
  });

  final String id;
  final String socioId;
  final String? dependienteId;
  final String? dependienteNombre;
  final String? datumHoraId;
  final String? datumFolio;
  final DateTime fecha;
  final String hora;
  final String actividad;
  /// Id normalizado de la actividad ('golf', 'tenis', 'padel', 'estetica',
  /// 'yoga'), distinto del texto libre en [actividad]. Nulo en reservas
  /// creadas antes de que el backend lo empezara a devolver.
  final String? actividadId;
  final String? codigoQr;
  final EstadoReserva estado;
  final EstadoPago? estadoPago;
  final EstadoInvitados estadoInvitados;
  final MetodoPago? metodoPago;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? canceladaEn;

  /// La actividad viene como "Campo de Golf / Hoyo 1": primer segmento es
  /// el título de la reserva, segundo es el lugar específico.
  String get titulo => actividad.split(' / ').first.trim();

  String get lugar {
    final partes = actividad.split(' / ');
    return partes.length > 1 ? partes.sublist(1).join(' / ').trim() : '';
  }

  factory Reservacion.fromJson(Map<String, dynamic> json) {
    return Reservacion(
      id: json['id'] as String,
      socioId: json['socioId'] as String,
      dependienteId: json['dependienteId'] as String?,
      dependienteNombre: json['dependienteNombre'] as String?,
      datumHoraId: json['datumHoraId'] as String?,
      datumFolio: json['datumFolio'] as String?,
      fecha: DateTime.parse(json['fecha'] as String),
      hora: json['hora'] as String,
      actividad: json['actividad'] as String,
      actividadId: json['actividadId'] as String?,
      codigoQr: json['codigoQr'] as String?,
      estado: EstadoReserva.fromString(json['estado'] as String),
      estadoPago: json['estadoPago'] != null
          ? EstadoPago.fromString(json['estadoPago'] as String)
          : null,
      estadoInvitados: json['estadoInvitados'] != null
          ? EstadoInvitados.fromString(json['estadoInvitados'] as String)
          : EstadoInvitados.sinInvitados,
      metodoPago: MetodoPago.fromString(json['metodoPago'] as String?),
      creadoEn: DateTime.parse(json['creadoEn'] as String),
      actualizadoEn: DateTime.parse(json['actualizadoEn'] as String),
      canceladaEn: json['canceladaEn'] != null
          ? DateTime.parse(json['canceladaEn'] as String)
          : null,
    );
  }

  /// Copia con nuevo estado — usado para la cancelación local (paso previo
  /// a integrar la cancelación real en DATUM).
  Reservacion copyWith({EstadoReserva? estado, DateTime? canceladaEn}) {
    return Reservacion(
      id: id,
      socioId: socioId,
      dependienteId: dependienteId,
      dependienteNombre: dependienteNombre,
      datumHoraId: datumHoraId,
      datumFolio: datumFolio,
      fecha: fecha,
      hora: hora,
      actividad: actividad,
      actividadId: actividadId,
      codigoQr: codigoQr,
      estado: estado ?? this.estado,
      estadoPago: estadoPago,
      estadoInvitados: estadoInvitados,
      metodoPago: metodoPago,
      creadoEn: creadoEn,
      actualizadoEn: actualizadoEn,
      canceladaEn: canceladaEn ?? this.canceladaEn,
    );
  }
}
