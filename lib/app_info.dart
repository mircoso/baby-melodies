/// Public facts about the app, shown in the "Informazioni" dialog.
abstract final class AppInfo {
  static const version = '3.0.0';
  static const copyright = '© 2027 Mirco Solato';

  /// Source code of this version: the AGPL requires offering it to the people
  /// who use the app over the network. Forks must point this to their own code.
  static final source = Uri.parse('https://github.com/mircoso/baby-melodies');
  static final donate = Uri.parse('https://paypal.me/MircoSolato');

  /// The page holds every language, each under its own code.
  static Uri privacy(String languageCode) =>
      Uri.parse('https://babymelodies.mircoso.com/privacy#$languageCode');
}
