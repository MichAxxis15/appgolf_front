import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

/// Andamiaje común para cada paso del flujo de reserva de 8 pasos.
///
/// Dibuja la barra de progreso, la fila de navegación (flechas o la X de
/// cerrar en el paso 1), el título del paso y coloca [content] en el medio.
/// Cada pantalla de paso usa este scaffold en vez de repetir la estructura.
class ReservaStepScaffold extends StatelessWidget {
  const ReservaStepScaffold({
    super.key,
    required this.currentStep,
    required this.title,
    required this.content,
    required this.totalSteps,
    this.onNext,
    this.onBack,
    this.onClose,
    this.bottomBar,
  });

  final int currentStep;
  final int totalSteps;
  final String title;
  final Widget content;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final bool isFirstStep = currentStep == 1;

    return Scaffold(
      backgroundColor: AppColors.reserveBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ProgressBar(currentStep: currentStep, totalSteps: totalSteps),
              const SizedBox(height: 12),
              _NavRow(
                showBack: !isFirstStep && onBack != null,
                showClose: isFirstStep && onClose != null,
                onBack: onBack,
                onClose: onClose,
                onNext: onNext,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: content),
              if (bottomBar != null) bottomBar!,
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.currentStep, required this.totalSteps});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '$currentStep/$totalSteps',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.reserveNeutral400,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 5,
          child: Row(
            children: List.generate(totalSteps, (index) {
              final bool isFilled = index < currentStep;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    right: index == totalSteps - 1 ? 0 : 3,
                  ),
                  decoration: BoxDecoration(
                    color: isFilled
                        ? AppColors.reserveProgressGreen
                        : AppColors.lightGray,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.showBack,
    required this.showClose,
    required this.onBack,
    required this.onClose,
    required this.onNext,
  });

  final bool showBack;
  final bool showClose;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (showBack)
            IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.reserveProgressGreen),
              onPressed: onBack,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            )
          else if (showClose)
            InkWell(
              onTap: onClose,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.reserveClosePillBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.close,
                  color: AppColors.reserveProgressGreen,
                  size: 20,
                ),
              ),
            )
          else
            const SizedBox(width: 34),
          if (onNext != null)
            IconButton(
              icon: const Icon(Icons.arrow_forward, color: AppColors.reserveProgressGreen),
              onPressed: onNext,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            )
          else
            const SizedBox(width: 34),
        ],
      ),
    );
  }
}
