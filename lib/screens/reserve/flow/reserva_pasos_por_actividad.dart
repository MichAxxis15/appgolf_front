import 'reserva_step.dart';

// TODO(backend): mover a GET /actividades cuando exista. La forma que
// tendrá ahí: cada actividad traerá sus propios flags (p.ej.
// `permiteInvitados`, `tieneEquipo`, `tieneCaddies`, `tieneAccesorios`)
// en vez de este mapa fijo en el front. Mientras tanto este es el ÚNICO
// lugar que declara qué pasos variables aplican por actividad — el resto
// del flujo consume `pasosActivosPara`; nada de `if (actividad == 'golf')`
// disperso en otros archivos.
//
// Actividades sin horario (Spa, Vista al Lago, Restaurante) no están
// aquí: su comportamiento es otra tarea. Para cualquier actividadId sin
// entrada en este mapa, `pasosActivosPara` no agrega ningún paso
// variable (fallback seguro, no un crash).
const Map<String, Set<ReservaStep>> _pasosVariablesPorActividad = {
  'golf': {
    ReservaStep.invitados,
    ReservaStep.equipo,
    ReservaStep.caddies,
    ReservaStep.accesorios,
  },
  'tenis': {ReservaStep.invitados, ReservaStep.equipo, ReservaStep.accesorios},
  'padel': {ReservaStep.invitados, ReservaStep.equipo, ReservaStep.accesorios},
  'estetica': {ReservaStep.accesorios},
  'yoga': {ReservaStep.equipo, ReservaStep.accesorios},
};

/// Regla única de "¿esta actividad admite invitados?", para el wizard y
/// para pantallas fuera de él (ej. detalle de reserva → botón "Modificar
/// invitados"). `actividadId == null` (reservas de antes de que el backend
/// empezara a mandarlo) se trata como "no permite", nunca se asume.
bool reservaPermiteInvitados(String? actividadId) =>
    actividadId != null &&
    (_pasosVariablesPorActividad[actividadId]?.contains(ReservaStep.invitados) ?? false);

/// Orden en que aparecen los pasos variables cuando aplican, entre los
/// pasos base de inicio (actividad, fecha) y de cierre (resumen,
/// confirmación).
const List<ReservaStep> _ordenPasosVariables = [
  ReservaStep.invitados,
  ReservaStep.equipo,
  ReservaStep.caddies,
  ReservaStep.accesorios,
];

/// Calcula el conjunto y orden de [ReservaStep] activos para
/// [actividadId]. Los 4 pasos base (actividad, fecha, resumen,
/// confirmacion) siempre están; los variables se filtran según la
/// actividad, sin alterar el orden relativo de los base.
/// `actividadId == null` (todavía no se eligió actividad) devuelve solo
/// los pasos base.
List<ReservaStep> pasosActivosPara(String? actividadId) {
  final variables = actividadId == null
      ? const <ReservaStep>{}
      : (_pasosVariablesPorActividad[actividadId] ?? const <ReservaStep>{});

  return [
    ReservaStep.actividad,
    ReservaStep.fecha,
    for (final paso in _ordenPasosVariables)
      if (variables.contains(paso)) paso,
    ReservaStep.resumen,
    ReservaStep.confirmacion,
  ];
}
