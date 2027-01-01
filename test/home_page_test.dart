import 'package:baby_melodies/controllers/sleep_controller.dart';
import 'package:baby_melodies/l10n/app_localizations.dart';
import 'package:baby_melodies/main.dart';
import 'package:baby_melodies/services/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small phone in ${locale.languageCode}', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final controller = SleepController(FakeMelodyPlayer());
      addTearDown(controller.dispose);
      await tester.pumpWidget(BabyMelodiesApp(controller: controller, language: AppLanguage()));
      await tester.pumpAndSettle();

      final l10n = lookupAppLocalizations(locale);
      await tester.tap(find.text(l10n.noise));
      expect(controller.sound, Sound.noise);

      await tester.ensureVisible(find.text(l10n.about));
      await tester.tap(find.text(l10n.about));
      await tester.pumpAndSettle();
      expect(find.text(l10n.advice), findsOneWidget);
      expect(find.text(l10n.privacy), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(l10n.play), findsOneWidget);
    });
  }

  testWidgets('the picked language is used at once and remembered', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.localesTestValue = const [Locale('it')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final controller = SleepController(FakeMelodyPlayer());
    addTearDown(controller.dispose);
    final language = AppLanguage();
    await tester.pumpWidget(BabyMelodiesApp(controller: controller, language: language));
    await tester.pumpAndSettle();
    expect(find.text('Rumori bianchi'), findsOneWidget);

    await tester.ensureVisible(find.text('Italiano'));
    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('White noise'), findsOneWidget);
    expect(language.code, 'en');

    final reopened = AppLanguage();
    await reopened.load();
    expect(reopened.code, 'en');
  });

  test('every language has a name', () {
    expect(AppLanguage.names.keys.toSet(), {
      for (final locale in AppLocalizations.supportedLocales) locale.languageCode,
    });
  });

  testWidgets('unsupported languages get English', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ja')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final controller = SleepController(FakeMelodyPlayer());
    addTearDown(controller.dispose);
    await tester.pumpWidget(BabyMelodiesApp(controller: controller, language: AppLanguage()));
    await tester.pumpAndSettle();
    expect(find.text('White noise'), findsOneWidget);
  });
}
