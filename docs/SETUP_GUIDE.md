# Setup guide — Clinic Translator (no phone needed)

This guide takes you from the ZIP file to the app running on the **Android Emulator**, connected to your existing Firebase project **`clinictranslator-e6c91`**.

Commands are for Windows PowerShell; they are the same on macOS/Linux unless noted.

---

## Part A — Install the tools (once)

1. **Android Studio** (latest stable): https://developer.android.com/studio
   During setup accept the default components (Android SDK, Platform-Tools, Emulator).
2. **Flutter SDK 3.44 or newer** (stable): https://docs.flutter.dev/get-started/install
   * Unzip to a folder without spaces, e.g. `C:\src\flutter`.
   * Add `C:\src\flutter\bin` to your `Path`.
3. In Android Studio: **Settings → Plugins → Marketplace → Flutter** (installs Dart too) → restart.
4. In Android Studio: **Settings → Languages & Frameworks → Android SDK → SDK Tools** → tick **Android SDK Command-line Tools** → Apply.
5. **Node.js 22 LTS** (for Firebase CLI and Cloud Functions): https://nodejs.org
6. Open a new terminal and check:
   ```powershell
   flutter --version         # 3.44 or newer
   flutter doctor --android-licenses   # answer y to all
   flutter doctor            # Android toolchain and Android Studio should be ✓
   node --version            # v22.x
   ```

## Part B — Open the project

1. Extract `ClinicTranslator_28753.zip`, e.g. to `C:\Projects\ClinicTranslator_28753`.
2. Open a terminal **in that folder** and generate the Android build files for your Flutter version
   (this keeps every existing file; it only adds Gradle files, `MainActivity.kt` and similar):
   ```powershell
   flutter create . --platforms=android --org com.clinictranslator --project-name clinic_translator
   flutter pub get
   ```
   > The ZIP deliberately does not contain Gradle files: they must match your Flutter version, and `flutter create` writes the correct ones.
3. Open `android/app/build.gradle.kts` and check `minSdk`. It must be **24 or higher** (required by the latest Firebase). If it says `flutter.minSdkVersion` and your build later complains about minSdk, change it to `minSdk = 24`.
4. In Android Studio: **File → Open →** select the `ClinicTranslator_28753` folder.

The Android **package name / applicationId** is: **`com.clinictranslator.clinic_translator`**.

## Part C — Connect Firebase (your existing project)

> I (the assistant) could not sign in to your Firebase account, so nothing has been changed in the console. These steps reuse your project; they do not create a new one and do not delete anything.

### C1. Log in and select the project
```powershell
npm install -g firebase-tools
firebase login
firebase projects:list          # clinictranslator-e6c91 should be listed
firebase use clinictranslator-e6c91
```

### C2. Register the Android app and generate configuration
```powershell
dart pub global activate flutterfire_cli
flutterfire configure --project=clinictranslator-e6c91 --platforms=android
```
* If asked, choose the Android app with package `com.clinictranslator.clinic_translator` or let it create one. If an Android app with another package name is already registered, it is fine to keep it and add this one.
* This **replaces** `lib/firebase_options.dart` and writes **`android/app/google-services.json`**.
* If `dart pub global` tools are not found, add `%LOCALAPPDATA%\Pub\Cache\bin` to `Path` (macOS/Linux: `$HOME/.pub-cache/bin`).

### C3. Turn on the services in the Firebase console
Open https://console.firebase.google.com/project/clinictranslator-e6c91 and check each item (skip any that are already done):

| Service | Where | What to do |
|---|---|---|
| Authentication | Build → Authentication → Sign-in method | Enable **Email/Password** |
| Firestore | Build → Firestore Database | If no database exists: **Create database** → Production mode → choose a location (cannot be changed later) |
| Billing | ⚙ → Usage and billing | Not needed for sign-in, Firestore or pictures. The **Blaze plan** is only required for the AI translation Cloud Function (C5). Without it, use DEMO MODE. |

