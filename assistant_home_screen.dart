import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/backend_api_service.dart';
import '../services/voice_service.dart';
import '../services/device_actions_service.dart';

class AssistantHomeScreen extends StatefulWidget {
  const AssistantHomeScreen({super.key});
  @override
  State<AssistantHomeScreen> createState() => _AssistantHomeScreenState();
}

class _AssistantHomeScreenState extends State<AssistantHomeScreen> {
  final _inputCtrl = TextEditingController();
  final List<Map<String, String>> _messages = [];
  String userName = 'User';
  String dob = '';
  String aiName = 'Mubnex';
  String voiceLang = 'ur';
  String voiceGender = 'female';
  bool isListening = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('user_name') ?? 'User';
      dob = prefs.getString('user_dob') ?? '';
      aiName = prefs.getString('ai_name') ?? 'Mubnex';
      voiceLang = prefs.getString('voice_lang') ?? 'ur';
      voiceGender = prefs.getString('voice_gender') ?? 'female';
    });
    await VoiceService.initSpeech();
    final update = await BackendApiService.checkForUpdates('1.0.0');
    if (update != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('New Mubnex ${update['version']} available: ${update['notes']}')),
      );
    }
  }

  Future<void> _handleCommand(String text) async {
    if (text.trim().isEmpty) return;
    setState(() => _messages.add({'sender': 'user', 'text': text}));
    _inputCtrl.clear();

    final lower = text.toLowerCase();
    if (lower.contains('call') || lower.contains('dial')) {
      final match = RegExp(r'\+?\d[\d\s-]{6,}').firstMatch(text);
      if (match != null) await DeviceActionsService.dialNumber(match.group(0)!);
    } else if (lower.contains('sms')) {
      await DeviceActionsService.sendSms('', text);
    } else if (lower.contains('video') || lower.contains('gallery')) {
      await DeviceActionsService.pickAndShareGalleryVideo('Shared via $aiName');
    }

    final reply = await BackendApiService.sendAiMessage(
      message: text,
      userName: userName,
      dob: dob,
      aiName: aiName,
      voiceLang: voiceLang,
    );
    setState(() => _messages.add({'sender': 'ai', 'text': reply}));
    await VoiceService.speak(reply, language: voiceLang, gender: voiceGender);
  }

  Future<void> _fullClose() async {
    await VoiceService.stopSpeaking();
    await DeviceActionsService.fullCloseBackgroundService();
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$aiName AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new, color: Colors.redAccent),
            tooltip: 'Full Close',
            onPressed: _fullClose,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isUser = m['sender'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFF6366F1) : const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(m['text'] ?? ''),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(isListening ? Icons.graphic_eq : Icons.mic, color: const Color(0xFF00F0FF)),
                    onPressed: () async {
                      setState(() => isListening = true);
                      await VoiceService.startListening(
                        language: voiceLang,
                        onResult: (txt) {
                          setState(() => isListening = false);
                          _handleCommand(txt);
                        },
                      );
                    },
                  ),
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      decoration: const InputDecoration(hintText: 'Ask Mubnex...'),
                      onSubmitted: _handleCommand,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFF00F0FF)),
                    onPressed: () => _handleCommand(_inputCtrl.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
