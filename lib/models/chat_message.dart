import '../core/constants/languages.dart';
import '../core/utils/date_format.dart';
import '../core/utils/translation_safety.dart';
import 'translation_result.dart';

enum MessageStatus { translating, done, failed }

/// One turn in a conversation: what one person said, and its translation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.speaker,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.originalText,
    required this.createdAt,
    this.translatedText,
    this.status = MessageStatus.translating,
    this.errorMessage,
    this.origin = TranslationOrigin.ai,
    this.aiUncertain = false,
    this.aiNote,
    this.backTranslation,
    this.wasSpoken = false,
    this.reported = false,
  });

  final String id;
  final Speaker speaker;
  final AppLanguage sourceLanguage;
  final AppLanguage targetLanguage;
  final String originalText;
  final String? translatedText;
  final DateTime createdAt;
  final MessageStatus status;
  final String? errorMessage;
  final TranslationOrigin origin;
  final bool aiUncertain;
  final String? aiNote;

  /// The translation translated back into the original language, so the
  /// speaker can confirm the meaning survived.
  final String? backTranslation;

  /// The text came from speech recognition (the audio itself is never stored).
  final bool wasSpoken;
  final bool reported;

  bool get isDone => status == MessageStatus.done && translatedText != null;

  SafetyReport get safety => isDone
      ? TranslationSafety.check(
          original: originalText,
          translation: translatedText!,
          sourceLanguage: sourceLanguage,
          targetLanguage: targetLanguage,
          aiUncertain: aiUncertain,
        )
      : const SafetyReport();

  /// Text to show on a given side of the split screen.
  String textFor(AppLanguage sideLanguage) =>
      sideLanguage == sourceLanguage ? originalText : (translatedText ?? '');

  ChatMessage copyWith({
    String? translatedText,
    MessageStatus? status,
    String? errorMessage,
    bool clearError = false,
    TranslationOrigin? origin,
    bool? aiUncertain,
    String? aiNote,
    String? backTranslation,
    bool? reported,
  }) {
    return ChatMessage(
      id: id,
      speaker: speaker,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      originalText: originalText,
      createdAt: createdAt,
      translatedText: translatedText ?? this.translatedText,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      origin: origin ?? this.origin,
      aiUncertain: aiUncertain ?? this.aiUncertain,
      aiNote: aiNote ?? this.aiNote,
      backTranslation: backTranslation ?? this.backTranslation,
      wasSpoken: wasSpoken,
      reported: reported ?? this.reported,
    );
  }

  Map<String, dynamic> toMap() => {
        'speaker': speaker.id,
        'sourceLanguage': sourceLanguage.code,
        'targetLanguage': targetLanguage.code,
        'originalText': originalText,
        'translatedText': translatedText,
        'origin': origin.name,
        'aiUncertain': aiUncertain,
        'wasSpoken': wasSpoken,
        'reported': reported,
        'createdAt': createdAt,
      };

  factory ChatMessage.fromMap(String id, Map<String, dynamic> map) {
    return ChatMessage(
      id: id,
      speaker: Speaker.fromId(map['speaker'] as String?),
      sourceLanguage: AppLanguage.fromCode(map['sourceLanguage'] as String?),
      targetLanguage: AppLanguage.fromCode(map['targetLanguage'] as String?),
      originalText: map['originalText'] as String? ?? '',
      translatedText: map['translatedText'] as String?,
      createdAt: DateFormatter.read(map['createdAt']) ?? DateTime.now(),
      status: MessageStatus.done,
      origin: TranslationOrigin.fromName(map['origin'] as String?),
      aiUncertain: map['aiUncertain'] as bool? ?? false,
      wasSpoken: map['wasSpoken'] as bool? ?? false,
      reported: map['reported'] as bool? ?? false,
    );
  }
}
