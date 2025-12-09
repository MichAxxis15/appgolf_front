import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool acceptTerms = false;
  bool showPassword = false;

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Atención', style: GoogleFonts.poppins()),
        content: Text(
          'Debes aceptar los términos',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: size.height,
            width: size.width,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/paraiso_movil.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Overlay semitransparente
          Container(
            height: size.height,
            width: size.width,
            color: AppColors.black.withValues(alpha: 0.3),
          ),
          Positioned(
            top: size.height * 0.15,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "¡Bienvenido!",
                style: GoogleFonts.pacifico(
                  fontSize: size.width * 0.15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          // Contenedor inferior transparente
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(size.width * 0.06),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.0), // transparente
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Input Correo
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(
                        alpha: 0.9,
                      ), // ligeramente visible
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.black ,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: emailController,
                      style: GoogleFonts.poppins(),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.email),
                        hintText: "Correo electrónico",
                        hintStyle: GoogleFonts.poppins(),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.03,
                          vertical: size.height * 0.02,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  // Input Contraseña
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.black ,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: passwordController,
                      style: GoogleFonts.poppins(),
                      obscureText: !showPassword,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock),
                        hintText: "Contraseña",
                        hintStyle: GoogleFonts.poppins(),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.03,
                          vertical: size.height * 0.02,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            showPassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              showPassword = !showPassword;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  // Toggle Acepto términos
                  Row(
                    children: [
                      Switch(
                        value: acceptTerms,
                        onChanged: (value) {
                          setState(() {
                            acceptTerms = value;
                          });
                        },
                        activeColor: AppColors.thirdGreen ,
                      ),
                      Expanded(
                        child: Text(
                          "Acepto términos y condiciones",
                          style: GoogleFonts.poppins(
                            color: AppColors.white, // visible sobre fondo
                            fontSize: size.width * 0.04,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.02),
                  // Botón Ingresar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (!acceptTerms) {
                          _showTermsDialog();
                          return;
                        }
                        Navigator.pushReplacementNamed(context, '/welcome');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black,
                        padding: EdgeInsets.symmetric(
                          vertical: size.height * 0.02,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Ingresar",
                        style: GoogleFonts.poppins(
                          color: AppColors.white,
                          fontSize: size.width * 0.05,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.015),
                  // Registro
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "¿No estás registrado? ",
                        style: GoogleFonts.poppins(
                          color: AppColors.white,
                          fontSize: size.width * 0.04,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/register');
                        },
                        child: Text(
                          "Aquí",
                          style: GoogleFonts.poppins(
                            color: AppColors.blue ,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.bold,
                            fontSize: size.width * 0.04,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
