import 'package:flutter/material.dart';

import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/responsive.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faq = [
    (
      'How does a conversation work?',
      'Open Start translation. The healthcare worker uses the bottom half, the patient uses the top half. '
          'Each person types or speaks in their own language and the translation appears on the other half. '
          'The coloured bar in the middle shows whose turn it is.'
    ),
    (
      'Can the patient speak instead of typing?',
      'Yes. Each half has its own large microphone button. Tap it, speak, then check or edit the text before '
          'tapping Send. The microphone only turns on after a tap and stops by itself after a pause. Audio is never '
          'recorded or stored; only the recognised text is used.'
    ),
    (
      'Why does Kinyarwanda speech or audio not work on my phone?',
      'Speech recognition and text-to-speech come from the phone, not from this app. Many Android phones and '
          'emulators do not include Kinyarwanda. When it is missing the app tells you and typing still works. '
          'English is usually available.'
    ),
    (
      'How do I use the microphone on the Android Emulator?',
      'In the emulator toolbar open "..." (Extended controls) > Microphone and turn on "Virtual microphone uses '
          'host audio input". Also allow microphone access for the emulator in your computer\'s privacy settings. '
          'The Google app must be installed and updated on the emulator image (use a "Google Play" system image).'
    ),
    (
      'How safe are the translations?',
      'AI translations can contain mistakes. The app checks that numbers (doses, times) are kept, marks messages '
          'about medicine, allergies and emergencies, and lets you translate a message back ("Check meaning") to '
          'confirm it. For consent forms, bad news or complex diagnoses, use a professional interpreter.'
    ),
    (
      'What is DEMO MODE?',
      'A practice mode with no AI: only phrasebook sentences are translated. It is clearly labelled everywhere. '
          'Switch to AI translation in Settings > Language & translation.'
    ),
    (
      'Is anything saved?',
      'Nothing is saved unless both people tick their consent box. Saved conversations are visible only to the '
          'account that saved them, and either person can ask for them to be deleted using the reference code.'
    ),
    (
      'How do reported translations improve the phrasebook?',
      'Reports go to a reviewer. Only when a reviewer approves a correction is it added to the phrasebook, marked '
          '"Reviewed correction". Reports are never trusted automatically.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ResponsiveBody(maxWidth: 720, child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final (q, a) in _faq)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                shape: const RoundedRectangleBorder(side: BorderSide.none),
                title: Text(q, style: Theme.of(context).textTheme.titleSmall),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [Text(a)],
              ),
            ),
          const SizedBox(height: 8),
          const DisclaimerBanner(),
        ],
      )),
    );
  }
}
