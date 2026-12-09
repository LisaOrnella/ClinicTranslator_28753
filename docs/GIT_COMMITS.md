# GitHub preparation

## Before the first push
1. Check that no secrets are in the folder. `google-services.json` and `firebase_options.dart` contain only public app identifiers and are normally committed for Firebase apps (keep the repository private if you prefer). **Never** commit service-account JSON files or the Gemini API key; `.gitignore` already excludes the usual names.
2. Run `flutter analyze` and `flutter test`.

## Create the repository
```powershell
git init
git branch -M main
git remote add origin https://github.com/<your-username>/ClinicTranslator_28753.git
```

## Suggested commits
The brief asks for real commits. Commit your work in steps as you set up, test and change the project, for example:

1. `chore: initial Flutter project setup` — pubspec, analysis options, gitignore, generated Android files
2. `feat(design): colour system, Material 3 themes, typography, shared widgets`
3. `feat: splash, onboarding and named-route navigation`
4. `feat(auth): Firebase email/password sign-up, login, logout, password reset`
5. `feat(profile): Firestore profiles, edit profile, Storage profile pictures`
6. `feat(translator): split-screen two-person conversation with turn taking`
7. `feat(backend): translateText Cloud Function with Gemini and secret key`
8. `feat(voice): speech input for both sides and text-to-speech playback`
9. `feat(phrasebook): offline bundled phrasebook, search, categories, favourites`
10. `feat(history): consent before saving, conversation history and deletion`
11. `feat(reports): report translations, reviewer approval into phrasebook`
12. `feat(settings): themes, accent colours, text size, language settings`
13. `test: unit, widget and Cloud Function tests; bug fixes`
14. `docs: README, setup guide, testing checklist, demo guide`

Push with `git push -u origin main`. Attach the release APK to a GitHub Release.
