import 'package:flutter/foundation.dart';

import '../core/constants/languages.dart';
import '../services/speech_service.dart';
import 'safe_notifier.dart';

enum VoiceState {
  /// Nothing happening, ready to listen.
  ready,

  /// Microphone is on (only after the user tapped "Speak").
  listening,

  /// Speech was turned into text; the user can edit it before sending.
  recognized,

  /// The device has no recogniser for this language.
  unsupported,
  error,
}

/// Speech-to-text state. One person speaks at a time ([activeSpeaker]).
class VoiceProvider extends ChangeNotifier with SafeNotifier {
  VoiceProvider(this._speech);

  final SpeechService _speech;

  VoiceState _state = VoiceState.ready;
  Speaker? _activeSpeaker;
  String _words = '';
  double _level = 0;
  String? _message;

  VoiceState get state => _state;
  Speaker? get activeSpeaker => _activeSpeaker;
  String get words => _words;

  /// Microphone input level, roughly 0..1, for the listening animation.
  double get level => _level;
  String? get message => _message;

  bool isListeningFor(Speaker s) => _state == VoiceState.listening && _activeSpeaker == s;

  /// Checks support without starting the microphone.
  Future<bool> supports(AppLanguage language) async {
    if (!await _speech.init()) return false;
    return _speech.localeFor(language) != null;
  }

  /// Starts listening for [speaker] in [language]. [onText] receives partial
  /// and final text so the screen can show it in the editable text box.
  Future<void> start({
    required Speaker speaker,
    required AppLanguage language,
    required void Function(String text) onText,
  }) async {
    if (_state == VoiceState.listening) await stop();
    _activeSpeaker = speaker;
    _words = '';
    _message = null;

    final ok = await _speech.init();
    if (!ok) {
      _state = VoiceState.error;
      _message = 'Speech recognition is unavailable. Check that the microphone '
          'permission is allowed and that Google speech services are installed. '
          'You can always type instead.';
      notifyListeners();
      return;
    }
    final locale = _speech.localeFor(language);
    if (locale == null) {
      _state = VoiceState.unsupported;
      _message = language == AppLanguage.kinyarwanda
          ? 'Kinyarwanda speech recognition is not available on this device. '
              'Please type instead. (Mwandike, mwihangane.)'
          : 'English speech recognition is not available on this device. Please type instead.';
      notifyListeners();
      return;
    }

    _state = VoiceState.listening;
    notifyListeners();
    try {
      await _speech.start(
        localeId: locale,
        onResult: (words, isFinal) {
          _words = words;
          onText(words);
          if (isFinal) {
            _state = words.trim().isEmpty ? VoiceState.ready : VoiceState.recognized;
          }
          notifyListeners();
        },
        onSoundLevel: (level) {
          // Android reports roughly -2..10 dB; map to 0..1.
          _level = ((level + 2) / 12).clamp(0.0, 1.0);
          notifyListeners();
        },
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') &&
              _state == VoiceState.listening) {
            _state = _words.trim().isEmpty ? VoiceState.ready : VoiceState.recognized;
            _level = 0;
            notifyListeners();
          }
        },
        onError: (code) {
          _state = VoiceState.error;
          _level = 0;
          _message = SpeechService.describeError(code);
          notifyListeners();
        },
      );
    } catch (_) {
      _state = VoiceState.error;
      _message = 'The microphone could not start. Please type instead.';
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await _speech.stop();
    _level = 0;
    _state = _words.trim().isEmpty ? VoiceState.ready : VoiceState.recognized;
    notifyListeners();
  }

  Future<void> cancel() async {
    await _speech.cancel();
    reset();
  }

  /// Back to ready, e.g. after the recognised text was sent.
  void reset() {
    _state = VoiceState.ready;
    _words = '';
    _level = 0;
    _message = null;
    _activeSpeaker = null;
    notifyListeners();
  }
}
