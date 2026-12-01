import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/voice_service.dart';
import '../services/backend_api_service.dart';
import '../services/device_actions_service.dart';
import 'assistant_home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '2000-01-15');
  final _aiNameCtrl = TextEditingController(text: 'Mubnex');
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String voiceLang = 'ur';
  String voiceGender = 'female';

  @override
  void initState() {
    super.initState();
    _speakGuidance();
  }

  Future<void> _speakGuidance() async {
    final prefs = await SharedPreferences.getInstance();
    voiceLang = prefs.getString('voice_lang') ?? 'ur';
    voiceGender = prefs.getString('voice_gender') ?? 'female';
    final msg = voiceLang == 'ur'
        ? 'Yahan aap apna personal naam enter karein, neeche apni date of birth enter karein, aur neeche mera naam enter karein.'
        : 'Please enter your personal name here, your date of birth below, and enter my AI name below that.';
    await VoiceService.speak(msg, language: voiceLang, gender: voiceGender);
  }

  Future<void> _saveAndFinish() async {
    await [
      Permission.microphone,
      Permission.phone,
      Permission.sms,
      Permission.contacts,
      Permission.notification,
      Permission.locationWhenInUse,
    ].request();

    final prefs = await SharedPreferences.getInstance();
    final name = _nameCtrl.text.trim().isEmpty ? 'User' : _nameCtrl.text.trim();
    final aiName = _aiNameCtrl.text.trim().isEmpty ? 'Mubnex' : _aiNameCtrl.text.trim();

    await prefs.setString('user_name', name);
    await prefs.setString('user_dob', _dobCtrl.text.trim());
    await prefs.setString('ai_name', aiName);
    await prefs.setString('user_email', _emailCtrl.text.trim());
    await prefs.setString('user_phone', _phoneCtrl.text.trim());
    await prefs.setBool('setup_done', true);

    try {
      await BackendApiService.registerOrLogin(
        name: name,
        dob: _dobCtrl.text.trim(),
        aiName: aiName,
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        password: _passCtrl.text.trim(),
        location: 'Consented Location Active',
        appVersion: '1.0.0',
      );
    } catch (_) {}

    await DeviceActionsService.startPersistentNotification(aiName);

    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AssistantHomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mubnex Setup & Login')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Personal Name')),
          const SizedBox(height: 12),
          TextField(controller: _dobCtrl, decoration: const InputDecoration(labelText: 'Date of Birth (YYYY-MM-DD)')),
          const SizedBox(height: 12),
          TextField(controller: _aiNameCtrl, decoration: const InputDecoration(labelText: 'AI Assistant Name (e.g. Mubnex)')),
          const SizedBox(height: 12),
          TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email Address')),
          const SizedBox(height: 12),
          TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Mobile Number')),
          const SizedBox(height: 12),
          TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00F0FF),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: _saveAndFinish,
            child: const Text('Allow Permissions & Start AI', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
