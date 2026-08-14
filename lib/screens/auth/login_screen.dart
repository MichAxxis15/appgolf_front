import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:golf_location/constants/terms_text.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool acceptTerms = false;
  bool showPassword = false;
  bool _revealed = false;

  late final AnimationController _revealController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final Animation<Offset> _slideAnimation = Tween<Offset>(
    begin: const Offset(0, 0.15),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(parent: _revealController, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _fadeAnimation = CurvedAnimation(
    parent: _revealController,
    curve: Curves.easeOut,
  );

  late final TapGestureRecognizer _termsTapRecognizer = TapGestureRecognizer()
    ..onTap = _openTermsModal;

  // Sombra que se aplica al texto blanco sobre el panel de vidrio para
  // garantizar legibilidad sobre fotos claras/brillantes.
  static const List<Shadow> _legibilityShadow = [
    Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 1)),
  ];

  @override
  void dispose() {
    _revealController.dispose();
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

  void _revealForm() {
    if (_revealed) return;
    setState(() => _revealed = true);
    _revealController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Foto de golf a pantalla completa, siempre visible.
          Positioned.fill(
            child: Image.asset(
              'assets/paraiso_movil.png',
              fit: BoxFit.cover,
            ),
          ),

          // Estado 1: solo logo, invita a tocar. Se oculta al revelar el
          // formulario (el panel de Estado 2 cubre toda la pantalla).
          if (!_revealed)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _revealForm,
                child: Align(
                  alignment: const Alignment(0, -0.55),
                  child: Image.asset(
                    'assets/paraiso_logo.png',
                    width: size.width * 0.77,
                    height: size.width * 0.77,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

          // Estado 2: panel de vidrio esmerilado con el formulario.
          if (_revealed)
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: _GlassPanel(
                  size: size,
                  emailController: emailController,
                  passwordController: passwordController,
                  showPassword: showPassword,
                  onToggleShowPassword: () {
                    setState(() => showPassword = !showPassword);
                  },
                  acceptTerms: acceptTerms,
                  onAcceptTermsChanged: (value) {
                    setState(() => acceptTerms = value ?? false);
                  },
                  termsTapRecognizer: _termsTapRecognizer,
                  onSubmit: () {
                    if (!acceptTerms) {
                      _showTermsDialog();
                      return;
                    }
                    Navigator.pushReplacementNamed(context, '/welcome');
                  },
                  legibilityShadow: _legibilityShadow,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.size,
    required this.emailController,
    required this.passwordController,
    required this.showPassword,
    required this.onToggleShowPassword,
    required this.acceptTerms,
    required this.onAcceptTermsChanged,
    required this.termsTapRecognizer,
    required this.onSubmit,
    required this.legibilityShadow,
  });

  final Size size;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool showPassword;
  final VoidCallback onToggleShowPassword;
  final bool acceptTerms;
  final ValueChanged<bool?> onAcceptTermsChanged;
  final TapGestureRecognizer termsTapRecognizer;
  final VoidCallback onSubmit;
  final List<Shadow> legibilityShadow;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          // Vidrio esmerilado: blanco translúcido al 18% (subido desde el
          // 10% del mockup) para que el texto siga siendo legible sobre
          // fotos claras/brillantes, como pidió el usuario.
          color: Colors.white.withValues(alpha: 0.18),
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: size.height * 0.03),
                  Center(
                    child: Image.asset(
                      'assets/paraiso_logo.png',
                      width: size.width * 0.6,
                      height: size.width * 0.6,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),
                  _GlassLabel('Usuario / Correo', shadow: legibilityShadow),
                  const SizedBox(height: 6),
                  _GlassField(
                    controller: emailController,
                    hint: 'Correo electrónico',
                    icon: Icons.email_outlined,
                  ),
                  SizedBox(height: size.height * 0.02),
                  _GlassLabel('Contraseña', shadow: legibilityShadow),
                  const SizedBox(height: 6),
                  _GlassField(
                    controller: passwordController,
                    hint: 'Contraseña',
                    icon: Icons.lock_outline,
                    obscureText: !showPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        showPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: AppColors.white,
                      ),
                      onPressed: onToggleShowPassword,
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  // Ligero oscurecimiento detrás del texto del checkbox
                  // para reforzar el contraste sobre el fondo brillante.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: acceptTerms,
                          onChanged: onAcceptTermsChanged,
                          activeColor: AppColors.thirdGreen,
                          checkColor: AppColors.white,
                          side: const BorderSide(color: AppColors.white),
                        ),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: GoogleFonts.poppins(
                                color: AppColors.white,
                                fontSize: size.width * 0.038,
                                shadows: legibilityShadow,
                              ),
                              children: [
                                const TextSpan(text: 'Acepto '),
                                TextSpan(
                                  text: 'términos y condiciones',
                                  style: TextStyle(
                                    color: AppColors.thirdGreen,
                                    decoration: TextDecoration.underline,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  recognizer: termsTapRecognizer,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: size.height * 0.025),
                  // Botón "Ingresar": deshabilitado hasta que se acepten
                  // los términos, visualmente distinto en cada estado.
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: acceptTerms ? onSubmit : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black,
                        disabledBackgroundColor: AppColors.black.withValues(
                          alpha: 0.35,
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: size.height * 0.02,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Ingresar',
                        style: GoogleFonts.poppins(
                          color: acceptTerms
                              ? AppColors.white
                              : AppColors.white.withValues(alpha: 0.6),
                          fontSize: size.width * 0.05,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassLabel extends StatelessWidget {
  const _GlassLabel(this.text, {required this.shadow});

  final String text;
  final List<Shadow> shadow;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        color: AppColors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        shadows: shadow,
      ),
    );
  }
}

class _GlassField extends StatelessWidget {
  const _GlassField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.6)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: GoogleFonts.poppins(color: AppColors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppColors.white),
          suffixIcon: suffixIcon,
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: AppColors.white.withValues(alpha: 0.75),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
