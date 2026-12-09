import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';

import '../core/config/app_config.dart';
import '../core/constants/languages.dart';
import '../core/utils/error_messages.dart';
import '../core/utils/phrase_search.dart';
import '../models/phrase.dart';
import '../models/translation_result.dart';

/// Which engine translates free text.
enum TranslationMode {
  /// Real AI translation through the secure `translateText` Cloud Function.
  ai,

  /// Clearly labelled DEMO MODE: only phrasebook sentences can be translated.
  /// Useful for practising the flow before the backend is deployed.
  demo,
}

/// Translates messages. Order of attempts:
///   1. Exact phrasebook match (instant, works offline, consistent wording).
///   2. AI via Cloud Function (mode = ai), or a DEMO MODE error (mode = demo).
class TranslationService {
  TranslationService({FirebaseFunctions? functions})
      : _functions = functions ??
            FirebaseFunctions.instanceFor(region: AppConfig.functionsRegion);

  final FirebaseFunctions _functions;

  Future<TranslationResult> translate({
    required String text,
    required AppLanguage from,
    required AppLanguage to,
    required List<Phrase> phrasebook,
    required TranslationMode mode,
  }) async {
    final match = PhraseSearch.exactMatch(phrasebook, text, from);
    if (match != null) {
      return TranslationResult(
        text: match.textIn(to.code),
        origin: TranslationOrigin.phrasebook,
        note: match.explanation,
      );
    }

    if (mode == TranslationMode.demo) {
      throw const TranslationException(
        'DEMO MODE only translates phrasebook sentences. Pick a phrase, or switch '
        'to AI translation in Settings once the Cloud Function is deployed.',
      );
    }
    return _translateWithAi(text, from, to);
  }

  Future<TranslationResult> _translateWithAi(
    String text,
    AppLanguage from,
    AppLanguage to,
  ) async {
    final callable = _functions.httpsCallable(
      AppConfig.translateFunction,
      options: HttpsCallableOptions(timeout: AppConfig.translationTimeout),
    );
    try {
      final result = await callable.call<dynamic>({
        'text': text,
        'sourceLanguage': from.code,
        'targetLanguage': to.code,
      });
      // Platform channels return Map<Object?, Object?>, so convert explicitly.
      final data = Map<String, dynamic>.from(result.data as Map);
      final translated = (data['translation'] as String? ?? '').trim();
      if (translated.isEmpty) {
        throw const TranslationException('The translator returned an empty result. Please retry.');
      }
      return TranslationResult(
        text: translated,
        origin: TranslationOrigin.ai,
        uncertain: data['uncertain'] as bool? ?? false,
        note: data['note'] as String?,
      );
    } on TranslationException {
      rethrow;
    } on FirebaseFunctionsException catch (e) {
      throw TranslationException(
        ErrorMessages.from(e),
        isOffline: e.code == 'unavailable' || e.code == 'deadline-exceeded',
      );
    } on TimeoutException {
      throw const TranslationException(
        'The translation took too long. Check your internet and retry.',
        isOffline: true,
      );
    } catch (e) {
      throw TranslationException(ErrorMessages.from(e));
    }
  }
}
