import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat(reverse: true); 

    _animation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: const Offset(0, 0.5),  
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut, 
    ));

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [ 
            SlideTransition(
              position: _animation,
              child: Image.asset(
                'assets/bola.png',
                width: 80,
                height: 80,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Paraíso Country Club',
              style: GoogleFonts.pacifico(
                fontSize: 36,
                color: AppColors.primaryGreen ,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
  