/// Lets web/pwa.js move to a new version while the app is idle; does nothing on
/// the other platforms, where the store takes care of updates.
library;

export 'background_update_stub.dart' if (dart.library.js_interop) 'background_update_web.dart';
