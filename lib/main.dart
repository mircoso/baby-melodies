import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controllers/sleep_controller.dart';
import 'l10n/app_localizations.dart';
import 'services/app_language.dart';
import 'services/background_update.dart';
import 'services/baby_audio_handler.dart';
import 'services/extra_noises.dart';
import 'services/web_audio_fix.dart';
import 'ui/app_theme.dart';
import 'ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Roboto',
    ], await rootBundle.loadString('assets/fonts/LICENSE-Roboto.txt'));
  });

  applyWebAudioFix();

  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  final language = AppLanguage();
  await language.load();
  final extraNoises = await ExtraNoises.load();

  final handler = await AudioService.init(
    builder: () => BabyAudioHandler(language),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.mircoso.babymelodies.playback',
      androidNotificationChannelName: 'Riproduzione',
      androidNotificationIcon: 'drawable/ic_stat_music',
      // Stop the foreground service while paused, so Android can reclaim the
      // app if the parent forgets about it; the notification stays to resume.
      androidStopForegroundOnPause: true,
    ),
  );

  final controller = SleepController(
    handler,
    extraNoises: extraNoises,
    onExtraNoisesChanged: ExtraNoises.save,
  );
  allowBackgroundUpdates(controller);

  runApp(BabyMelodiesApp(controller: controller, language: language));
}

class BabyMelodiesApp extends StatelessWidget {
  const BabyMelodiesApp({super.key, required this.controller, required this.language});

  final SleepController controller;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: language,
      builder: (context, locale, _) => MaterialApp(
        title: 'Baby Melodies',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: HomePage(controller: controller, language: language),
      ),
    );
  }
}
