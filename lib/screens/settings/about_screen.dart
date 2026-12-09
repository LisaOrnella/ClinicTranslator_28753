import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/responsive.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ResponsiveBody(maxWidth: 640, child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const Center(child: AppLogo(size: 88)),
          const SizedBox(height: 16),
          Center(child: Text(AppConfig.appName, style: text.headlineSmall)),
          Center(child: Text('Version ${AppConfig.version}', style: text.bodySmall)),
          const SizedBox(height: 20),
          Text(
            'At a clinic, a language barrier can mean the wrong treatment. Clinic Translator lets a nurse '
            'and a patient with no shared language talk through one phone, turn by turn, in English and '
            'Kinyarwanda, with AI translation, speech, an offline phrasebook and consent-based saving.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: const [
                ListTile(leading: Icon(Icons.school_rounded), title: Text('Mobile Programming capstone'), subtitle: Text('Project ${AppConfig.projectNumber}: Clinic Translator')),
                ListTile(leading: Icon(Icons.person_rounded), title: Text(AppConfig.studentName), subtitle: Text('Student ${AppConfig.studentNumber}')),
                ListTile(leading: Icon(Icons.cloud_rounded), title: Text('Firebase project'), subtitle: Text(AppConfig.firebaseProjectId)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const DisclaimerBanner(),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: AppConfig.appName,
              applicationVersion: AppConfig.version,
            ),
            icon: const Icon(Icons.article_outlined),
            label: const Text('Open-source licences'),
          ),
          const SizedBox(height: 8),
          Text(
            'Font: Plus Jakarta Sans (SIL Open Font License 1.1). Illustrations and logo were made for this project.',
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      )),
    );
  }
}
