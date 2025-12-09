import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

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
      color: AppColors.mediumGray,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SalomonBottomBar(
        currentIndex: currentIndex,
        onTap: onTap,
        items: [
          SalomonBottomBarItem(
            icon: const Icon(Icons.home, color: AppColors.white),
            title: const Text("Inicio", style: TextStyle(color: AppColors.white)),
            selectedColor: AppColors.greenAccent,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.flag, color: AppColors.white),
            title: const Text("Sugerencias", style: TextStyle(color: AppColors.white)),
            selectedColor: AppColors.greenAccent,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.menu, color: AppColors.white),
            title: const Text("Servicios", style: TextStyle(color: AppColors.white)),
            selectedColor: AppColors.greenAccent,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.public, color: AppColors.white),
            title: const Text("Mapa", style: TextStyle(color: AppColors.white)),
            selectedColor: AppColors.greenAccent,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.person, color: AppColors.white),
            title: const Text("Perfil", style: TextStyle(color: AppColors.white)),
            selectedColor: AppColors.greenAccent,
          ),
        ],
      ),
    );
  }
}