### C4. Deploy security rules and indexes
From the project folder:
```powershell
firebase deploy --only firestore:rules,firestore:indexes
```
⚠ This **replaces** the current rules of the project with the ones in `firebase/`. If your project already had rules you want to keep, compare them first in the console (Firestore → Rules).

### C4b. Profile pictures with Cloudinary (free, no card)
Profile pictures are stored on Cloudinary instead of Firebase Storage, so no Firebase upgrade is needed.
1. Create a free account at https://cloudinary.com and open the **Console**.
2. On the Dashboard, copy your **Cloud name** (e.g. `dxyz123ab`).
3. Go to **Settings (⚙) → Upload → Upload presets → Add upload preset**:
   * **Preset name:** `clinic_translator_unsigned`
   * **Signing mode:** **Unsigned**
   * **Folder:** `clinic_translator/profile_images`
   * **Allowed formats:** `jpg,png,webp`
   * **Max file size:** `5000000` (5 MB), and under *Transformations → Incoming*: limit to 800×800 if offered
   * Save.
4. Open `lib/core/config/app_config.dart` and set:
   ```dart
   static const String cloudinaryCloudName = 'dxyz123ab';          // your cloud name
   static const String cloudinaryUploadPreset = 'clinic_translator_unsigned';
   ```
5. Restart the app and add a profile picture.

The cloud name and preset name are **not secrets**. Never put the Cloudinary **API secret** in the app. Because the app has no secret, "Remove picture" clears the picture from your profile but cannot delete the file on Cloudinary; delete old images in the Cloudinary Media Library if needed.

### C5. Deploy the AI translation function
1. Create a Gemini API key at https://aistudio.google.com/apikey (use the same Google account).
2. Store it as a secret (you will be asked to paste it; it is never written to a file):
   ```powershell
   firebase functions:secrets:set GEMINI_API_KEY
   ```
3. Install and deploy:
   ```powershell
   cd functions
   npm install
   npm test            # optional: runs the function's unit tests
   cd ..
   firebase deploy --only functions
   ```
4. In the app, open **Profile → Settings → Language & translation** and make sure **AI translation** is selected.

