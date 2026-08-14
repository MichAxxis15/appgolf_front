import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:golf_location/constants/terms_text.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool acceptTerms = false;
  bool showPassword = false;

  late final TapGestureRecognizer _termsTapRecognizer = TapGestureRecognizer()
    ..onTap = _openTermsModal;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    _termsTapRecognizer.dispose();
    super.dispose();
  }

  void _openTermsModal() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Términos y condiciones', style: GoogleFonts.poppins()),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Text(
              kTermsAndConditionsText,
              style: GoogleFonts.poppins(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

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
          // Fondo con imagen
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
          // Overlay oscuro
          Container(
            height: size.height,
            width: size.width,
            color: AppColors.black.withValues(alpha: 0.3),
          ),
          // Título
          Positioned(
            top: size.height * 0.12,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "Crear cuenta",
                style: GoogleFonts.pacifico(
                  fontSize: size.width * 0.12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          // Formulario inferior
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(size.width * 0.06),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.0),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Nombre
                  _buildInputField(
                    controller: nameController,
                    hint: "Nombre completo",
                    icon: Icons.person,
                    size: size,
                  ),
                  SizedBox(height: size.height * 0.02),
                  // Correo
                  _buildInputField(
                    controller: emailController,
                    hint: "Correo electrónico",
                    icon: Icons.email,
                    size: size,
                  ),
                  SizedBox(height: size.height * 0.02),
                  // Contraseña
                  _buildInputField(
                    controller: passwordController,
                    hint: "Contraseña",
                    icon: Icons.lock,
                    size: size,
                    obscureText: !showPassword,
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
                  SizedBox(height: size.height * 0.02),
                  // Toggle Términos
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
                        child: Text.rich(
                          TextSpan(
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: size.width * 0.04,
                            ),
                            children: [
                              const TextSpan(text: 'Acepto '),
                              TextSpan(
                                text: 'términos y condiciones',
                                style: const TextStyle(
                                  color: AppColors.thirdGreen,
                                  decoration: TextDecoration.underline,
                                  fontWeight: FontWeight.w600,
                                ),
                                recognizer: _termsTapRecognizer,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.02),
                  // Botón Registrar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (!acceptTerms) {
                          _showTermsDialog();
                          return;
                        }
                        // Aquí iría la lógica de registro
                        Navigator.pushReplacementNamed(context, '/home');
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
                        "Registrarme",
                        style: GoogleFonts.poppins(
                          color: AppColors.white,
                          fontSize: size.width * 0.05,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.015),
                  // Ir al login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "¿Ya tienes cuenta? ",
                        style: GoogleFonts.poppins(
                          color: AppColors.white,
                          fontSize: size.width * 0.04,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        child: Text(
                          "Inicia sesión",
                          style: GoogleFonts.poppins(
                            color: AppColors.blue,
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

  // Widget reutilizable para inputs
  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Size size,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: AppColors.black,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: GoogleFonts.poppins(),
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          suffixIcon: suffixIcon,
          hintText: hint,
          hintStyle: GoogleFonts.poppins(),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: size.width * 0.03,
            vertical: size.height * 0.02,
          ),
        ),
      ),
    );
  }
}
