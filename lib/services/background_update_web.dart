import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import '../controllers/sleep_controller.dart';

const _key = 'choices';

/// Tells the page when playback starts and stops, and keeps the choices on the
/// screen across the reload that an update needs.
void allowBackgroundUpdates(SleepController controller) {
  _restoreChoices(controller);

  var wasStopped = controller.isStopped;
  controller.addListener(() {
    if (controller.isStopped) {
      _saveChoices(controller);
    }

    if (controller.isStopped != wasStopped) {
      wasStopped = controller.isStopped;
      final detail = (wasStopped ? 'stopped' : 'started').toJS;
      web.window.dispatchEvent(web.CustomEvent('playback', web.CustomEventInit(detail: detail)));
    }
  });
}

// The session storage survives a reload, but not closing the app. It can be
// blocked by the browser: the app must work anyway.
void _restoreChoices(SleepController controller) {
  try {
    final choices = web.window.sessionStorage.getItem(_key)?.split(',');
    if (choices case [final sound, final hours]) {
      controller.sound = Sound.values.byName(sound);
      controller.selectedDuration = SleepController.durations.firstWhere(
        (duration) => '${duration.inHours}' == hours,
      );
    }
  } on Object catch (error) {
    debugPrint('Choices not restored: $error');
  }
}

void _saveChoices(SleepController controller) {
  try {
    final choices = '${controller.sound.name},${controller.selectedDuration.inHours}';
    web.window.sessionStorage.setItem(_key, choices);
  } on Object catch (error) {
    debugPrint('Choices not saved: $error');
  }
}
