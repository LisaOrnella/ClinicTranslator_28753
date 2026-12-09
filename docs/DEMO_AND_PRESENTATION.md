# Demo, presentation and screenshots

## Before the presentation
- Emulator running, app installed, **logged out**, onboarding reset (uninstall/reinstall, or clear app data).
- A second test account that is a **reviewer** (`isReviewer: true`) — or make your own account a reviewer.
- Emulator microphone enabled (Extended controls → Microphone → host audio input).
- A small `.jpg` dragged onto the emulator for the profile picture.
- One earlier saved conversation in History, so the list is not empty.
- Internet on; know how to toggle airplane mode (swipe down the emulator's quick settings).

## Demo sequence (about 8–10 minutes)

| # | Show | Say (key point) |
|---|---|---|
| 1 | Open the app: splash | "A nurse and a patient with no shared language, one phone." |
| 2 | Onboarding (swipe 2–3 pages, Get started) | Shown only once. Bilingual titles. |
| 3 | Sign up as **Nurse** (show a validation error first) | Real Firebase Auth; profile saved in Firestore. |
| 4 | Dashboard | Greeting, Start translation, stats, device language support, tips. |
| 5 | Profile → Edit profile (clinic, department) | Live update of the dashboard (Firestore listener). |
| 6 | Upload a profile picture (progress ring) | Uploaded to Cloudinary (free plan, unsigned preset, no secret in the app). |
| 7 | Settings → Appearance: Dark + Care Teal + Large text | Persisted with SharedPreferences. |
| 8 | Start translation | Two halves, each in its own language; turn bar. |
| 9 | Nurse types (or speaks) "Where does it hurt?" | Phrasebook match: instant, works offline. |
| 10 | Nurse types "Take 2 tablets 3 times a day after eating" | AI translation through the Cloud Function. Point out "Check meaning". |
| 11 | Patient side: **Listen** (or explain no Kinyarwanda voice on emulator) | Honest device limitation, no crash. |
| 12 | Patient taps **mic** (or quick reply **Yego**, or types "Ndababara mu nda") | Speech input is optional; patient can type or tap. |
| 13 | English appears for the nurse → **Listen** | English TTS. |
| 14 | Show a safety warning: type "Take 500 mg" and explain the number check | The hard part: safe enough translations. |
| 15 | Airplane mode → Phrasebook: search "allergic", open, Listen, Show full screen | Offline phrasebook. |
| 16 | Star two phrases → Favourites | Synced to the account. |
| 17 | Back to translator → Save conversation → both ticks → reference code | Consent from both sides. |
| 18 | History → open transcript | Live list, search by code. |
| 19 | Delete the conversation (bilingual confirm) | Either side can ask. |
| 20 | Report an incorrect translation → My reports (PENDING) → reviewer approves → phrase appears as "Reviewed correction" | Flags improve the phrasebook only after review. |

Close with: architecture slide (Provider + services + Firebase), security rules, limitations, future work.

## Suggested slides (10–12)
1. Title — Clinic Translator, name, ID 28753, project 70
2. Problem — language barriers cause wrong treatment
3. Users and the one-phone, two-person scenario
4. Requirements from the brief and how each is met (table from README)
5. The hard part — turn-taking design + translation safety features
6. Architecture diagram (screens → providers → services → Firebase/device)
7. Data model + security rules (owner-only, consent required, reviewer flag)
8. AI backend — Cloud Function, secret key, prompt rules, number check
9. Voice — speech input and TTS, honest device support
10. Live demo
11. Testing — what is automated, what was manual
12. Limitations and future improvements

## Demo video outline (YouTube, 4–6 minutes)
1. 0:00 Hook: one sentence on the problem, logo.
2. 0:20 Onboarding and sign-up.
3. 0:50 Dashboard tour.
4. 1:10 Full conversation: nurse types, AI translation, patient replies with quick reply and typing, Listen, Check meaning.
5. 2:40 Voice input (English) and the Kinyarwanda limitation message.
6. 3:10 Offline phrasebook in airplane mode, favourites.
7. 3:40 Save with consent, history, delete.
8. 4:10 Report → reviewer approves → reviewed phrase.
9. 4:40 Themes and profile picture.
10. 5:00 Architecture and closing.

Record with the emulator's screen recorder (Extended controls → Record and playback) or OBS.

## Screenshots checklist
- [ ] Splash
- [ ] Onboarding page 1 and 5
- [ ] Welcome
- [ ] Sign-up with a validation error
- [ ] Dashboard (light) and Dashboard (dark)
- [ ] Translate tab (language setup)
- [ ] Translator with 4–6 messages, one with "Check meaning" result
- [ ] Translator listening state (red mic)
- [ ] Face-to-face mode
- [ ] Consent screen and reference code dialog
- [ ] History list and transcript
- [ ] Phrasebook categories, search results, phrase detail, full-screen "Show"
- [ ] Favourites
- [ ] Report translation screen; reviewer screen
- [ ] Profile and Edit profile with upload progress
- [ ] Settings, Appearance, Language & translation
- [ ] Help, Privacy, About

## Figma
The brief requires your own design made in Figma first, covering every screen. Use the screenshots above as reference frames in Figma, then link the Figma file in the README.
