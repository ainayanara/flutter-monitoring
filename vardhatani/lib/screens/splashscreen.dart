import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Pindah ke Onboarding setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacementNamed(context, '/onboarding');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/img/logo_vt.png', width: 120),
            const SizedBox(height: 20),
            RichText(
              text: TextSpan(
                style: GoogleFonts.mansalva(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
                children: const [
                  TextSpan(text: 'VardhaTani', style: TextStyle(color: AppConstants.greenDark)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}