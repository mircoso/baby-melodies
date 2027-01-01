import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/sleep_controller.dart';
import 'about_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final SleepController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                        'Ninne nanne in riproduzione continua e casuale, arrangiate per conciliare il '
                        'sonno.'
                        // Browsers decide for themselves what runs behind a locked screen.
                        '${kIsWeb ? '' : ' La musica continua anche con lo schermo bloccato.'}',
                        textAlign: TextAlign.center,
                        style: muted,
                      ),
                      const SizedBox(height: 24),
                      _DurationCard(controller: controller),
                      const SizedBox(height: 24),
                      Semantics(
                        label: 'Tempo rimanente',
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
                        controller.currentTitle,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: controller.playPause,
                        child: Text(controller.playPauseText),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: controller.isStopped ? null : controller.stop,
                        child: const Text('Stop'),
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

class _DurationCard extends StatelessWidget {
  const _DurationCard({required this.controller});

  final SleepController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Durata',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // Locked while music plays, but the chosen duration stays highlighted:
            // a disabled SegmentedButton would grey out the selection too.
            IgnorePointer(
              ignoring: !controller.isStopped,
              child: AnimatedOpacity(
                opacity: controller.isStopped ? 1 : 0.6,
                duration: const Duration(milliseconds: 200),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<SleepDuration>(
                    segments: [
                      for (final duration in SleepController.durations)
                        ButtonSegment(value: duration, label: Text(duration.label)),
                    ],
                    selected: {controller.selectedDuration},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) =>
                        controller.selectedDuration = selection.single,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
