import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../producto_step_content.dart';
import '../reserva_step_scaffold.dart';
import '../reserva_step_types.dart';

final _formatoMoneda = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

Widget buildStep6Accesorios(ReservaStepArgs args) {
  return _Step6Accesorios(args: args);
}

class _Step6Accesorios extends StatefulWidget {
  const _Step6Accesorios({required this.args});

  final ReservaStepArgs args;

  @override
  State<_Step6Accesorios> createState() => _Step6AccesoriosState();
}

class _Step6AccesoriosState extends State<_Step6Accesorios> {
  double _subtotal = 0;

  @override
  Widget build(BuildContext context) {
    return ReservaStepScaffold(
      currentStep: widget.args.currentStep,
      totalSteps: widget.args.totalSteps,
      title: 'Accesorios',
      onNext: widget.args.goNext,
      onBack: widget.args.goBack,
      content: ProductoStepContent(
        tipo: 'ACCESORIO',
        state: widget.args.state,
        onSubtotalChanged: (subtotal) => setState(() => _subtotal = subtotal),
      ),
      bottomBar: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subtotal Accesorios',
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
