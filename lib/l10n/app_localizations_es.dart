// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get description =>
      'Nanas y ruido blanco en reproducción continua y aleatoria, para ayudar a dormir.';

  @override
  String get descriptionBackground =>
      'Siguen sonando con la pantalla bloqueada.';

  @override
  String get listenTo => 'Qué escuchar';

  @override
  String get music => 'Música';

  @override
  String get noise => 'Ruido blanco';

  @override
  String get addNoises => 'Añadir también:';

  @override
  String get duration => 'Duración';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String get timeLeft => 'Tiempo restante';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Reanudar';

  @override
  String get stop => 'Detener';

  @override
  String get donate => 'Donar';

  @override
  String get about => 'Información';

  @override
  String version(String version) {
    return 'Versión $version';
  }

  @override
  String get thanks => 'Gracias a Mircoso Developer';

  @override
  String get license =>
      'Software libre con licencia GNU AGPL v3 o posterior, distribuido sin ninguna garantía.';

  @override
  String get advice =>
      'Mantén el volumen bajo y el dispositivo lejos de la cuna.';

  @override
  String get sourceCode => 'Código fuente';

  @override
  String get privacy => 'Privacidad';

  @override
  String get thirdParty => 'Licencias de terceros';
}
