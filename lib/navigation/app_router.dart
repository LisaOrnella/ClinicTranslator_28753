import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../screens/admin/review_reports_screen.dart';
import '../screens/authentication/auth_gate.dart';
import '../screens/authentication/forgot_password_screen.dart';
import '../screens/authentication/login_screen.dart';
import '../screens/authentication/signup_screen.dart';
import '../screens/conversations/conversation_detail_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/onboarding/welcome_screen.dart';
import '../screens/phrasebook/favorites_screen.dart';
import '../screens/phrasebook/phrase_category_screen.dart';
import '../screens/phrasebook/phrase_detail_screen.dart';
import '../screens/phrasebook/phrasebook_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/settings/about_screen.dart';
import '../screens/settings/appearance_screen.dart';
import '../screens/settings/help_screen.dart';
import '../screens/settings/language_settings_screen.dart';
import '../screens/settings/my_reports_screen.dart';
import '../screens/settings/privacy_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/translator/consent_screen.dart';
import '../screens/translator/report_translation_screen.dart';
import '../screens/translator/translator_screen.dart';

/// Every screen reachable by name. Screens navigate with
/// `Navigator.pushNamed(context, Routes.x, arguments: ...)`.
class Routes {
  Routes._();

  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const authGate = '/app';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const translator = '/translator';
  static const consent = '/consent';
  static const reportTranslation = '/report-translation';
  static const phrasebook = '/phrasebook';
  static const phraseCategory = '/phrasebook/category';
  static const phraseDetail = '/phrasebook/phrase';
  static const favorites = '/favorites';
  static const conversationDetail = '/conversation';
  static const editProfile = '/profile/edit';
  static const settings = '/settings';
  static const appearance = '/settings/appearance';
  static const languageSettings = '/settings/language';
  static const help = '/help';
  static const about = '/about';
  static const privacy = '/privacy';
  static const myReports = '/reports/mine';
  static const reviewReports = '/admin/reports';
}

class ReportArgs {
  const ReportArgs({required this.message, this.conversationId});
  final ChatMessage message;
  final String? conversationId;
}

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      Routes.onboarding => const OnboardingScreen(),
      Routes.welcome => const WelcomeScreen(),
      Routes.authGate => const AuthGate(),
      Routes.login => const LoginScreen(),
      Routes.signup => const SignupScreen(),
      Routes.forgotPassword => ForgotPasswordScreen(initialEmail: args as String?),
      Routes.translator => const TranslatorScreen(),
      Routes.consent => const ConsentScreen(),
      Routes.reportTranslation => ReportTranslationScreen(args: args! as ReportArgs),
      Routes.phrasebook => const PhrasebookScreen(standalone: true),
      Routes.phraseCategory => PhraseCategoryScreen(categoryId: args! as String),
      Routes.phraseDetail => PhraseDetailScreen(phraseId: args! as String),
      Routes.favorites => const FavoritesScreen(),
      Routes.conversationDetail => ConversationDetailScreen(conversationId: args! as String),
      Routes.editProfile => const EditProfileScreen(),
      Routes.settings => const SettingsScreen(),
      Routes.appearance => const AppearanceScreen(),
      Routes.languageSettings => const LanguageSettingsScreen(),
      Routes.help => const HelpScreen(),
      Routes.about => const AboutScreen(),
      Routes.privacy => const PrivacyScreen(),
      Routes.myReports => const MyReportsScreen(),
      Routes.reviewReports => const ReviewReportsScreen(),
      _ => const _UnknownRoute(),
    };
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}

class _UnknownRoute extends StatelessWidget {
  const _UnknownRoute();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const Center(child: Text('Page not found.')),
    );
  }
}
