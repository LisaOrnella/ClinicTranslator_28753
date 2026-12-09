import 'package:flutter_tts/flutter_tts.dart';

import '../core/constants/languages.dart';

enum TtsEvent { started, completed, cancelled, error }

/// Wraps the device text-to-speech engine.
class TtsService {
  TtsService() {
    _tts.setStartHandler(() => onEvent?.call(TtsEvent.started));
    _tts.setCompletionHandler(() => onEvent?.call(TtsEvent.completed));
    _tts.setCancelHandler(() => onEvent?.call(TtsEvent.cancelled));
    _tts.setErrorHandler((_) => onEvent?.call(TtsEvent.error));
    _tts.setProgressHandler((text, start, end, word) => onProgress?.call(start));
  }

  final FlutterTts _tts = FlutterTts();
  final Map<AppLanguage, bool> _availability = {};

  void Function(TtsEvent event)? onEvent;

  /// Character offset of the word being spoken, used to resume after pause.
  void Function(int offset)? onProgress;

  /// Whether the device has a voice for [language]. Kinyarwanda voices are
  /// not included in most Android text-to-speech engines.
  Future<bool> isAvailable(AppLanguage language) async {
    final cached = _availability[language];
    if (cached != null) return cached;
    bool available;
    try {
      final result = await _tts.isLanguageAvailable(language.ttsLocale);
      available = result == true || result == 1;
    } catch (_) {
      available = false;
    }
    _availability[language] = available;
    return available;
  }

  Future<void> speak(String text, AppLanguage language, {double rate = 0.45}) async {
    await _tts.stop();
    await _tts.setLanguage(language.ttsLocale);
    await _tts.setSpeechRate(rate);
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
