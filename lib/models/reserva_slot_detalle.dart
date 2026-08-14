/// El slot (ReservaSlot de Prisma) anidado en GET /reservaciones/:id.
///
/// No es el mismo objeto que `Slot` (el de GET /disponibilidad): ese trae
/// horaId/hora/descripcion/disponible, mientras que este trae las claves
/// reales del ReservaSlot — id, datumHoraId, capacidad, reservaId, estado,
/// expiraEn, sincronizandoDesde, creadoEn. Confundirlos revienta el parseo
/// con un TypeError (null as String).
class ReservaSlotDetalle {
  const ReservaSlotDetalle({
    required this.id,
    this.datumHoraId,
    required this.capacidad,
    required this.reservaId,
    this.estado,
    this.expiraEn,
    this.sincronizandoDesde,
    this.creadoEn,
  });

  final String id;
  final String? datumHoraId;
  final int capacidad;
  final String reservaId;
  final String? estado;
  final DateTime? expiraEn;

  /// Nulo cuando el slot no se está sincronizando con DATUM en este momento.
  final DateTime? sincronizandoDesde;
  final DateTime? creadoEn;

  factory ReservaSlotDetalle.fromJson(Map<String, dynamic> json) {
    return ReservaSlotDetalle(
      id: json['id'] as String? ?? '',
      datumHoraId: json['datumHoraId'] as String?,
      capacidad: json['capacidad'] as int? ?? 0,
      reservaId: json['reservaId'] as String? ?? '',
      estado: json['estado'] as String?,
      expiraEn: _parseFechaOpcional(json['expiraEn']),
      sincronizandoDesde: _parseFechaOpcional(json['sincronizandoDesde']),
      creadoEn: _parseFechaOpcional(json['creadoEn']),
    );
  }

  static DateTime? _parseFechaOpcional(Object? value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  @override
  String toString() =>
      'ReservaSlotDetalle(id: $id, datumHoraId: $datumHoraId, '
      'capacidad: $capacidad, reservaId: $reservaId, estado: $estado, '
      'expiraEn: $expiraEn, sincronizandoDesde: $sincronizandoDesde, '
      'creadoEn: $creadoEn)';
}
