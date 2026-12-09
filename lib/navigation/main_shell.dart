import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/widgets/app_widgets.dart';
import '../core/widgets/responsive.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/phrasebook_provider.dart';
import '../screens/conversations/history_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/phrasebook/phrasebook_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/translator/translate_setup_screen.dart';

enum AppTab { home, translate, phrasebook, history, profile }

/// Bottom navigation with five tabs. Tabs keep their state (IndexedStack).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Lets any screen inside the shell switch tabs, e.g. "See all" buttons.
  static void goTo(BuildContext context, AppTab tab) =>
      context.findAncestorStateOfType<_MainShellState>()?.select(tab);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  AppTab _tab = AppTab.home;

  @override
  void initState() {
    super.initState();
    // Community phrases in Firestore can be read once signed in.
    final uid = context.read<AuthProvider>().uid;
    context.read<PhrasebookProvider>().bindUser(uid);
  }

  void select(AppTab tab) => setState(() => _tab = tab);

  static const _icons = [
    (Icons.home_outlined, Icons.home_rounded, 'nav_home'),
    (Icons.translate_outlined, Icons.translate_rounded, 'nav_translate'),
    (Icons.menu_book_outlined, Icons.menu_book_rounded, 'nav_phrasebook'),
    (Icons.history_outlined, Icons.history_rounded, 'nav_history'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'nav_profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageProvider>().strings;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= Breakpoints.medium;

    final pages = IndexedStack(
      index: _tab.index,
      children: const [
        DashboardScreen(),
        TranslateSetupScreen(),
        PhrasebookScreen(),
        HistoryScreen(),
        ProfileScreen(),
      ],
    );

    if (!wide) {
      return Scaffold(
        body: pages,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab.index,
          onDestinationSelected: (i) => select(AppTab.values[i]),
          destinations: [
            for (final (icon, selected, key) in _icons)
              NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: s.t(key)),
          ],
        ),
      );
    }

    // Tablets and browsers: side navigation rail, content centred with a max width.
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _tab.index,
            onDestinationSelected: (i) => select(AppTab.values[i]),
            extended: width >= 1200,
            minExtendedWidth: 200,
            labelType: width >= 1200 ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            backgroundColor: scheme.surface,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(size: 40),
                  if (width >= 1200) ...[
                    const SizedBox(width: 12),
                    Text('Clinic Translator', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ],
              ),
            ),
            destinations: [
              for (final (icon, selected, key) in _icons)
                NavigationRailDestination(
                  icon: Icon(icon),
                  selectedIcon: Icon(selected),
                  label: Text(s.t(key)),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: ResponsiveBody(maxWidth: 1080, child: pages)),
        ],
      ),
    );
  }
}
