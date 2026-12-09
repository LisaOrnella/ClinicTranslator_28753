import 'package:clinic_translator/core/constants/languages.dart';
import 'package:clinic_translator/core/utils/translation_safety.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('numbers kept: no warnings', () {
    final r = TranslationSafety.check(
      original: 'Take 1 tablet 3 times a day.',
      translation: 'Fata ikinini 1 inshuro 3 ku munsi.',
      sourceLanguage: AppLanguage.english,
      targetLanguage: AppLanguage.kinyarwanda,
    );
    expect(r.numbersChanged, isFalse);
    expect(r.hasWarnings, isFalse);
    expect(r.isHighRisk, isTrue, reason: 'mentions tablets and frequency');
  });

  test('changed dose is detected', () {
    final r = TranslationSafety.check(
      original: 'Take 500 mg every 8 hours',
      translation: 'Fata mg 50 buri masaha 8',
      sourceLanguage: AppLanguage.english,
      targetLanguage: AppLanguage.kinyarwanda,
    );
    expect(r.missingNumbers, ['500']);
    expect(r.addedNumbers, ['50']);
    expect(r.hasWarnings, isTrue);
  });

  test('repeated numbers are compared as a multiset', () {
    final r = TranslationSafety.check(
      original: 'Take 2 tablets 2 times a day',
      translation: 'Fata ibinini 2 inshuro 1 ku munsi',
      sourceLanguage: AppLanguage.english,
      targetLanguage: AppLanguage.kinyarwanda,
    );
    expect(r.missingNumbers, ['2']);
    expect(r.addedNumbers, ['1']);
  });

  test('decimal comma equals decimal point', () {
    expect(TranslationSafety.extractNumbers('2,5 ml'), ['2.5']);
  });

  test('AI uncertainty becomes a warning', () {
    final r = TranslationSafety.check(
      original: 'Hello',
      translation: 'Muraho',
      sourceLanguage: AppLanguage.english,
      targetLanguage: AppLanguage.kinyarwanda,
      aiUncertain: true,
    );
    expect(r.hasWarnings, isTrue);
    expect(r.isHighRisk, isFalse);
  });

  test('Kinyarwanda risk words are recognised', () {
    expect(TranslationSafety.isHighRisk('Mfite aleriji ya penisiline', AppLanguage.kinyarwanda), isTrue);
    expect(TranslationSafety.isHighRisk('Mwaramutse', AppLanguage.kinyarwanda), isFalse);
  });
}
