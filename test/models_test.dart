import 'package:clinic_translator/core/constants/languages.dart';
import 'package:clinic_translator/core/constants/roles.dart';
import 'package:clinic_translator/models/app_user.dart';
import 'package:clinic_translator/models/chat_message.dart';
import 'package:clinic_translator/models/conversation.dart';
import 'package:clinic_translator/models/translation_report.dart';
import 'package:clinic_translator/models/translation_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 30, 14, 5);

  test('ChatMessage round trip and side text', () {
    final m = ChatMessage(
      id: 'm1',
      speaker: Speaker.patient,
      sourceLanguage: AppLanguage.kinyarwanda,
      targetLanguage: AppLanguage.english,
      originalText: 'Ndababara umutwe',
      translatedText: 'I have a headache',
      createdAt: now,
      status: MessageStatus.done,
      origin: TranslationOrigin.ai,
      wasSpoken: true,
    );
    final copy = ChatMessage.fromMap('m1', m.toMap());
    expect(copy.speaker, Speaker.patient);
    expect(copy.translatedText, 'I have a headache');
    expect(copy.wasSpoken, isTrue);
    expect(copy.textFor(AppLanguage.english), 'I have a headache');
    expect(copy.textFor(AppLanguage.kinyarwanda), 'Ndababara umutwe');
  });

  test('Conversation stores consent from both sides', () {
    final c = Conversation(
      id: 'c1',
      ownerId: 'u1',
      title: 'Consultation',
      staffLanguage: AppLanguage.english,
      patientLanguage: AppLanguage.kinyarwanda,
      referenceCode: 'ABC234',
      createdAt: now,
      updatedAt: now,
    );
    final map = c.toMap();
    expect((map['consent'] as Map)['staff'], isTrue);
    expect((map['consent'] as Map)['patient'], isTrue);
    final back = Conversation.fromMap('c1', map);
    expect(back.referenceCode, 'ABC234');
    expect(back.patientLanguage, AppLanguage.kinyarwanda);
  });

  test('AppUser never writes isReviewer=true and editable map excludes it', () {
    final u = AppUser(uid: 'u1', fullName: 'Lisa Uwase', email: 'l@x.rw', role: UserRole.nurse, createdAt: now);
    expect(u.toCreateMap()['isReviewer'], isFalse);
    expect(u.toEditableMap().containsKey('isReviewer'), isFalse);
    expect(u.initials, 'LU');
    expect(u.firstName, 'Lisa');
  });

  test('TranslationReport defaults to pending', () {
    final r = TranslationReport(
      id: '',
      reporterId: 'u1',
      sourceLanguage: AppLanguage.english,
      targetLanguage: AppLanguage.kinyarwanda,
      originalText: 'Hello',
      translatedText: 'Muraho',
      category: ReportCategory.grammarIssue,
      createdAt: now,
    );
    expect(r.toMap()['status'], 'pending');
    expect(r.toMap()['category'], 'grammar_issue');
    expect(r.languagePair, 'EN → RW');
  });

  test('languages: only English and Kinyarwanda', () {
    expect(AppLanguage.values.map((l) => l.code), ['en', 'rw']);
    expect(AppLanguage.fromCode('fr'), AppLanguage.english);
  });
}
