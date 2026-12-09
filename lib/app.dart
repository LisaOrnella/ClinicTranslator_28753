import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'navigation/app_router.dart';
import 'providers/audio_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/conversation_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/language_provider.dart';
import 'providers/phrasebook_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/report_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/translator_provider.dart';
import 'providers/voice_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/conversation_service.dart';
import 'services/phrasebook_service.dart';
import 'services/report_service.dart';
import 'services/speech_service.dart';
import 'services/storage_service.dart';
import 'services/translation_service.dart';
import 'services/tts_service.dart';
import 'services/user_service.dart';

class ClinicTranslatorApp extends StatelessWidget {
  const ClinicTranslatorApp({super.key, required this.prefs, this.firebaseError});

  final SharedPreferences prefs;

  /// Not null when Firebase could not start (usually: not configured yet).
  final String? firebaseError;

  bool get firebaseReady => firebaseError == null;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Work without Firebase: settings, offline phrasebook, audio.
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
        ChangeNotifierProvider(create: (_) => LanguageProvider(prefs)),
        ChangeNotifierProvider(
          create: (_) => PhrasebookProvider(
            PhrasebookService(prefs, cloudEnabled: firebaseReady),
            prefs,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AudioProvider(TtsService())),
        ChangeNotifierProvider(create: (_) => VoiceProvider(SpeechService())),
        if (!firebaseReady)
          ChangeNotifierProvider(create: (_) => FavoritesProvider(prefs, cloudEnabled: false)),

        // Need Firebase.
        if (firebaseReady) ..._firebaseProviders(),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(theme.accent),
          darkTheme: AppTheme.dark(theme.accent),
          themeMode: theme.mode,
          onGenerateRoute: AppRouter.onGenerateRoute,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(textScaler: TextScaler.linear(theme.textScale)),
              child: child!,
            );
          },
          home: SplashScreen(firebaseReady: firebaseReady, firebaseError: firebaseError),
        ),
      ),
    );
  }

  List<SingleChildWidget> _firebaseProviders() {
    final storage = StorageService();
    final users = UserService();
    final conversations = ConversationService();
    return [
      ChangeNotifierProvider(
        create: (_) => AuthProvider(
          authService: AuthService(),
          userService: users,
          storageService: storage,
        ),
      ),
      ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
        create: (_) => ProfileProvider(userService: users, storageService: storage),
        update: (_, auth, profile) => profile!..bindUser(auth.uid),
      ),
      ChangeNotifierProxyProvider<AuthProvider, FavoritesProvider>(
        create: (_) => FavoritesProvider(prefs),
        update: (_, auth, favorites) => favorites!..bindUser(auth.uid),
      ),
      ChangeNotifierProvider(
        create: (context) {
          final phrasebook = context.read<PhrasebookProvider>();
          final language = context.read<LanguageProvider>();
          return TranslatorProvider(
            translationService: TranslationService(),
            conversationService: conversations,
            phrases: () => phrasebook.phrases,
            mode: () => language.translationMode,
            staffLanguage: language.staffLanguage,
          );
        },
      ),
      ChangeNotifierProxyProvider<AuthProvider, ConversationProvider>(
        create: (context) {
          final translator = context.read<TranslatorProvider>();
          return ConversationProvider(conversations)..onDeleted = translator.forgetSavedConversation;
        },
        update: (_, auth, history) => history!..bindUser(auth.uid),
      ),
      ChangeNotifierProvider(create: (_) => ReportProvider(ReportService())),
    ];
  }
}
