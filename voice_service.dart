import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  static final FlutterTts _tts = FlutterTts();
  static final SpeechToText _stt = SpeechToText();

  static Future<void> speak(
    String text, {
    String language = 'ur',
    String gender = 'female',
  }) async {
    await _tts.stop();
    await _tts.setLanguage(language == 'ur' ? 'ur-PK' : 'en-US');
    await _tts.setSpeechRate(0.52);
    await _tts.setPitch(gender == 'female' ? 1.15 : 0.85);
    await _tts.speak(text);
  }

  static Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  static Future<bool> initSpeech() async {
    return await _stt.initialize();
  }

  static Future<void> startListening({
    required String language,
    required Function(String recognizedText) onResult,
  }) async {
    await _stt.listen(
      localeId: language == 'ur' ? 'ur_PK' : 'en_US',
      onResult: (res) {
        if (res.finalResult) {
          onResult(res.recognizedWords);
        }
      },
    );
  }

  static Future<void> stopListening() async {
    await _stt.stop();
  }
}
