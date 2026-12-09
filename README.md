<!-- Before submitting: replace LisaOrnella (3 places) and VIDEO_ID (3 places). -->
<p align="center">
  <img src="poster.png" alt="Clinic Translator poster" width="100%">
</p>

<h1 align="center">Clinic Translator</h1>

<p align="center">
  <b>Helps a healthcare worker and a patient who don't share a language talk through one phone, turn by turn, in English and Kinyarwanda.</b>
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black">
  <img alt="Provider" src="https://img.shields.io/badge/State-Provider-7C4DFF?style=for-the-badge">
  <img alt="Gemini" src="https://img.shields.io/badge/AI-Gemini-1D5FD1?style=for-the-badge&logo=googlegemini&logoColor=white">
  <img alt="Cloudinary" src="https://img.shields.io/badge/Images-Cloudinary-3448C5?style=for-the-badge&logo=cloudinary&logoColor=white">
  <img alt="Android" src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=black">
</p>

<p align="center">
  <a href="#-demo-video"><b>â–¶ Demo</b></a> &nbsp;â€¢&nbsp;
  <a href="#-download"><b>â¬‡ Download</b></a> &nbsp;â€¢&nbsp;
  <a href="#-features"><b>âœ¨ Features</b></a> &nbsp;â€¢&nbsp;
  <a href="#-screenshots"><b>ðŸ“± Screenshots</b></a> &nbsp;â€¢&nbsp;
  <a href="#-how-it-is-built"><b>ðŸ— How it is built</b></a> &nbsp;â€¢&nbsp;
  <a href="#-run-it-yourself"><b>ðŸ›  Run it yourself</b></a>
</p>

---

## â–¶ Demo video

<p align="center">
  <a href="https://www.youtube.com/watch?v=VIDEO_ID">
    <img src="https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg" alt="Watch the Clinic Translator demo on YouTube" width="720">
  </a>
</p>

