# Code guide — how to explain and defend the project

Read this before your defence. Each section names the file to open and what to say.

## 1. Start-up: `lib/main.dart`, `lib/app.dart`
* `main()` loads SharedPreferences, then tries `Firebase.initializeApp`. If Firebase is not configured it does **not** crash: it passes the error to the app, which shows `FirebaseSetupScreen` with the offline phrasebook still available.
* `ClinicTranslatorApp` creates all providers with `MultiProvider`. Providers that need the signed-in user use `ChangeNotifierProxyProvider<AuthProvider, X>`: whenever the user changes, `bindUser(uid)` restarts that provider's Firestore listener.
* `MaterialApp` takes light/dark themes and the text size from `ThemeProvider`, so a change in Settings re-themes the whole app instantly.

## 2. Navigation: `lib/navigation/`
* `app_router.dart` — all named routes (`Routes.translator`, …) in one `switch`. Arguments are typed (e.g. `ReportArgs`).
* `main_shell.dart` — bottom navigation with 5 tabs in an `IndexedStack` (tabs keep their state). `MainShell.goTo(context, AppTab.history)` lets "See all" buttons switch tabs.
* `screens/authentication/auth_gate.dart` — shows Welcome or the app depending on `AuthProvider.status`. Firebase keeps the session, so users stay logged in.

## 3. State management (Provider): `lib/providers/`
| Provider | Holds | Why app-wide |
|---|---|---|
| `AuthProvider` | Firebase user, busy flag; sign up/in/out, reset | every screen depends on who is signed in |
| `ProfileProvider` | live `AppUser`, upload progress | dashboard, profile, reports use it |
| `TranslatorProvider` | the current conversation (messages, turn, languages, saved state) | survives leaving the translator screen |
| `ConversationProvider` | live list of saved conversations | dashboard + history |
| `PhrasebookProvider` | bundled + community phrases, recents | phrasebook, translator quick replies, suggestions |
| `FavoritesProvider` | favourite ids (local + Firestore) | phrasebook, dashboard |
| `ReportProvider` | submit/approve/reject | report + reviewer screens |
| `AudioProvider` | which message is playing/paused | only one item plays at a time |
| `VoiceProvider` | microphone state and recognised words | both halves of the translator |
| `ThemeProvider`, `LanguageProvider` | settings | whole app |

`setState` is only used for small local things: form error text, a password visibility toggle, a selected chip.
`SafeNotifier` ignores late notifications after a provider is disposed (e.g. a network reply arriving after logout).

## 4. The translator (the core): `lib/screens/translator/`
* `translator_screen.dart` — a `Column`: patient half, turn bar, staff half. In face-to-face mode the patient half is wrapped in `RotatedBox(quarterTurns: 2)`. When one person types, the other half collapses so the keyboard has room.
* `widgets/conversation_half.dart` — one person's half: header with "YOUR TURN", message list, voice status line, quick replies, input row with a large mic button and Send. Everything is written in that half's language (`Speaker.labelIn(language)`).
* `widgets/message_bubble.dart` — the same message looks different on each side: the speaker sees what they said (+ translation small); the other person sees the translation large (+ original small). Shows language pair, speaker, time, origin label (AI / Phrasebook / DEMO MODE), safety warnings, Listen/Pause/Resume/Stop, Check meaning, Copy, Report, Retry.
* Flow of one message (`TranslatorProvider.send`):
  1. add a `ChatMessage` with status `translating` (bubble shows a spinner);
  2. `TranslationService.translate` → exact phrasebook match first, otherwise the Cloud Function;
  3. on success: status `done`, the turn passes to the other person, optional auto-speak, and if the conversation is saved, the message is appended to Firestore;
  4. on failure: status `failed` with a friendly message, Retry, and offline phrasebook suggestions.

## 5. Translation safety: `lib/core/utils/translation_safety.dart` + `functions/src/translate.ts`
* Extracts all numbers from the original and the translation and compares them **as a multiset** ("2 tablets 2 times" must keep both 2s). Missing or added numbers → red warning.
* Flags high-risk content (allergies, medicine, doses, pregnancy, bleeding, emergencies) in both languages.
* The Cloud Function repeats the number check on the server and marks the result `uncertain`.
* The Gemini system prompt (in `buildSystemInstruction`) forbids adding/removing information and requires numbers, units, medicine names and negations to be kept.
* "Check meaning" (`TranslatorProvider.checkMeaning`) back-translates so the speaker can verify.

## 6. Voice: `lib/services/speech_service.dart`, `tts_service.dart`, providers `voice_provider.dart`, `audio_provider.dart`
* The microphone starts only in `VoiceProvider.start`, called from the mic button. It stops on pause (4 s), on Stop, on Cancel or after 45 s. **No audio is saved**; only recognised text goes into the editable text box.
* `SpeechService.localeFor(language)` looks for a recogniser locale (`en_US`, `rw_RW`…). If none exists the state becomes `unsupported` with a clear message.
* `TtsService.isAvailable` asks the engine whether the language exists before speaking. Android has no real pause, so `AudioProvider.pause` stops and remembers the character offset (from the progress handler) and `resume` speaks the rest.

## 7. Backend: `functions/src/index.ts`
* `translateText` is an `onCall` function: Firebase automatically checks the user's ID token; the function rejects unauthenticated calls, validates input, applies a 60-requests-per-10-minutes limit per user, calls Gemini, applies the safety check, and logs only metadata.
* The API key is a **secret** (`defineSecret('GEMINI_API_KEY')`) stored in Secret Manager — it never reaches the phone.

## 8. Data and security: `firebase/firestore.rules`
* Users read/write only their own profile; they **cannot** change `email`, `createdAt` or `isReviewer`.
* A conversation can only be created if `consent.staff == true && consent.patient == true` and `ownerId` is the caller. Only the owner can read or delete it.
* Messages check ownership of the parent conversation (with `getAfter` so the batch that creates both works).
* Reports: anyone signed in can create their own, read their own; only reviewers read all and change status. Approved corrections go to `phrasebook`, which only reviewers can write.
* A final `match /{document=**}` denies everything else.

## 9. Offline phrasebook: `assets/phrasebook/phrases.json`, `phrasebook_service.dart`
* Loaded with `rootBundle` — no network involved. Community phrases from Firestore are cached in SharedPreferences, so they also work offline after the first sync.
* `PhraseSearch` (pure Dart): normalises text (case, accents, punctuation) for search, exact matching and similarity-based suggestions.

## 10. Consent and privacy: `consent_screen.dart`, `privacy_screen.dart`
* Explains what is saved, why, that it is optional, and how to delete — in English and Kinyarwanda. Two separate checkboxes; Save stays disabled until both are ticked.
* Stores the consent version and time. Gives the patient a 6-character reference code (no look-alike characters).

## 11. Likely questions
* **Why Provider?** Simple, recommended by the course, enough for this size; clear separation of UI and logic.
* **Why a Cloud Function instead of calling Gemini from the app?** The API key would be extractable from the APK. The function also enforces auth, input rules, rate limits and the safety check.
* **What if the AI is wrong?** Number checks, high-risk flags, back-translation, the report → review → phrasebook loop, and the disclaimer. It is a communication aid.
* **What if there is no internet?** Phrasebook (bundled), quick replies, exact-match translation, cached history (Firestore offline cache) all keep working; AI shows a clear error with Retry and suggestions.
* **Why no French?** The project scope is English ⇄ Kinyarwanda only; the backend rejects any other language code.
* **How do you stop a user from making themselves a reviewer?** The rules require `isReviewer == false` on create and exclude it from fields that may change on update.
