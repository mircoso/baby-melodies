// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get description =>
      'Canções de embalar e ruído branco em reprodução contínua e aleatória, para ajudar a dormir.';

  @override
  String get descriptionBackground => 'Continuam a tocar com o ecrã bloqueado.';

  @override
  String get listenTo => 'O que ouvir';

  @override
  String get music => 'Música';

  @override
  String get noise => 'Ruído branco';

  @override
  String get addNoises => 'Adicionar também:';

  @override
  String get duration => 'Duração';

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
  String get timeLeft => 'Tempo restante';

  @override
  String get play => 'Reproduzir';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Retomar';

  @override
  String get stop => 'Parar';

  @override
  String get donate => 'Doar';

  @override
  String get about => 'Informações';

  @override
  String version(String version) {
    return 'Versão $version';
  }

  @override
  String get thanks => 'Obrigado a Mircoso Developer';

  @override
  String get license =>
      'Software livre com licença GNU AGPL v3 ou posterior, distribuído sem qualquer garantia.';

  @override
  String get advice =>
      'Mantenha o volume baixo e o dispositivo longe do berço.';

  @override
  String get sourceCode => 'Código-fonte';

  @override
  String get privacy => 'Privacidade';

  @override
  String get thirdParty => 'Licenças de terceiros';
}
