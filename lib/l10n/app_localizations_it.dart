// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get description =>
      'Ninne nanne e rumori bianchi in riproduzione continua e casuale, per conciliare il sonno.';

  @override
  String get descriptionBackground =>
      'Continuano anche con lo schermo bloccato.';

  @override
  String get listenTo => 'Cosa ascoltare';

  @override
  String get music => 'Musica';

  @override
  String get noise => 'Rumori bianchi';

  @override
  String get addNoises => 'Aggiungi anche:';

  @override
  String get duration => 'Durata';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String get timeLeft => 'Tempo rimanente';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Riprendi';

  @override
  String get stop => 'Stop';

  @override
  String get donate => 'Dona';

  @override
  String get about => 'Informazioni';

  @override
  String version(String version) {
    return 'Versione $version';
  }

  @override
  String get thanks => 'Grazie a Mircoso Developer';

  @override
  String get license =>
      'Software libero con licenza GNU AGPL v3 o successiva, distribuito senza alcuna garanzia.';

  @override
  String get advice =>
      'Tieni il volume basso e il dispositivo lontano dalla culla.';

  @override
  String get sourceCode => 'Codice sorgente';

  @override
  String get privacy => 'Privacy';

  @override
  String get thirdParty => 'Licenze di terze parti';
}
