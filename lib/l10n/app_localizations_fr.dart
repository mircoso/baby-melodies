// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get description =>
      'Berceuses et bruits blancs en lecture continue et aléatoire, pour favoriser le sommeil.';

  @override
  String get descriptionBackground =>
      'La lecture continue même avec l\'écran verrouillé.';

  @override
  String get listenTo => 'Que voulez-vous écouter ?';

  @override
  String get music => 'Musique';

  @override
  String get noise => 'Bruits blancs';

  @override
  String get addNoises => 'Ajouter aussi :';

  @override
  String get duration => 'Durée';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String get timeLeft => 'Temps restant';

  @override
  String get play => 'Lecture';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get stop => 'Arrêter';

  @override
  String get donate => 'Faire un don';

  @override
  String get about => 'Informations';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get thanks => 'Merci à Mircoso Developer';

  @override
  String get license =>
      'Logiciel libre sous licence GNU AGPL v3 ou ultérieure, distribué sans aucune garantie.';

  @override
  String get advice =>
      'Gardez un volume bas et éloignez l\'appareil du berceau.';

  @override
  String get sourceCode => 'Code source';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get thirdParty => 'Licences tierces';
}
