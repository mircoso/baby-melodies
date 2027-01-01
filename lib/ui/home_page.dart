import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/sleep_controller.dart';
import '../l10n/app_localizations.dart';
import '../services/app_language.dart';
import 'about_button.dart';
import 'language_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller, required this.language});

  final SleepController controller;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final muted = theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    // Without an AppBar the status bar icons do not follow the theme by themselves.
    final overlayStyle = theme.brightness == Brightness.dark
        ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
        : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Baby Melodies',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        // Browsers decide for themselves what runs behind a locked screen.
                        kIsWeb
                            ? l10n.description
                            : '${l10n.description} ${l10n.descriptionBackground}',
                        textAlign: TextAlign.center,
                        style: muted,
                      ),
                      const SizedBox(height: 24),
                      _OptionsCard(controller: controller),
                      const SizedBox(height: 24),
                      Semantics(
                        label: l10n.timeLeft,
                        child: Text(
                          controller.remainingText,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.current?.titleIn(languageCode) ?? '',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: controller.playPause,
                        child: Text(switch (controller.status) {
                          PlaybackStatus.playing => l10n.pause,
                          PlaybackStatus.paused => l10n.resume,
                          PlaybackStatus.stopped => l10n.play,
                        }),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: controller.isStopped ? null : controller.stop,
                        child: Text(l10n.stop),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        children: [
                          // Only on the web: the stores restrict donations
                          // collected outside their own payments.
                          if (kIsWeb) const DonateButton(),
                          const AboutButton(),
                        ],
                      ),
                      Center(child: LanguageButton(language: language)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionsCard extends StatelessWidget {
  const _OptionsCard({required this.controller});

  final SleepController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    // Locked while playing, but the choices stay highlighted: a disabled
    // SegmentedButton would grey out the selection too.
    return Card(
      child: IgnorePointer(
        ignoring: !controller.isStopped,
        child: AnimatedOpacity(
          opacity: controller.isStopped ? 1 : 0.6,
          duration: const Duration(milliseconds: 200),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Choice<Sound>(
                  title: l10n.listenTo,
                  options: {Sound.music: l10n.music, Sound.noise: l10n.noise},
                  selected: controller.sound,
                  onSelected: (sound) => controller.sound = sound,
                ),
                if (controller.sound == Sound.noise) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l10n.addNoises),
                      for (final noise in controller.optionalNoises)
                        FilterChip(
                          label: Text(noise.titleIn(languageCode)),
                          selected: controller.isAdded(noise),
                          // Same look as the buttons above, and no check mark that moves the row.
                          showCheckmark: false,
                          shape: const StadiumBorder(),
                          side: BorderSide(color: Theme.of(context).colorScheme.outline),
                          onSelected: (added) => controller.setAdded(noise, added),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                _Choice<Duration>(
                  title: l10n.duration,
                  options: {
                    for (final duration in SleepController.durations)
                      duration: l10n.hours(duration.inHours),
                  },
                  selected: controller.selectedDuration,
                  onSelected: (duration) => controller.selectedDuration = duration,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      SegmentedButton<T>(
        segments: [
          for (final MapEntry(:key, :value) in options.entries)
            ButtonSegment(
              value: key,
              label: Text(value, textAlign: TextAlign.center),
            ),
        ],
        selected: {selected},
        showSelectedIcon: false,
        onSelectionChanged: (selection) => onSelected(selection.single),
      ),
    ],
  );
}
