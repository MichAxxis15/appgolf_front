import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

/// Bottom nav de 6 destinos (Figma Home v2): Home · Ticket · Bandera ·
/// Documento · Mapa · Perfil. Los 6 tienen label (dorado cuando está
/// activo); `SalomonBottomBar` ya anima el ancho del título a 0 en los
/// ítems no seleccionados (ver `salomon_bottom_bar.dart:120-153`, el
/// `ClipRect`+`widthFactor: t`), así que solo el ítem activo lo muestra —
/// mismo patrón que el Figma, sin necesidad de ocultar el título a mano.
class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.reservePrimary900,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SalomonBottomBar(
        currentIndex: currentIndex,
        onTap: onTap,
        items: [
          // Home
          SalomonBottomBarItem(
            icon: const Icon(Icons.home, color: AppColors.white),
            title: const Text('Inicio'),
            selectedColor: AppColors.homeActiveGold,
            unselectedColor: AppColors.white,
          ),
          // Ticket -> MyReserveScreen
          SalomonBottomBarItem(
            icon: const Icon(Icons.confirmation_number_outlined, color: AppColors.white),
            title: const Text('Reservas'),
            selectedColor: AppColors.homeActiveGold,
            unselectedColor: AppColors.white,
          ),
          // Bandera -> ReportesScreen (RF 2.1: formulario de quejas/sugerencias)
          SalomonBottomBarItem(
            icon: const Icon(Icons.flag_outlined, color: AppColors.white),
            title: const Text('Reportes'),
            selectedColor: AppColors.homeActiveGold,
            unselectedColor: AppColors.white,
          ),
          // Documento -> ProximamenteScreen (sin RF asignado todavía; en el
          // Figma este ícono lleva a "Estado de cuenta", etiqueta "Cuenta")
          SalomonBottomBarItem(
            icon: const Icon(Icons.description_outlined, color: AppColors.white),
            title: const Text('Cuenta'),
            selectedColor: AppColors.homeActiveGold,
            unselectedColor: AppColors.white,
          ),
          // Mapa -> MapScreen
          SalomonBottomBarItem(
            icon: const Icon(Icons.map_outlined, color: AppColors.white),
            title: const Text('Mapa'),
            selectedColor: AppColors.homeActiveGold,
            unselectedColor: AppColors.white,
          ),
          // Perfil -> ProfileScreen
          SalomonBottomBarItem(
            icon: const Icon(Icons.person_outline, color: AppColors.white),
            title: const Text('Perfil'),
            selectedColor: AppColors.homeActiveGold,
            unselectedColor: AppColors.white,
          ),
        ],
      ),
    );
  }
}
