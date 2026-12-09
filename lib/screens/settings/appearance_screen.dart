import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/theme_provider.dart';
import '../../core/widgets/responsive.dart';

/// Theme mode, accent colour and text size. Changes apply instantly and are saved.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ResponsiveBody(maxWidth: 640, child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const _Preview(),
          const SizedBox(height: 24),
          Text('Theme', style: text.titleSmall),
          const SizedBox(height: 10),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_rounded), label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_rounded), label: Text('Dark')),
              ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_rounded), label: Text('System')),
            ],
            selected: {theme.mode},
            onSelectionChanged: (s) => theme.setMode(s.first),
          ),
          const SizedBox(height: 24),
          Text('Accent colour', style: text.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (var i = 0; i < AppColors.accents.length; i++)
                _AccentSwatch(
                  option: AppColors.accents[i],
                  selected: theme.accentIndex == i,
                  onTap: () => theme.setAccent(i),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Text size', style: text.titleSmall),
          const SizedBox(height: 10),
          SegmentedButton<double>(
            segments: const [
              ButtonSegment(value: 0.9, label: Text('Small')),
              ButtonSegment(value: 1.0, label: Text('Default')),
              ButtonSegment(value: 1.15, label: Text('Large')),
              ButtonSegment(value: 1.3, label: Text('XL')),
            ],
            selected: {theme.textScale},
            onSelectionChanged: (s) => theme.setTextScale(s.first),
          ),
          const SizedBox(height: 8),
          Text(
            'Larger text helps patients with low vision read translations.',
            style: text.bodySmall,
          ),
        ],
      )),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({required this.option, required this.selected, required this.onTap});
  final AccentOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: option.name,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: option.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                  width: 3,
                ),
              ),
              child: selected ? const Icon(Icons.check_rounded, color: Colors.white) : null,
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 64,
              child: Text(option.name, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: scheme.primary, child: Icon(Icons.forum_rounded, color: scheme.onPrimary)),
                const SizedBox(width: 12),
                Expanded(child: Text('Preview', style: Theme.of(context).textTheme.titleMedium)),
                Switch(value: true, onChanged: (_) {}),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(16)),
              child: Text('Where does it hurt?  ·  Ni hehe hakubabaza?',
                  style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: () {}, child: const Text('Start translation')),
          ],
        ),
      ),
    );
  }
}
