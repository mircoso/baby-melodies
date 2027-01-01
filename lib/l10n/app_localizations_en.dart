// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get description =>
      'Lullabies and white noise, shuffled and played non-stop, to help your little one fall asleep.';

  @override
  String get descriptionBackground =>
      'It keeps playing with the screen locked.';

  @override
  String get listenTo => 'What to play';

  @override
  String get music => 'Music';

  @override
  String get noise => 'White noise';

  @override
  String get addNoises => 'Also include:';

  @override
  String get duration => 'Duration';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get timeLeft => 'Time left';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get stop => 'Stop';

  @override
  String get donate => 'Donate';

  @override
  String get about => 'About';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get thanks => 'Thanks to Mircoso Developer';

  @override
  String get license =>
      'Free software under the GNU AGPL v3 or later, distributed without any warranty.';

  @override
  String get advice => 'Keep the volume low and the device away from the cot.';

  @override
  String get sourceCode => 'Source code';

  @override
  String get privacy => 'Privacy';

  @override
  String get thirdParty => 'Third-party licences';
}
