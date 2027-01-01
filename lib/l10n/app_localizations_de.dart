// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get description =>
      'Schlaflieder und weißes Rauschen in zufälliger Endlosschleife, zum sanften Einschlafen.';

  @override
  String get descriptionBackground =>
      'Die Wiedergabe läuft auch bei gesperrtem Bildschirm weiter.';

  @override
  String get listenTo => 'Was möchten Sie hören?';

  @override
  String get music => 'Musik';

  @override
  String get noise => 'Rauschen';

  @override
  String get addNoises => 'Auch abspielen:';

  @override
  String get duration => 'Dauer';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get timeLeft => 'Verbleibende Zeit';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get stop => 'Stopp';

  @override
  String get donate => 'Spenden';

  @override
  String get about => 'Informationen';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get thanks => 'Dank an Mircoso Developer';

  @override
  String get license =>
      'Freie Software unter der GNU AGPL v3 oder neuer, ohne jede Gewährleistung.';

  @override
  String get advice =>
      'Halten Sie die Lautstärke niedrig und das Gerät vom Bettchen fern.';

  @override
  String get sourceCode => 'Quellcode';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get thirdParty => 'Lizenzen Dritter';
}
