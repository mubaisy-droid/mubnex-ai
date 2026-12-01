import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/language_screen.dart';
import 'screens/assistant_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final bool isSetupDone = prefs.getBool('setup_done') ?? false;
  runApp(MubnexApp(isSetupDone: isSetupDone));
}

class MubnexApp extends StatelessWidget {
  final bool isSetupDone;
  const MubnexApp({super.key, required this.isSetupDone});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mubnex AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050811),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00F0FF),
          secondary: Color(0xFF6366F1),
        ),
      ),
      home: isSetupDone ? const AssistantHomeScreen() : const LanguageScreen(),
    );
  }
}
