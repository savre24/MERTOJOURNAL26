import 'dart:async';
import 'package:flutter/material.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to MainScreen after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Or adapt to system theme
      body: Center(
        child: Image.asset(
          'assets/splash_main.png',
          width: 250, // Adjust size as needed
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
             return const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.broken_image, size: 50, color: Colors.grey),
                   SizedBox(height: 10),
                   Text("Missing assets/splash_main.png", style: TextStyle(color: Colors.grey))
                ],
             );
          },
        ),
      ),
    );
  }
}
