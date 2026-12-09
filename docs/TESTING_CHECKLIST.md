# Testing checklist

## 1. What was actually run while building the project

The build environment had **no Flutter SDK, no Android SDK and no access to pub.dev**, so the Flutter app could not be compiled, analysed with `flutter analyze`, tested with `flutter test`, or built into an APK there. Instead:

| Check | Tool | Result |
|---|---|---|
| Plain-Dart logic (validators, number/dose safety, phrasebook search, exact/fuzzy matching, models, dates, quick-reply ids) | Dart SDK 3.14.1, custom harness with the same assertions as `test/*.dart` | **48 / 48 passed** |
| Static analysis of all non-Flutter Dart files (`lib/models`, `lib/core/utils`, `lib/core/constants`, `l10n`, `config`) | `dart analyze` | **No issues** |
| Syntax of every Dart file | `dart analyze` (parse errors only; Flutter types unresolved) | **No syntax errors** |
| Imports and constructor arguments of the app's own classes | Custom scripts | **No missing/unused imports, no wrong named arguments** |
| Phrasebook JSON | Harness | 126 phrases, 12 categories, unique ids, no empty text, no French |
| Cloud Function | `tsc` (strict) + Node test runner | **Compiles; 10 / 10 tests passed** |
| Cloud Function module | `node` | Loads; exports `translateText` with secret `GEMINI_API_KEY` |

**Not run:** `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk`, a real Gemini call, Firebase deploys, the Firestore rules emulator. Do these on your computer with the steps below. If `flutter analyze` reports anything, fix it before the demo (most fixes are one line).

## 2. Run on your computer

```powershell
flutter pub get
flutter analyze
flutter test
cd functions; npm install; npm test; cd ..
flutter build apk --release
```

Automated tests included:

| File | Covers |
|---|---|
| `test/validators_test.dart` | email, password strength, confirm password, name, message length |
| `test/translation_safety_test.dart` | changed doses, repeated numbers, decimals, high-risk words, AI uncertainty |
| `test/phrasebook_test.dart` | phrasebook integrity, search in both languages, category filter, exact match, suggestions |
| `test/models_test.dart` | Firestore map round-trips, consent fields, reviewer flag never written by the app |
| `test/widget_test.dart` | Error view retry, theme switching + persistence, offline phrasebook search |
| `functions/test/translate.test.ts` | input validation (rejects French), JSON parsing, server-side number check, prompt rules |

## 3. Manual test plan (emulator)

Tick each item during your final test.

### Start-up
- [ ] Fresh install shows splash → onboarding (5 pages, Skip, Next, dots, Get started)
- [ ] Reopening the app skips onboarding
- [ ] Without Firebase configured: "Connect Firebase" screen, offline phrasebook opens, no crash

### Authentication
- [ ] Sign-up validation: empty fields, bad email, weak password, mismatch
- [ ] Sign-up with optional photo → dashboard, success message
- [ ] Duplicate email shows a clear error
- [ ] Log out → welcome; log in with wrong password → clear error
- [ ] Forgot password sends an email
- [ ] Closing and reopening keeps you logged in

### Profile
- [ ] Edit name/clinic/department/language/bio → saved, dashboard updates live
- [ ] Upload picture shows progress; replace; remove; view full screen
- [ ] Image > 5 MB is refused with a message

### Translator
- [ ] Turn badge and bar move to the other person after each translation
- [ ] Phrasebook sentence → "Phrasebook" label, works with internet off
- [ ] Free text → "AI" label (backend deployed)
- [ ] `Take 500 mg every 8 hours` → no warning if numbers kept; Check meaning shows back-translation
- [ ] Airplane mode + free text → failed message, Retry, phrasebook suggestions
- [ ] Listen / Pause / Resume / Stop on an English message
- [ ] Kinyarwanda Listen shows "no Kinyarwanda voice" if unsupported (no crash)
- [ ] Microphone: Listening state, level bars, Cancel, recognised text editable, Send marks a mic icon
- [ ] Kinyarwanda microphone on emulator → clear "not available, please type" message
- [ ] Deny microphone permission → clear message, typing still works
- [ ] Swap languages; face-to-face mode turns the top half upside down
- [ ] Copy message; Report → report screen; reported badge
- [ ] Clear conversation asks for confirmation

### Consent, history, deletion
- [ ] Save is disabled until both boxes are ticked; "Do not save" stores nothing
- [ ] Reference code dialog; conversation appears in History immediately
- [ ] New turns after saving are added automatically ("Saving" pill)
- [ ] Search History by reference code
- [ ] Delete from History and from the transcript (bilingual confirm)

### Phrasebook
- [ ] Works in airplane mode; search English and Kinyarwanda; category chips; category page
- [ ] Favourite/unfavourite; Favourites screen; dashboard favourites update
- [ ] Recently used appears; detail page Listen / Copy / Show full screen

### Reports and reviewer
- [ ] My reports shows the new report as PENDING
- [ ] Reviewer (isReviewer=true) approves with edited text → phrase appears with "Reviewed correction"
- [ ] Non-reviewer cannot open review data (security rules)

### Personalisation
- [ ] Light / Dark / System, 5 accents, 4 text sizes — kept after restart
- [ ] App language Kinyarwanda changes navigation labels

### Security (Firestore console → Rules Playground)
- [ ] User A cannot read `users/{B}` or B's conversations
- [ ] Client cannot set `isReviewer: true` on create or update
- [ ] Creating a conversation without both consents is denied
