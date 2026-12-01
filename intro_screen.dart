import 'package:flutter/material.dart';
import '../services/voice_service.dart';
import 'profile_setup_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();
    VoiceService.speak('Mubnex', language: 'en', gender: 'female');
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfileSetupScreen()));
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03050C),
      body: Center(
        child: FadeTransition(
          opacity: _ctrl,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.smart_toy_outlined, size: 80, color: Color(0xFF00F0FF)),
              SizedBox(height: 20),
              Text(
                'M U B N E X',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                  color: Colors.white,
                  shadows: [Shadow(color: Color(0xFF00F0FF), blurRadius: 24)],
                ),
              ),
              SizedBox(height: 28),
              Text(
                'Made by Mubashar Ali',
                style: TextStyle(fontSize: 14, letterSpacing: 2, color: Color(0xFF00F0FF)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
