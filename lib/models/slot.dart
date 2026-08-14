/// Un horario de disponibilidad devuelto por GET /disponibilidad.
class Slot {
  const Slot({
    required this.horaId,
    required this.hora,
    required this.descripcion,
    required this.ocupados,
    required this.capacidad,
    required this.disponible,
  });

  final String horaId;
  final String hora;
  final String descripcion;
  final int ocupados;
  final int capacidad;
  final bool disponible;

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      horaId: json['horaId'] as String,
      hora: json['hora'] as String,
      descripcion: json['descripcion'] as String,
      ocupados: json['ocupados'] as int,
      capacidad: json['capacidad'] as int,
      disponible: json['disponible'] as bool,
    );
  }

  @override
  String toString() =>
      'Slot(horaId: $horaId, hora: $hora, descripcion: $descripcion, '
      'ocupados: $ocupados, capacidad: $capacidad, disponible: $disponible)';
}
