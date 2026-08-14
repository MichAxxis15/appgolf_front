import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';

/// Placeholder genérico para destinos de la bottom nav sin pantalla real
/// todavía (ej. ícono "documento" del Figma Home v2, sin RF asignado).
/// Reutilizable: solo cambia el título mostrado.
class ProximamenteScreen extends StatelessWidget {
  const ProximamenteScreen({super.key, this.titulo = 'Próximamente'});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.reserveBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.hourglass_empty, size: 48, color: AppColors.reserveNeutral400),
              const SizedBox(height: 12),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
