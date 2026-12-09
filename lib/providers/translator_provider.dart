import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/constants/languages.dart';
import '../core/utils/error_messages.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';
import '../models/phrase.dart';
import '../models/translation_result.dart';
import '../services/conversation_service.dart';
import '../services/translation_service.dart';
import 'safe_notifier.dart';

/// The live, two-sided conversation on the translator screen.
///
/// Messages stay only in memory until both people agree to save the
/// transcript. After that, each new turn is also added to Firestore.
class TranslatorProvider extends ChangeNotifier with SafeNotifier {
  TranslatorProvider({
    required TranslationService translationService,
    required ConversationService conversationService,
    required List<Phrase> Function() phrases,
    required TranslationMode Function() mode,
    required AppLanguage staffLanguage,
  })  : _translator = translationService,
        _conversations = conversationService,
        _phrases = phrases,
        _mode = mode,
        _staffLanguage = staffLanguage;

  final TranslationService _translator;
  final ConversationService _conversations;
  final List<Phrase> Function() _phrases;
  final TranslationMode Function() _mode;
  final Random _random = Random();

  AppLanguage _staffLanguage;
  final List<ChatMessage> _messages = [];
  Speaker _turn = Speaker.staff;
  Conversation? _saved;
  bool _saving = false;
  String? _syncError;

  /// Called after each successful translation (used for auto-speak).
  void Function(ChatMessage message)? onTranslated;

  AppLanguage get staffLanguage => _staffLanguage;
  AppLanguage get patientLanguage => _staffLanguage.other;
  AppLanguage languageOf(Speaker s) => s == Speaker.staff ? staffLanguage : patientLanguage;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get hasMessages => _messages.isNotEmpty;
  bool get hasFinishedMessages => _messages.any((m) => m.isDone);
  bool get isTranslating => _messages.any((m) => m.status == MessageStatus.translating);

  /// Whose turn it is to speak.
  Speaker get turn => _turn;
  Conversation? get savedConversation => _saved;
  bool get isSaved => _saved != null;
  bool get isSaving => _saving;
  String? get syncError => _syncError;

  ChatMessage? byId(String id) {
    for (final m in _messages) {
      if (m.id == id) return m;
    }
    return null;
  }

  void setTurn(Speaker speaker) {
    _turn = speaker;
    notifyListeners();
  }

  /// Swaps which language each side uses (e.g. an English-speaking patient).
  void swapLanguages() {
    _staffLanguage = _staffLanguage.other;
    notifyListeners();
  }

  void setStaffLanguage(AppLanguage language) {
    if (language == _staffLanguage) return;
    _staffLanguage = language;
    notifyListeners();
  }

  String _newId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(1 << 20).toRadixString(36)}';

  Future<void> send(Speaker speaker, String text, {bool spoken = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final source = languageOf(speaker);
    final message = ChatMessage(
      id: _newId(),
      speaker: speaker,
      sourceLanguage: source,
      targetLanguage: source.other,
      originalText: trimmed,
      createdAt: DateTime.now(),
      wasSpoken: spoken,
    );
    _messages.add(message);
    notifyListeners();
    await _translate(message);
  }

  Future<void> retry(String id) async {
    final message = byId(id);
    if (message == null) return;
    _replace(message.copyWith(status: MessageStatus.translating, clearError: true));
    await _translate(byId(id)!);
  }

  void remove(String id) {
    _messages.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  Future<void> _translate(ChatMessage message) async {
    try {
      final result = await _translator.translate(
        text: message.originalText,
        from: message.sourceLanguage,
        to: message.targetLanguage,
        phrasebook: _phrases(),
        mode: _mode(),
      );
      final done = message.copyWith(
        status: MessageStatus.done,
        translatedText: result.text,
        origin: result.origin,
        aiUncertain: result.uncertain,
        aiNote: result.note,
        clearError: true,
      );
      _replace(done);
      // The other person answers next.
      _turn = message.speaker.other;
      notifyListeners();
      onTranslated?.call(done);
      final saved = _saved;
      if (saved != null) await _sync(saved.id, done);
    } on TranslationException catch (e) {
      _replace(message.copyWith(status: MessageStatus.failed, errorMessage: e.message));
    } catch (e) {
      _replace(message.copyWith(status: MessageStatus.failed, errorMessage: ErrorMessages.from(e)));
    }
  }

  Future<void> _sync(String conversationId, ChatMessage message) async {
    try {
      await _conversations.appendMessage(conversationId, message);
      _syncError = null;
    } catch (e) {
      _syncError = 'Could not save the latest message: ${ErrorMessages.from(e)}';
    }
    notifyListeners();
  }

  /// Translates the translation back into the speaker's language so they can
  /// confirm the meaning survived. Returns an error message or null.
  Future<String?> checkMeaning(String id) async {
    final message = byId(id);
    final translated = message?.translatedText;
    if (message == null || translated == null) return 'Nothing to check yet.';
    try {
      final result = await _translator.translate(
        text: translated,
        from: message.targetLanguage,
        to: message.sourceLanguage,
        phrasebook: _phrases(),
        mode: _mode(),
      );
      _replace(byId(id)!.copyWith(backTranslation: result.text));
      return null;
    } on TranslationException catch (e) {
      return e.message;
    } catch (e) {
      return ErrorMessages.from(e);
    }
  }

  void markReported(String id) {
    final message = byId(id);
    if (message == null) return;
    _replace(message.copyWith(reported: true));
    final saved = _saved;
    if (saved != null) {
      _conversations.markMessageReported(saved.id, id).catchError((_) {});
    }
  }

  /// Saves the transcript after both people agreed. Returns an error or null.
  Future<String?> saveWithConsent({
    required String ownerId,
    required String title,
    required bool staffConsented,
    required bool patientConsented,
  }) async {
    if (!staffConsented || !patientConsented) {
      return 'Both people must agree before the conversation is saved.';
    }
    if (!hasFinishedMessages) return 'There are no translated messages to save yet.';
    _saving = true;
    notifyListeners();
    try {
      final now = DateTime.now();
      _saved = await _conversations.save(
        conversation: Conversation(
          id: '',
          ownerId: ownerId,
          title: title.trim().isEmpty ? 'Consultation' : title.trim(),
          staffLanguage: staffLanguage,
          patientLanguage: patientLanguage,
          referenceCode: ConversationService.generateReferenceCode(),
          createdAt: now,
          updatedAt: now,
          staffConsented: staffConsented,
          patientConsented: patientConsented,
        ),
        messages: _messages,
      );
      return null;
    } catch (e) {
      return ErrorMessages.from(e);
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  void clearSyncError() {
    _syncError = null;
    notifyListeners();
  }

  /// Stop saving new turns (e.g. the saved copy was deleted).
  void forgetSavedConversation(String id) {
    if (_saved?.id == id) {
      _saved = null;
      notifyListeners();
    }
  }

  /// Starts a fresh conversation. Nothing unsaved is kept.
  void clear() {
    _messages.clear();
    _turn = Speaker.staff;
    _saved = null;
    _syncError = null;
    notifyListeners();
  }

  void _replace(ChatMessage updated) {
    final i = _messages.indexWhere((m) => m.id == updated.id);
    if (i == -1) return;
    _messages[i] = updated;
    notifyListeners();
  }
}
