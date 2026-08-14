import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../producto_step_content.dart';
import '../reserva_step_scaffold.dart';
import '../reserva_step_types.dart';

final _formatoMoneda = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

const _notaCaddies = 'Se recomienda al menos 1 caddie por cada dos jugadores.\n'
    'La propina se paga directamente al Caddie.';

Widget buildStep5Caddies(ReservaStepArgs args) {
  return _Step5Caddies(args: args);
}

class _Step5Caddies extends StatefulWidget {
  const _Step5Caddies({required this.args});

  final ReservaStepArgs args;

  @override
  State<_Step5Caddies> createState() => _Step5CaddiesState();
}

class _Step5CaddiesState extends State<_Step5Caddies> {
  double _subtotal = 0;

  @override
  Widget build(BuildContext context) {
    return ReservaStepScaffold(
      currentStep: widget.args.currentStep,
      totalSteps: widget.args.totalSteps,
      title: 'Caddies',
      onNext: widget.args.goNext,
      onBack: widget.args.goBack,
      content: ProductoStepContent(
        tipo: 'CADDIE',
        state: widget.args.state,
        notaInformativa: _notaCaddies,
        onSubtotalChanged: (subtotal) => setState(() => _subtotal = subtotal),
      ),
      bottomBar: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subtotal Caddies',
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
