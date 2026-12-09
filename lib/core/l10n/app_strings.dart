import '../constants/languages.dart';

/// Interface text in English and Kinyarwanda.
///
/// The translator, consent and phrasebook screens always show both languages
/// side by side. This table covers the main navigation and dashboard so a
/// Kinyarwanda-speaking user can choose Kinyarwanda as the interface language.
/// Kinyarwanda strings should be reviewed by a native speaker.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  static const Map<String, Map<AppLanguage, String>> _values = {
    'nav_home': {AppLanguage.english: 'Home', AppLanguage.kinyarwanda: 'Ahabanza'},
    'nav_translate': {AppLanguage.english: 'Translate', AppLanguage.kinyarwanda: 'Sobanura'},
    'nav_phrasebook': {AppLanguage.english: 'Phrases', AppLanguage.kinyarwanda: 'Interuro'},
    'nav_history': {AppLanguage.english: 'History', AppLanguage.kinyarwanda: 'Amateka'},
    'nav_profile': {AppLanguage.english: 'Profile', AppLanguage.kinyarwanda: 'Umwirondoro'},
    'greeting_morning': {AppLanguage.english: 'Good morning', AppLanguage.kinyarwanda: 'Mwaramutse'},
    'greeting_afternoon': {AppLanguage.english: 'Good afternoon', AppLanguage.kinyarwanda: 'Mwiriwe'},
    'greeting_evening': {AppLanguage.english: 'Good evening', AppLanguage.kinyarwanda: 'Mwiriwe'},
    'start_translation': {AppLanguage.english: 'Start translation', AppLanguage.kinyarwanda: 'Tangira gusobanura'},
    'start_translation_sub': {
      AppLanguage.english: 'Talk face to face, turn by turn, on one phone.',
      AppLanguage.kinyarwanda: 'Muvugane imbonankubone, umwe nyuma y\'undi, kuri telefoni imwe.',
    },
    'phrasebook': {AppLanguage.english: 'Phrasebook', AppLanguage.kinyarwanda: 'Igitabo cy\'interuro'},
    'works_offline': {AppLanguage.english: 'Works offline', AppLanguage.kinyarwanda: 'Ikora nta interineti'},
    'recent_conversations': {AppLanguage.english: 'Recent conversations', AppLanguage.kinyarwanda: 'Ibiganiro biheruka'},
    'favorite_phrases': {AppLanguage.english: 'Favourite phrases', AppLanguage.kinyarwanda: 'Interuro ukunda'},
    'see_all': {AppLanguage.english: 'See all', AppLanguage.kinyarwanda: 'Reba byose'},
    'tips': {AppLanguage.english: 'Communication tips', AppLanguage.kinyarwanda: 'Inama zo kuvugana'},
    'saved': {AppLanguage.english: 'Saved', AppLanguage.kinyarwanda: 'Byabitswe'},
    'favorites': {AppLanguage.english: 'Favourites', AppLanguage.kinyarwanda: 'Ibyo ukunda'},
    'reports': {AppLanguage.english: 'Reports', AppLanguage.kinyarwanda: 'Raporo'},
    'settings': {AppLanguage.english: 'Settings', AppLanguage.kinyarwanda: 'Igenamiterere'},
    'appearance': {AppLanguage.english: 'Appearance', AppLanguage.kinyarwanda: 'Imigaragarire'},
    'language': {AppLanguage.english: 'Language', AppLanguage.kinyarwanda: 'Ururimi'},
    'help': {AppLanguage.english: 'Help', AppLanguage.kinyarwanda: 'Ubufasha'},
    'about': {AppLanguage.english: 'About', AppLanguage.kinyarwanda: 'Ibyerekeye'},
    'privacy': {AppLanguage.english: 'Privacy', AppLanguage.kinyarwanda: 'Ibanga'},
    'log_out': {AppLanguage.english: 'Log out', AppLanguage.kinyarwanda: 'Sohoka'},
    'edit_profile': {AppLanguage.english: 'Edit profile', AppLanguage.kinyarwanda: 'Hindura umwirondoro'},
  };

  String t(String key) => _values[key]?[language] ?? _values[key]?[AppLanguage.english] ?? key;
}
