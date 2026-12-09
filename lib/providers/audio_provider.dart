import 'package:flutter/foundation.dart';

import '../core/constants/languages.dart';
import '../services/tts_service.dart';
import 'safe_notifier.dart';

enum AudioState { idle, playing, paused }

/// Text-to-speech playback state shared by the translator and phrasebook.
/// Only one item plays at a time; [playingId] says which.
class AudioProvider extends ChangeNotifier with SafeNotifier {
  AudioProvider(this._tts) {
    _tts.onEvent = _onEvent;
    _tts.onProgress = (offset) => _offset = offset;
  }

  final TtsService _tts;

  AudioState _state = AudioState.idle;
  String? _playingId;
  String? _text;
  AppLanguage? _language;
  int _offset = 0;
  int _resumeBase = 0;
  String? _error;

  AudioState get state => _state;
  String? get playingId => _playingId;
  String? get error => _error;

  bool isPlaying(String id) => _playingId == id && _state == AudioState.playing;
  bool isPaused(String id) => _playingId == id && _state == AudioState.paused;

  Future<bool> isLanguageAvailable(AppLanguage language) => _tts.isAvailable(language);

  /// Speaks [text]. Returns null on success or a message explaining why not.
  Future<String?> play(String id, String text, AppLanguage language) async {
    _error = null;
    if (!await _tts.isAvailable(language)) {
      _error = language == AppLanguage.kinyarwanda
          ? 'This device has no Kinyarwanda voice, so it cannot be read aloud. '
              'Show the text to the patient instead.'
          : 'No ${language.englishName} voice is installed. Install one in Android '
              'Settings > Text-to-speech.';
      notifyListeners();
      return _error;
    }
    _playingId = id;
    _text = text;
    _language = language;
    _offset = 0;
    _resumeBase = 0;
    _state = AudioState.playing;
    notifyListeners();
    try {
      await _tts.speak(text, language);
      return null;
    } catch (_) {
      _reset();
      _error = 'Text-to-speech failed. Please try again.';
      notifyListeners();
      return _error;
    }
  }

  /// Android has no true pause, so we stop and remember the position.
  Future<void> pause() async {
    if (_state != AudioState.playing) return;
    _resumeBase += _offset;
    _state = AudioState.paused;
    notifyListeners();
    await _tts.stop();
  }

  Future<void> resume() async {
    final text = _text;
    final language = _language;
    if (_state != AudioState.paused || text == null || language == null) return;
    final rest = _resumeBase < text.length ? text.substring(_resumeBase) : text;
    _offset = 0;
    _state = AudioState.playing;
    notifyListeners();
    await _tts.speak(rest, language);
  }

  Future<void> stop() async {
    _reset();
    notifyListeners();
    await _tts.stop();
  }

  void _onEvent(TtsEvent event) {
    switch (event) {
      case TtsEvent.started:
        break;
      case TtsEvent.completed:
        _reset();
        notifyListeners();
      case TtsEvent.cancelled:
        // Pausing cancels the utterance but must keep the paused state.
        if (_state != AudioState.paused) {
          _reset();
          notifyListeners();
        }
      case TtsEvent.error:
        _reset();
        _error = 'Text-to-speech stopped because of an error.';
        notifyListeners();
    }
  }

  void _reset() {
    _state = AudioState.idle;
    _playingId = null;
    _offset = 0;
    _resumeBase = 0;
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
