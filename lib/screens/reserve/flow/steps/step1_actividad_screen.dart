import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';

import '../reserva_step_scaffold.dart';
import '../reserva_step_types.dart';

class _Actividad {
  const _Actividad(this.id, this.label, this.asset);

  final String id;
  final String label;
  final String asset;
}

const List<_Actividad> _actividades = [
  _Actividad('golf', 'Golf', 'assets/icons/reserve/golf_ball.png'),
  _Actividad('tenis', 'Tenis', 'assets/icons/reserve/tennis_racquet.png'),
  _Actividad('padel', 'Padel', 'assets/icons/reserve/racket.png'),
  _Actividad('spa', 'SPA', 'assets/icons/reserve/lotus.png'),
  _Actividad('estetica', 'Estética', 'assets/icons/reserve/barber_scissors.png'),
  _Actividad('yoga', 'Yoga', 'assets/icons/reserve/meditation.png'),
  _Actividad('vista_lago', 'Vista al Lago', 'assets/icons/reserve/lake.png'),
];

Widget buildStep1Actividad(ReservaStepArgs args) {
  final state = args.state;
  final goNext = args.goNext;

  return ReservaStepScaffold(
    currentStep: args.currentStep,
    totalSteps: args.totalSteps,
    title: '¿Qué quieres reservar?',
    onClose: args.close,
    content: ListView.builder(
      itemCount: _actividades.length,
      itemBuilder: (context, index) {
        final actividad = _actividades[index];
        final bool isSelected = state.actividad == actividad.id;

        return InkWell(
          onTap: () {
            state.actividad = actividad.id;
            goNext();
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.reserveClosePillBg : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 50,
                  height: 50,
                  child: Image.asset(actividad.asset, fit: BoxFit.contain),
                ),
                const SizedBox(width: 10),
                Text(
                  actividad.label,
                  style: const TextStyle(fontSize: 20, color: AppColors.black),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
