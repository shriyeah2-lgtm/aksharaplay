import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Device-local Text-to-Speech and Speech Recognition wrapper.
/// - Never records or stores audio files.
/// - Never uploads voice recordings to the AksharaPlay backend.
/// - Gracefully reports when Tamil/offline STT is unavailable so games offer alternative reading mode.
class SpeechService {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _stt = stt.SpeechToText();
  bool _sttInitialized = false;

  String localeForLanguage(String langCode) {
    switch (langCode) {
      case 'ta':
        return 'ta-IN';
      case 'hi':
        return 'hi-IN';
      default:
        return 'en-IN';
    }
  }

  Future<bool> speak(String text, {required String languageCode}) async {
    try {
      final locale = localeForLanguage(languageCode);
      await _tts.setLanguage(locale);
      await _tts.setSpeechRate(0.42); // Calm, child-friendly pace
      await _tts.setPitch(1.0);
      await _tts.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  /// Returns true only when language supports STT AND device reports availability.
  Future<bool> isSttAvailableForLanguage({
    required String languageCode,
    required bool isOnline,
  }) async {
    // Tamil STT is unavailable/unconsistent offline on most Android devices.
    if (languageCode == 'ta') return false;
    // Do not invoke internet-dependent speech recognition while offline.
    if (!isOnline) return false;
    try {
      if (!_sttInitialized) {
        _sttInitialized = await _stt.initialize();
      }
      if (!_sttInitialized) return false;
      final locales = await _stt.locales();
      final prefix = languageCode == 'hi' ? 'hi' : 'en';
      return locales.any((l) => l.localeId.toLowerCase().startsWith(prefix));
    } catch (_) {
      return false;
    }
  }

  Future<void> listenOnce({
    required String languageCode,
    required void Function(String recognized) onResult,
    required void Function(String error) onError,
  }) async {
    try {
      if (!_sttInitialized) {
        _sttInitialized = await _stt.initialize(onError: (e) => onError(e.errorMsg));
      }
      if (!_sttInitialized) {
        onError('Speech recognition is unavailable on this device.');
        return;
      }
      await _stt.listen(
        listenOptions: stt.SpeechListenOptions(
          localeId: localeForLanguage(languageCode),
          listenFor: const Duration(seconds: 7),
          pauseFor: const Duration(seconds: 3),
          listenMode: stt.ListenMode.dictation,
          cancelOnError: true,
        ),
        onResult: (res) {
          if (res.finalResult) {
            onResult(res.recognizedWords);
          }
        },
      );
    } catch (_) {
      onError('Could not start the microphone. Try the listen-and-match activity instead!');
    }
  }

  Future<void> stopListening() async {
    try {
      await _stt.stop();
    } catch (_) {}
  }
}
