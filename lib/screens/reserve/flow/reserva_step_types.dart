import 'package:flutter/material.dart';

import 'reserva_flow_state.dart';
import 'reserva_step.dart';

/// Argumentos que recibe cada paso del flujo: el estado compartido, los
/// callbacks de navegación que debe conectar a su [ReservaStepScaffold]
/// (onNext -> goNext, onBack -> goBack, onClose -> close), la numeración
/// ya calculada por [ReservaFlowScreen] a partir de la posición del paso
/// en la lista de pasos activos (currentStep -> índice + 1, totalSteps ->
/// longitud de esa lista) y [activeSteps] — la lista de pasos activos
/// para la actividad elegida, que Resumen y la creación de reserva usan
/// para leer datos de [ReservaFlowState] ya filtrados (ver
/// `invitadosActivos`/`productosActivos`). Los steps que delegan a un
/// StatefulWidget privado (equipo, caddies, accesorios, resumen) reenvían
/// esta instancia completa en vez de desarmarla en campos sueltos.
class ReservaStepArgs {
  const ReservaStepArgs({
    required this.context,
    required this.state,
    required this.goNext,
    required this.goBack,
    required this.close,
    required this.currentStep,
    required this.totalSteps,
    required this.activeSteps,
  });

  final BuildContext context;
  final ReservaFlowState state;
  final VoidCallback goNext;
  final VoidCallback goBack;
  final VoidCallback close;
  final int currentStep;
  final int totalSteps;
  final List<ReservaStep> activeSteps;
}

/// Construye el widget de un paso del flujo a partir de [ReservaStepArgs].
typedef ReservaStepBuilder = Widget Function(ReservaStepArgs args);
