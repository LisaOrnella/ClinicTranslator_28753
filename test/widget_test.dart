import 'package:clinic_translator/core/widgets/state_views.dart';
import 'package:clinic_translator/providers/favorites_provider.dart';
import 'package:clinic_translator/providers/phrasebook_provider.dart';
import 'package:clinic_translator/providers/theme_provider.dart';
import 'package:clinic_translator/screens/phrasebook/phrasebook_screen.dart';
import 'package:clinic_translator/screens/settings/appearance_screen.dart';
import 'package:clinic_translator/services/phrasebook_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('ErrorView shows a Retry button that works', (tester) async {
    var retried = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ErrorView(message: 'Offline', onRetry: () => retried = true)),
    ));
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });

  testWidgets('Theme changes apply and are saved', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final theme = ThemeProvider(prefs);
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: theme,
      child: const MaterialApp(home: AppearanceScreen()),
    ));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(theme.mode, ThemeMode.dark);
    expect(prefs.getString('theme_mode'), 'dark');

    await tester.ensureVisible(find.text('Care Teal'));
    await tester.tap(find.text('Care Teal'));
    await tester.pumpAndSettle();
    expect(theme.accentIndex, 1);
    expect(prefs.getInt('accent_index'), 1);
  });

  testWidgets('Offline phrasebook loads and filters by search', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PhrasebookProvider(PhrasebookService(prefs, cloudEnabled: false), prefs),
        ),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(prefs, cloudEnabled: false)),
      ],
      child: const MaterialApp(home: PhrasebookScreen(standalone: true)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Categories'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'penicillin');
    await tester.pumpAndSettle();
    expect(find.text('I am allergic to penicillin.'), findsOneWidget);
    expect(find.text('Mfite aleriji ya penisiline.'), findsOneWidget);
  });
}