If the default model name ever stops working, create `functions/.env` with `GEMINI_MODEL=<model>` (see `functions/.env.example` and https://ai.google.dev/gemini-api/docs/models) and deploy again.

### C6. (Optional) Make yourself a reviewer
1. Sign up in the app.
2. Firebase console → Firestore → `users` → your document → add field `isReviewer` (boolean) = `true`.
3. In the app: **Profile → Review reports** appears. (The app itself can never set this flag.)

## Part D — Create and start an emulator

1. Android Studio → **Tools → Device Manager → Create Virtual Device**.
2. Choose **Pixel 8** (or any phone) → **Next**.
3. Choose a system image **with Google Play** (the Play Store icon), API 34 or 35, `x86_64` → Download → Next → Finish.
   *Google Play images include the Google speech recogniser and text-to-speech engine needed for voice features.*
4. Press ▶ to start the emulator. First boot can take a few minutes.
5. On the emulator, sign in to the Play Store once and update the **Google** app and **Speech Recognition & Synthesis** (Speech Services by Google).

## Part E — Run the app

```powershell
flutter devices          # the emulator should be listed
flutter run
```
or in Android Studio pick the emulator in the device list and press ▶ (main.dart).

If you see **"Connect Firebase to continue"**, Part C2 was not completed: run `flutterfire configure`, then stop and restart the app.

## Part F — Testing on the emulator

### Authentication
1. Create account with a real-looking email, e.g. `nurse1@example.com`, password `clinic2026`.
2. Log out (Profile → Log out), log in again, try **Forgot password** with your real email.
3. Check Firebase console → Authentication → Users, and Firestore → `users`.

### Translator
1. Dashboard → **Start translation**.
2. Healthcare worker (bottom): type `Do you have a fever?` → Send. This is a phrasebook sentence, labelled **Phrasebook**.
3. Type a free sentence: `Take 2 tablets after eating, 3 times a day` → labelled **AI** (needs the deployed function).
4. Patient (top): tap the quick reply **Yego**.
5. Tap **Check meaning** under your message to see the back-translation.

### Voice on the emulator (uses your computer's microphone)
1. Emulator toolbar **⋯ (Extended controls) → Microphone** → turn on **"Virtual microphone uses host audio input"**. (This setting resets when the emulator restarts.)
2. Windows: Settings → Privacy & security → Microphone → allow desktop apps. macOS: System Settings → Privacy → Microphone → allow Android Studio / qemu.
3. In the translator, tap the large microphone on the healthcare-worker side, speak English, check the text, then Send.
4. Kinyarwanda speech recognition is usually **not available** on the emulator. The app shows a clear message and typing still works — this is expected and is a good point to mention in your demo.
5. Text-to-speech: tap **Listen** on an English message. If silent, raise the emulator volume and check Settings → System → Languages → Text-to-speech output.

### Profile pictures on the emulator
The emulator gallery is empty at first. Drag a `.jpg` file from your computer onto the emulator window (it is saved to Downloads), then Profile → tap the picture → Choose from gallery.

### Themes
Profile → Settings → Appearance: switch Light / Dark / System, pick an accent colour, change text size. Close and reopen the app: the choice is kept.

### Screenshots
Emulator toolbar → camera icon (saved to your Desktop), or Android Studio **Running Devices → camera icon**.

## Part G — Build the APK

```powershell
flutter build apk --release
```
APK: `build/app/outputs/flutter-apk/app-release.apk`. Install on the emulator by dragging the file onto it.

For your own signing key (optional), follow https://docs.flutter.dev/deployment/android#sign-the-app.

## Part H — Troubleshooting

| Problem | Fix |
|---|---|
| `minSdkVersion 21 cannot be smaller than 24` | Set `minSdk = 24` in `android/app/build.gradle.kts`. |
| NDK version error from a Firebase plugin | Use the NDK version the error message asks for: `ndkVersion = "<version>"` in `android/app/build.gradle.kts`. |
| "The translation service is not deployed yet" | Do Part C5. Check `firebase functions:list`. |
| "The AI service is not configured correctly" | The API key or model is wrong. Re-run `firebase functions:secrets:set GEMINI_API_KEY`, redeploy. |
| `PERMISSION_DENIED` / "You do not have permission" | Deploy the rules and indexes (Part C4). New indexes take a few minutes to build. |
| "Upload failed: Upload preset not found" | The preset name in `app_config.dart` must match Cloudinary exactly, and its signing mode must be **Unsigned**. |
| "The query requires an index" | Run `firebase deploy --only firestore:indexes` or click the link in the error. |
| Speech says "not available" | Use a Google Play emulator image and update Speech Services by Google. Kinyarwanda is often unsupported. |
| Email/password sign-in not enabled | Part C3, Authentication. |

---

## Firebase setup status

Be precise about what was and was not done:

| Item | Status |
|---|---|
| Existing project `clinictranslator-e6c91` inspected | **Not done** — the assistant had no access to your Firebase account. Nothing was created, changed or deleted. |
| Android app registration | **Manual** — run `flutterfire configure` (Part C2). Package: `com.clinictranslator.clinic_translator`. |
| `lib/firebase_options.dart` | **Placeholder** in the ZIP; replaced by FlutterFire CLI. |
| `android/app/google-services.json` | **Not included**; written by FlutterFire CLI. |
| Authentication (Email/Password) | Code complete; **enable in console** (C3). Not tested against the live project. |
| Firestore data access | Code complete; rules + indexes written; **deploy** (C4). Not tested against the live project. |
| Firestore rules | Written and reviewed; **not run in the emulator or deployed**. |
| Profile pictures (Cloudinary) | Code complete; **create the unsigned preset and add the cloud name** (C4b). Not tested. |
| Cloud Function `translateText` | TypeScript compiled and **10 unit tests passed** locally; module loads and exposes the callable with the `GEMINI_API_KEY` secret. **Not deployed, and no real Gemini call was made** (no API key). |
| Gemini API key | **Manual** — Secret Manager (C5). Never stored in code. |
