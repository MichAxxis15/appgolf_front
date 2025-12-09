import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:photo_view/photo_view.dart';

class HomeContentScreen extends StatelessWidget {
  final void Function(int) onNavigateToTab;
  const HomeContentScreen({super.key, required this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    final List<String> imagePaths = [
      'assets/anuncios/a.jpg',
      'assets/anuncios/b.jpg',
      'assets/anuncios/c.jpg',
    ];

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: screenHeight * 0.20,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.thirdGreen,
                        AppColors.secondaryGreen,
                        AppColors.primaryGreen,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -70,
                  left: 0,
                  right: 0,
                  child: Container(
                    width: 140, // imagen más grande
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage('assets/paraiso_logo.png'),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 80),
            // Nombre de la persona
            const Text(
              "Michelle Estrada",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen ,
              ),
            ),
            const SizedBox(height: 24),

            // Títulos de estadísticas
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  Text(
                    "Reservas",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Text(
                    "Pases",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Text(
                    "Actividades",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionCard(
                    context,
                    3,
                    5,
                    onNavigateToTab,
                  ), // Mis Reservas
                  _buildActionCard(context, 12, 1, onNavigateToTab), // Pases
                  _buildActionCard(
                    context,
                    7,
                    2,
                    onNavigateToTab,
                  ), // Actividades
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Saldo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrange ,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: const [
                        Text(
                          "Saldo",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "\$10,587.23",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 30),
                  Row(
                    children: [
                      Image.asset('assets/usga.png', height: 40),
                      const SizedBox(width: 4),
                      const Text(
                        '1192207',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Center(
                child: GestureDetector(
                  onTap: () async {
                    final Uri appUri = Uri.parse(
                      'intent://details?id=com.cuarto101.matchplay#Intent;scheme=market;package=com.android.vending;end',
                    );

                    if (await canLaunchUrl(appUri)) {
                      await launchUrl(appUri);
                    } else {
                      // Abrir en Play Store como fallback
                      final Uri playStoreUri = Uri.parse(
                        'https://play.google.com/store/apps/details?id=com.cuarto101.matchplay',
                      );
                      if (await canLaunchUrl(playStoreUri)) {
                        await launchUrl(playStoreUri);
                      } else {
                        // Mostrar mensaje de error
                        log('No se pudo abrir la app ni la Play Store');
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 24,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.thirdGreen ,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/logo_plack.png', height: 30),
                        const SizedBox(width: 8),
                        const Text(
                          'PLACK',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Anuncios",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondaryGreen ,
                    ),
                  ),
                  const SizedBox(height: 24),

                  CarouselSlider(
                    options: CarouselOptions(
                      height: 300,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      viewportFraction: 0.4,
                    ),
                    items: imagePaths.map((url) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) => Dialog(
                                  //insetPadding: EdgeInsets.all(16),
                                  backgroundColor: Colors.transparent,
                                  child: PhotoView(
                                    imageProvider: AssetImage(url),
                                    minScale: PhotoViewComputedScale.contained,
                                    maxScale:
                                        PhotoViewComputedScale.covered * 2,
                                    backgroundDecoration: BoxDecoration(
                                      color: Colors.transparent,
                                    ),
                                  ),
                                ),
                              );
                            },
                            child: Image.asset(
                              url,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Botones de acción
  static Widget _buildActionCard(
    BuildContext context,
    int count,
    int tabIndex,
    void Function(int) onNavigateToTab,
  ) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 80,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lightGray ,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -8,
          right: -8,
          child: GestureDetector(
            onTap: () => onNavigateToTab(tabIndex),
            child: CircleAvatar(
              radius: 10,
              backgroundColor: AppColors.secondaryGreen ,
              child: const Icon(Icons.add, color: AppColors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }
}
