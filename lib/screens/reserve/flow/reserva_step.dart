/// Los pasos posibles del flujo de reserva. El CONJUNTO y ORDEN que
/// realmente se muestra para una actividad dada lo decide
/// `pasosActivosPara` (en `reserva_pasos_por_actividad.dart`) — este enum
/// es solo el vocabulario, vive en su propio archivo (sin depender de
/// `ReservaFlowState`) para que tanto `reserva_step_types.dart` como
/// `reserva_flow_state.dart` puedan usarlo sin ciclo de imports.
enum ReservaStep {
  actividad,
  fecha,
  invitados,
  equipo,
  caddies,
  accesorios,
  resumen,
  confirmacion,
}
