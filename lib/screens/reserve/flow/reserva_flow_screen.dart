import 'package:flutter/material.dart';

import 'reserva_flow_state.dart';
import 'reserva_pasos_por_actividad.dart';
import 'reserva_step.dart';
import 'reserva_step_types.dart';

/// Host del flujo de reserva de pasos dinámicos según la actividad.
///
/// Mantiene el [ReservaFlowState] compartido (lifted state, sin provider) y
/// controla la navegación entre pasos con un [PageView] cuyo swipe está
/// deshabilitado: solo se avanza/retrocede con los callbacks [_goNext] /
/// [_goBack], que animan la página con [PageController.animateToPage] para
/// lograr el slide horizontal (avanzar -> izquierda, retroceder -> derecha).
///
/// [stepBuilders] es el catálogo de "cómo se construye cada paso"
/// ([ReservaStep] -> builder). El conjunto y ORDEN de pasos realmente
/// activos vive en `_activeSteps`, recomputado en cada [_goNext] a partir
/// de `pasosActivosPara(_flowState.actividad)` — de su longitud y
/// posición se derivan `totalSteps` y el `currentStep` que se inyectan a
/// cada builder vía [ReservaStepArgs].
class ReservaFlowScreen extends StatefulWidget {
  const ReservaFlowScreen({super.key, required this.stepBuilders});

  final Map<ReservaStep, ReservaStepBuilder> stepBuilders;

  @override
  State<ReservaFlowScreen> createState() => _ReservaFlowScreenState();
}

class _ReservaFlowScreenState extends State<ReservaFlowScreen> {
  final PageController _pageController = PageController();
  final ReservaFlowState _flowState = ReservaFlowState();
  int _currentStep = 1;
  late List<ReservaStep> _activeSteps;

  static const _transitionDuration = Duration(milliseconds: 350);
  static const _transitionCurve = Curves.easeInOutCubic;

  int get _totalSteps => _activeSteps.length;

  @override
  void initState() {
    super.initState();
    _activeSteps = pasosActivosPara(_flowState.actividad);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goNext() {
    final activos = pasosActivosPara(_flowState.actividad);
    if (_currentStep >= activos.length) return;
    setState(() {
      _activeSteps = activos;
      _currentStep++;
    });
    _pageController.animateToPage(
      _currentStep - 1,
      duration: _transitionDuration,
      curve: _transitionCurve,
    );
  }

  void _goBack() {
    if (_currentStep <= 1) return;
    setState(() => _currentStep--);
    _pageController.animateToPage(
      _currentStep - 1,
      duration: _transitionDuration,
      curve: _transitionCurve,
    );
  }

  void _close() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/reserve');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentStep == 1,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goBack();
      },
      child: PageView.builder(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _totalSteps,
        itemBuilder: (context, index) {
          final step = _activeSteps[index];
          final builder = widget.stepBuilders[step]!;
          return builder(
            ReservaStepArgs(
              context: context,
              state: _flowState,
              goNext: _goNext,
              goBack: _goBack,
              close: _close,
              currentStep: index + 1,
              totalSteps: _totalSteps,
              activeSteps: _activeSteps,
            ),
          );
        },
      ),
    );
  }
}
