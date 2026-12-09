import 'package:flutter/material.dart';
import '../../core/widgets/responsive.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const _sections = [
    (Icons.mic_off_rounded, 'Microphone', 'The microphone is used only after you tap the microphone button, and stops after a pause or when you tap Stop or Cancel. No audio is recorded, uploaded or stored. Only the recognised text is used.'),
    (Icons.memory_rounded, 'Conversations', 'Messages stay only on this phone\'s memory until both people agree to save them. Clearing a conversation removes it from the screen.'),
    (Icons.verified_user_rounded, 'Consent', 'Saving requires two separate agreements: the healthcare worker\'s and the patient\'s, explained in both languages. The consent wording version and time are stored with the conversation.'),
    (Icons.lock_rounded, 'Who can see saved data', 'A saved conversation can be read only by the account that saved it. Firestore security rules enforce this on the server. Other users cannot read your profile or conversations.'),
    (Icons.delete_forever_rounded, 'Deleting', 'Saved conversations can be deleted at any time from History. The patient receives a reference code to ask for deletion.'),
    (Icons.translate_rounded, 'Translation', 'To translate, the message text is sent over an encrypted connection to a Firebase Cloud Function, which asks Google Gemini for a translation. It is not stored by the app unless you save the conversation.'),
    (Icons.medical_information_rounded, 'Minimal data', 'Do not type names, ID numbers or other identifying details unless they are needed. Titles and reports should not contain personal details.'),
    (Icons.flag_rounded, 'Reports', 'Translation reports store the original text, the translation, the language pair and your comment, so a reviewer can check them.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: ResponsiveBody(maxWidth: 720, child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: _sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final (icon, title, body) = _sections[i];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
              title: Text(title, style: Theme.of(context).textTheme.titleSmall),
              subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(body)),
            ),
          );
        },
      )),
    );
  }
}