| Time | What you'll see |
|---|---|
| [0:00](https://www.youtube.com/watch?v=VIDEO_ID&t=0) | Onboarding, sign up as a doctor (with validation errors first) |
| 0:30 | Dashboard, then **Start translation** |
| 0:45 | The doctor types in English, the patient replies in Kinyarwanda, **Listen** and **Check meaning** |
| 1:40 | **Speech input**: tap the mic, speak, edit the text, send |
| 2:10 | Offline phrasebook in airplane mode, favourites |
| 2:40 | Save with both people's consent, history, delete |
| 3:10 | Profile picture, edit profile, light and dark mode |

---

## â¬‡ Download

<p align="center">
  <a href="https://github.com/LisaOrnella/ClinicTranslator_28753/releases/latest">
    <img alt="Download the APK" src="https://img.shields.io/badge/Download-APK%20v1.0.0-1D5FD1?style=for-the-badge&logo=android&logoColor=white">
  </a>
</p>

Open the link on an Android phone, download `app-release.apk`, and allow installing from your browser when Android asks.

---

## âœ¨ Features

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>ðŸ—£ï¸ Two people, one screen</h3>
      The screen is split in two: the patient's side and the healthcare worker's side, each written
      entirely in that person's language. A coloured bar shows <b>whose turn it is</b>, and the turn passes
      automatically after every message. <b>Face-to-face mode</b> turns the patient's side upside down
      for two people sitting opposite each other.
    </td>
    <td width="50%" valign="top">
      <h3>ðŸ¤– Safe AI translation</h3>
      English â‡„ Kinyarwanda through a secure Cloud Function (Gemini). Every number and dose is checked:
      if one changes, a red warning appears. Messages about medicine or allergies ask both people to confirm,
      and <b>Check meaning</b> translates the reply back so the speaker can verify it.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>ðŸŽ™ï¸ Type, speak or listen</h3>
      Both people can tap a large microphone, speak, then fix the recognised text before sending.
      Translations can be read aloud with <b>Listen, Pause, Resume and Stop</b>. The microphone only turns on
      after a tap, and no audio is ever stored.
    </td>
    <td valign="top">
      <h3>ðŸ“– Offline phrasebook</h3>
      126 clinic phrases in 12 categories (greetings, symptoms, pain, emergencies, allergies, medicationâ€¦)
      that work with no internet. Search in both languages, favourites, recently used, and a
      full-screen <b>Show</b> mode for noisy rooms.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>ðŸ¤ Consent before saving</h3>
      Nothing is saved unless <b>both</b> people tick their own box, with the explanation in both languages.
      The patient gets a 6-character reference code, and either side can delete the conversation.
    </td>
    <td valign="top">
      <h3>ðŸš© Reports that improve the phrasebook</h3>
      Anyone can report a wrong translation (5 categories). A <b>reviewer</b> approves or rejects it;
      approved corrections join the phrasebook as "Reviewed correction". Nothing is trusted automatically.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>ðŸ‘©â€âš•ï¸ Profiles</h3>
      Sign up as a doctor, nurse, healthcare worker or patient. Add a profile picture, clinic,
      department, preferred language and a short bio; every change shows up live across the app.
    </td>
    <td valign="top">
      <h3>ðŸŒ— Light and dark mode</h3>
      Light, Dark or System theme, 5 accent colours and 4 text sizes, all remembered after the app closes.
      Menus can also be shown in Kinyarwanda.
    </td>
  </tr>
</table>

Plus: sign up, log in, password reset, form validation, and loading / error + Retry / empty states on every screen.

---

## ðŸ“± Screenshots

<sub>Switch GitHub between light and dark mode and the screenshots below switch with it.</sub>

<table>
  <tr>
    <td align="center" width="25%"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/01-welcome-dark.png"><img src="screenshots/01-welcome.png" width="200" alt="Welcome"></picture><br><sub><b>Welcome</b><br>log in or create an account</sub></td>
    <td align="center" width="25%"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/02-login-dark.png"><img src="screenshots/02-login.png" width="200" alt="Log in"></picture><br><sub><b>Log in</b><br>Firebase Authentication</sub></td>
    <td align="center" width="25%"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/03-dashboard-dark.png"><img src="screenshots/03-dashboard.png" width="200" alt="Dashboard"></picture><br><sub><b>Dashboard</b><br>start translating in one tap</sub></td>
    <td align="center" width="25%"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/04-translator-dark.png"><img src="screenshots/04-translator.png" width="200" alt="Translator"></picture><br><sub><b>Translator</b><br>patient on top, doctor below</sub></td>
  </tr>
  <tr>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/06-consent-dark.png"><img src="screenshots/06-consent.png" width="200" alt="Consent"></picture><br><sub><b>Consent</b><br>both people agree, in both languages</sub></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/07-phrasebook-dark.png"><img src="screenshots/07-phrasebook.png" width="200" alt="Phrasebook"></picture><br><sub><b>Phrasebook</b><br>works offline</sub></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/08-phrase-detail-dark.png"><img src="screenshots/08-phrase-detail.png" width="200" alt="Phrase detail"></picture><br><sub><b>Phrase detail</b><br>listen, copy, show full screen</sub></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/09-history-dark.png"><img src="screenshots/09-history.png" width="200" alt="History"></picture><br><sub><b>History</b><br>search by reference code</sub></td>
  </tr>
</table>

### ðŸŒ— Light and dark mode

<table>
  <tr>
    <th>Light</th><th>Dark</th><th>Light</th><th>Dark</th>
  </tr>
  <tr>
    <td><img src="screenshots/03-dashboard.png" width="190" alt="Dashboard, light"></td>
    <td><img src="screenshots/03-dashboard-dark.png" width="190" alt="Dashboard, dark"></td>
    <td><img src="screenshots/04-translator.png" width="190" alt="Translator, light"></td>
    <td><img src="screenshots/04-translator-dark.png" width="190" alt="Translator, dark"></td>
  </tr>
  <tr>
    <td><img src="screenshots/13-appearance.png" width="190" alt="Appearance settings, light"></td>
    <td><img src="screenshots/13-appearance-dark.png" width="190" alt="Appearance settings, dark"></td>
    <td><img src="screenshots/07-phrasebook.png" width="190" alt="Phrasebook, light"></td>
    <td><img src="screenshots/07-phrasebook-dark.png" width="190" alt="Phrasebook, dark"></td>
  </tr>
</table>

**Settings â†’ Appearance** switches between Light, Dark and System, picks one of 5 accent colours
(Clinic Blue, Care Teal, Calm Indigo, Healing Green, Ocean) and sets the text size. The choice is saved on the phone.
The two people keep fixed colours in both themes: **blue for the healthcare worker, green for the patient**.

### ðŸŽ™ï¸ Speech: type, speak or listen

<table>
  <tr>
    <td align="center" width="33%"><img src="screenshots/05-speech.png" width="220" alt="Speech input, light"></td>
    <td align="center" width="33%"><img src="screenshots/05-speech-dark.png" width="220" alt="Speech input, dark"></td>
    <td valign="top">

**How it works**

1. The doctor taps the big **microphone**. It turns red and the bar says *Listeningâ€¦ speak now*, with live sound-level bars and a **Cancel** button.
2. The words appear in the text box and can be **edited** before tapping **Send**.
3. The patient does the same on their side. The bar says *Byumvikanye. Reba inyandiko, uyikosore, wohereze* ("Recognised. Check the text, fix it, send").
4. On the other side, **Listen** reads the translation aloud (**Pause / Resume / Stop**).

The microphone only turns on after a tap and stops on its own after a pause. **No audio is recorded or stored**, only the text.
Many phones have no Kinyarwanda voice or recogniser. When one is missing, the app says so clearly and the patient types or taps a quick reply instead.

  </td>
  </tr>
</table>

### ðŸ‘©â€âš•ï¸ Profile: how a doctor manages their profile

<table>
  <tr>
    <td align="center" width="33%"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/10-profile-dark.png"><img src="screenshots/10-profile.png" width="220" alt="Profile tab"></picture><br><sub><b>1. Profile tab</b><br>photo, role, clinic, department</sub></td>
    <td align="center" width="33%"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/12-profile-photo-dark.png"><img src="screenshots/12-profile-photo.png" width="220" alt="Change profile picture"></picture><br><sub><b>2. Tap the picture</b><br>view, replace or remove it</sub></td>
    <td align="center" width="33%"><picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/11-edit-profile-dark.png"><img src="screenshots/11-edit-profile.png" width="220" alt="Edit profile"></picture><br><sub><b>3. Edit profile</b><br>upload progress, then save</sub></td>
  </tr>
</table>

1. Open the **Profile** tab. The header shows the photo, name, email and chips for the role (*Doctor*), language and *Reviewer* (if granted).
2. **Tap the photo** to view it full screen, **replace** it from the gallery (with a preview first) or **remove** it.
3. Tap **Edit profile** to change the name, role, clinic, department or specialty, preferred language and professional bio.
   Every field is validated, the upload shows its progress, and the email can't be changed.
4. Tap **Save changes**. The dashboard greeting and profile update immediately (live Firestore listener).

---

## ðŸ— How it is built

| Layer | Choice | Why |
|---|---|---|
| App | **Flutter** + **Dart**, Material 3 | One codebase, custom design system (Plus Jakarta Sans, blue/teal palette) |
| State | **Provider** (`ChangeNotifier`) | Simple, shared state across screens; `setState` only for small local UI |
| Auth | **Firebase Authentication** | Email and password, password reset, persistent sessions |
| Database | **Cloud Firestore** | Live listeners for profile, history, reports; offline cache |
| Security | **Firestore Security Rules** | Owner-only data, consent required to save, reviewer flag can't be self-granted |
| AI | **Cloud Functions** (TypeScript) â†’ **Gemini** | API key in Secret Manager, never in the app; server-side number check |
| Images | **Cloudinary** (unsigned upload preset) | Profile pictures on the free plan; only the URL goes to Firestore |
| Voice | `speech_to_text`, `flutter_tts` | Device speech recognition and read-aloud |
| Offline | Bundled JSON + `shared_preferences` | Phrasebook, favourites, recents and settings work without internet |

### Architecture

```mermaid
flowchart LR
    UI["Screens<br/>(widgets)"] -- "watch / read" --> P["Providers<br/>Auth Â· Profile Â· Translator Â· Conversation<br/>Phrasebook Â· Favorites Â· Report Â· Audio Â· Voice Â· Theme Â· Language"]
    P -- "calls" --> S["Services"]
    S --> FA["Firebase Auth"]
    S --> FS[("Cloud Firestore")]
    S --> CF["Cloud Function<br/>translateText"] --> G["Gemini"]
    S --> CL["Cloudinary"]
    S --> D["Device<br/>speech Â· TTS Â· gallery"]
    FS -. "live snapshots" .-> P
    P -. "notifyListeners()" .-> UI
```

### Folder structure

```
lib/
â”œâ”€â”€ main.dart                 starts Firebase (or a safe setup screen if it isn't configured)
â”œâ”€â”€ app.dart                  providers, themes, MaterialApp
â”œâ”€â”€ core/
â”‚   â”œâ”€â”€ config/               app constants, disclaimer, Cloudinary settings
â”‚   â”œâ”€â”€ constants/            languages (en, rw only), roles, categories
â”‚   â”œâ”€â”€ theme/                colours, light and dark Material 3 themes
â”‚   â”œâ”€â”€ utils/                validators, translation safety check, phrase search
â”‚   â””â”€â”€ widgets/              shared widgets, responsive layout
â”œâ”€â”€ models/                   AppUser, ChatMessage, Conversation, Phrase, TranslationReport
â”œâ”€â”€ providers/                all ChangeNotifier providers
â”œâ”€â”€ services/                 Firebase, Cloudinary, speech and TTS wrappers
â”œâ”€â”€ navigation/               named routes, bottom navigation / side rail
â””â”€â”€ screens/                  splash, onboarding, authentication, dashboard, translator,
                              phrasebook, conversations, profile, settings, admin
functions/                    Cloud Function translateText (TypeScript) + tests
firebase/                     firestore.rules, firestore.indexes.json
assets/phrasebook/            126 offline phrases
test/                         unit and widget tests
```

### Data and security

| Collection | Holds | Who can access |
|---|---|---|
| `users/{uid}` | profile (name, role, clinic, bio, photo URLâ€¦) | the owner only; `isReviewer` can't be set from the app |
| `users/{uid}/favorites` | favourite phrase ids | the owner only |
| `conversations/{id}` + `messages` | transcripts saved with consent | the owner only; creating one requires both consents |
| `translationReports/{id}` | reported translations | the reporter reads their own; reviewers approve or reject |
| `phrasebook/{id}` | reviewer-approved corrections | every signed-in user reads; reviewers write |

Full rules: [`firebase/firestore.rules`](firebase/firestore.rules).

---

## ðŸ›  Run it yourself

**You need:** Flutter 3.44+, Android Studio with an emulator (Google Play image), Node.js 22, a Firebase project and a free Cloudinary account.

```bash
git clone https://github.com/LisaOrnella/ClinicTranslator_28753.git
cd ClinicTranslator_28753

# Android build files for your Flutter version, then packages
flutter create . --platforms=android --org com.clinictranslator --project-name clinic_translator
flutter pub get

# Connect Firebase (writes lib/firebase_options.dart and google-services.json)
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id> --platforms=android

# Security rules and indexes
npm install -g firebase-tools && firebase login
firebase deploy --only firestore:rules,firestore:indexes

flutter run
```

**Before the first run:**
1. Firebase console â†’ Authentication â†’ enable **Email/Password**, and create a **Firestore** database.
2. Cloudinary â†’ Settings â†’ Upload â†’ add an **unsigned** upload preset named `clinic_translator_unsigned`, then put your cloud name in `lib/core/config/app_config.dart`.
3. **AI translation (optional, needs the Firebase Blaze plan):** `firebase functions:secrets:set GEMINI_API_KEY`, then `cd functions && npm install && cd .. && firebase deploy --only functions`. Without it, choose **DEMO MODE** in Settings â†’ Language & translation (phrasebook sentences only).

**Build the APK:** `flutter build apk --release` â†’ `build/app/outputs/flutter-apk/app-release.apk`

**Tests:** `flutter test` and `cd functions && npm test`

Step-by-step guide, including the emulator microphone: [`docs/SETUP_GUIDE.md`](docs/SETUP_GUIDE.md).

---

## âš ï¸ Limitations

- AI translations can contain mistakes. Clinic Translator is a **communication aid**, not a diagnostic or prescribing tool: confirm doses, allergies and consent with qualified staff or a professional interpreter.
- Kinyarwanda speech recognition and read-aloud depend on the phone; many devices don't have them.
- The phrasebook's Kinyarwanda should be reviewed by a native-speaking health professional before real clinical use.

---

## ðŸ‘¤ Author

**UWASE Lisa Ornella** Â· Student ID **28753**
Mobile Programming capstone Â· Project 70: Clinic Translator Â· AUCA Innovation Center
