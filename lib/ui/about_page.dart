import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../l10n/app_localizations.dart';
import 'about_button.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.about), backgroundColor: Colors.transparent),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/icon.png',
                      width: 112,
                      height: 112,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Baby Melodies', style: text.headlineMedium),
                  const SizedBox(height: 8),
                  Text(l10n.version(AppInfo.version), style: text.bodyLarge),
                  const SizedBox(height: 24),
                  Text(l10n.advice, textAlign: TextAlign.justify, style: text.bodyLarge),
                  const SizedBox(height: 24),
                  Text(l10n.thanks, textAlign: TextAlign.center, style: text.titleMedium),
                  const SizedBox(height: 8),
                  const Text(AppInfo.copyright, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(l10n.license, textAlign: TextAlign.justify),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => unawaited(launchUrl(AppInfo.source)),
                        child: Text(l10n.sourceCode),
                      ),
                      TextButton(
                        onPressed: () => showLicensePage(
                          context: context,
                          applicationName: 'Baby Melodies',
                          applicationVersion: AppInfo.version,
                          applicationLegalese: AppInfo.copyright,
                        ),
                        child: Text(l10n.thirdParty),
                      ),
                      TextButton(
                        onPressed: () => unawaited(launchUrl(AppInfo.privacy(languageCode))),
                        child: Text(l10n.privacy),
                      ),
                    ],
                  ),
                  if (kIsWeb) const DonateButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
