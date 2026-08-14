import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../producto_step_content.dart';
import '../reserva_step_scaffold.dart';
import '../reserva_step_types.dart';

final _formatoMoneda = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

Widget buildStep4Equipo(ReservaStepArgs args) {
  return _Step4Equipo(args: args);
}

class _Step4Equipo extends StatefulWidget {
  const _Step4Equipo({required this.args});

  final ReservaStepArgs args;

  @override
  State<_Step4Equipo> createState() => _Step4EquipoState();
}

class _Step4EquipoState extends State<_Step4Equipo> {
  double _subtotal = 0;

  @override
  Widget build(BuildContext context) {
    return ReservaStepScaffold(
      currentStep: widget.args.currentStep,
      totalSteps: widget.args.totalSteps,
      title: 'Renta de equipo',
      onNext: widget.args.goNext,
      onBack: widget.args.goBack,
      content: ProductoStepContent(
        tipo: 'EQUIPO',
        state: widget.args.state,
        onSubtotalChanged: (subtotal) => setState(() => _subtotal = subtotal),
      ),
      bottomBar: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subtotal Renta',
              style: GoogleFonts.poppins(fontSize: 16, color: AppColors.black),
            ),
            Text(
              _formatoMoneda.format(_subtotal),
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: AppColors.reserveProgressGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
