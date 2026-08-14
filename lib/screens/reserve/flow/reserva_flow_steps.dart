import 'reserva_step.dart';
import 'reserva_step_types.dart';
import 'steps/step1_actividad_screen.dart';
import 'steps/step2_fecha_horario_screen.dart';
import 'steps/step3_amigos_screen.dart';
import 'steps/step4_equipo_screen.dart';
import 'steps/step5_caddies_screen.dart';
import 'steps/step6_accesorios_screen.dart';
import 'steps/step7_resumen_screen.dart';
import 'steps/step8_confirmacion_screen.dart';

/// Catálogo de builders por [ReservaStep] — el "cómo se construye cada
/// paso". El CONJUNTO y ORDEN de pasos que realmente se muestran para una
/// actividad dada no vive aquí: lo decide `pasosActivosPara` (en
/// `reserva_pasos_por_actividad.dart`), que [ReservaFlowScreen] consulta
/// para derivar su lista de pasos activos.
final Map<ReservaStep, ReservaStepBuilder> reservaStepBuilders = {
  ReservaStep.actividad: buildStep1Actividad,
  ReservaStep.fecha: buildStep2FechaHorario,
  ReservaStep.invitados: buildStep3Amigos,
  ReservaStep.equipo: buildStep4Equipo,
  ReservaStep.caddies: buildStep5Caddies,
  ReservaStep.accesorios: buildStep6Accesorios,
  ReservaStep.resumen: buildStep7Resumen,
  ReservaStep.confirmacion: buildStep8Confirmacion,
};
