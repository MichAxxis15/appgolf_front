import 'dart:io';
import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/custom_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ImageProvider avatarImage = const AssetImage('assets/paraiso_logo.png');

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        avatarImage = FileImage(File(pickedFile.path));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color color1 = AppColors.thirdGreen;
    final Color color2 = AppColors.secondaryGreen;
    final Color color3 = AppColors.primaryGreen;

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: color3,
      body: Column(
        children: [
          Container(
            height: screenHeight * 0.38,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color2, color1],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: screenWidth * 0.15,
                      backgroundColor: AppColors.white,
                      child: CircleAvatar(
                        radius: screenWidth * 0.14,
                        backgroundImage: avatarImage,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          backgroundColor: AppColors.white,
                          radius: screenWidth * 0.035,
                          child: Icon(
                            Icons.photo_camera,
                            size: screenWidth * 0.04,
                            color: color2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.015),
                const Text(
                  'Michelle Estrada',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'michelle.estrada@axxis.com.mx',
                  style: TextStyle(color: Colors.white70, fontSize: 20),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.03),
                  // Cuadro blanco con información
                  Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                    ),
                    padding: EdgeInsets.all(screenWidth * 0.05),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withValues(alpha: .1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            Icons.phone_android,
                            '+52 777 123 4567',
                            'Número telefónico',
                            color2,
                            screenWidth,
                            valueFontSize: 18, // más pequeño
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 50,
                          color: AppColors.lightGray,
                        ),
                        Expanded(
                          child: _buildStatItem(
                            Icons.person,
                            'Socio 123',
                            'Socio',
                            color2,
                            screenWidth,
                            valueFontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  // Dirección
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                    ),
                    child: const Text(
                      'Muchas gracias por su preferencia, Avenida Libramiento Emiliano Zapata S/N, 62760 Emiliano Zapata, Mor.',
                      style: TextStyle(color: AppColors.lightGray, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Botón de cerrar sesión al final
          Padding(
            padding: EdgeInsets.only(
              bottom: screenHeight * 0.03,
              left: 20,
              right: 20,
            ),
            child: Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  CustomDialog.show(
                    context,
                    title: "Cerrar sesión",
                    content: const Text(
                      "¿Está seguro que desea cerrar sesión?",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                    showActions: true,
                    confirmText: "Sí, cerrar sesión",
                    cancelText: "Cancelar",
                    onConfirm: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                  );
                },

                child: const Text(
                  'Cerrar sesión',
                  style: TextStyle(fontSize: 18, color: AppColors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String value,
    String label,
    Color color,
    double screenWidth, {
    double valueFontSize = 16,
  }) {
    return Column(
      children: [
        Icon(icon, size: screenWidth * 0.08, color: color),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: valueFontSize,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          label,
          style: TextStyle(color: AppColors.darkGray, fontSize: screenWidth * 0.03),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
