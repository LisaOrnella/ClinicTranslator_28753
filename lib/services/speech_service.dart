import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../core/constants/languages.dart';

/// Wraps the device speech recogniser. The microphone is used only between
/// an explicit tap on "Speak" and stop/cancel. No audio is recorded or stored:
/// only the recognised text is returned.
class SpeechService {
  final SpeechToText _speech = SpeechToText();

  bool _initialised = false;
  bool _available = false;
  List<LocaleName> _locales = const [];

  void Function(String error)? _onError;
  void Function(String status)? _onStatus;

  bool get isListening => _speech.isListening;

  /// Initialises once. Returns false when the microphone permission is denied
  /// or the device has no speech recogniser.
  Future<bool> init() async {
    if (_initialised) return _available;
    _available = await _speech.initialize(
      onError: (SpeechRecognitionError e) => _onError?.call(e.errorMsg),
      onStatus: (status) => _onStatus?.call(status),
    );
    _initialised = true;
    if (_available) {
      _locales = await _speech.locales();
    }
    return _available;
  }

  /// Finds a recogniser locale for [language] (e.g. en_US, rw_RW), or null if
  /// the device does not support it. Kinyarwanda is missing on many devices.
  String? localeFor(AppLanguage language) {
    final prefix = language.speechLocalePrefix.toLowerCase();
    LocaleName? best;
    for (final l in _locales) {
      final id = l.localeId.toLowerCase().replaceAll('-', '_');
      if (id == '${prefix}_rw' || (language == AppLanguage.english && id == 'en_us')) {
        return l.localeId;
      }
      if (id == prefix || id.startsWith('${prefix}_')) best ??= l;
    }
    if (best != null) return best.localeId;
    // In a browser (Chrome/Edge Web Speech API) the list of languages is
    // usually empty, but recognition still works when given a language tag.
    // Unsupported languages then fail with a clear error instead.
    if (kIsWeb) return language == AppLanguage.english ? 'en-US' : 'rw-RW';
    return null;
  }

  Future<void> start({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    required void Function(String error) onError,
    required void Function(String status) onStatus,
    void Function(double level)? onSoundLevel,
  }) async {
    _onError = onError;
    _onStatus = onStatus;
    await _speech.listen(
      localeId: localeId,
      listenFor: const Duration(seconds: 45),
      pauseFor: const Duration(seconds: 4),
      onSoundLevelChange: onSoundLevel,
      onResult: (SpeechRecognitionResult r) => onResult(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  Future<void> stop() => _speech.stop();

  Future<void> cancel() => _speech.cancel();

  /// Converts recogniser error codes into plain language.
  static String describeError(String code) {
    switch (code) {
    // Browser (Web Speech API) error codes
      case 'not-allowed':
      case 'service-not-allowed':
        return 'Microphone access was blocked. Click the microphone icon in the browser address bar, allow it, then try again.';
      case 'no-speech':
        return 'Nothing was heard. Check your microphone, tap the mic and start speaking.';
      case 'audio-capture':
        return 'No microphone was found on this computer. Please type instead.';
      case 'network':
        return 'Speech recognition in the browser needs internet. Check your connection or type instead.';
      case 'language-not-supported':
        return 'This browser cannot recognise this language. Please type instead.';
      case 'aborted':
        return 'Listening was stopped.';
    // Android error codes
      case 'error_no_match':
        return 'No speech was recognised. Try again and speak clearly, or type instead.';
      case 'error_speech_timeout':
        return 'Nothing was heard. Tap the microphone and start speaking.';
      case 'error_insufficient_permissions':
      case 'error_permission':
        return 'Microphone permission is off. Allow it in Android settings, or type instead.';
      case 'error_network':
      case 'error_network_timeout':
      case 'error_server':
      case 'error_server_disconnected':
        return 'Speech recognition needs internet on this device. Check your connection or type instead.';
      case 'error_language_not_supported':
      case 'error_language_unavailable':
        return 'This language is not supported by the speech recogniser on this device. Please type instead.';
      case 'error_busy':
        return 'The speech recogniser is busy. Wait a second and try again.';
      case 'error_audio_error':
        return 'The microphone could not be used. On the emulator, enable the host microphone (see Help).';
      default:
        return 'Speech recognition stopped ($code). You can try again or type.';
    }
  }
}