import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'intro_screen.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String appLang = 'en';
  String voiceLang = 'ur';
  String voiceGender = 'female';

  Future<void> _continue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', appLang);
    await prefs.setString('voice_lang', voiceLang);
    await prefs.setString('voice_gender', voiceGender);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const IntroScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.translate, size: 48, color: Color(0xFF00F0FF)),
              const SizedBox(height: 16),
              Text(
                appLang == 'ur' ? 'Apni Zaban Muntakhib Karein' : 'Choose Your Languages',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 28),
              _selectorCard('App Interface Language', appLang, (v) => setState(() => appLang = v)),
              const SizedBox(height: 16),
              _selectorCard('Voice & Speaking Language', voiceLang, (v) => setState(() => voiceLang = v)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Female Voice')),
                      selected: voiceGender == 'female',
                      onSelected: (_) => setState(() => voiceGender = 'female'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Male Voice')),
                      selected: voiceGender == 'male',
                      onSelected: (_) => setState(() => voiceGender = 'male'),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00F0FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _continue,
                child: const Text('Launch Mubnex', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _selectorCard(String title, String val, Function(String) onPick) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1121),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyan.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('English')),
                  selected: val == 'en',
                  onSelected: (_) => onPick('en'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Urdu / اردو')),
                  selected: val == 'ur',
                  onSelected: (_) => onPick('ur'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
