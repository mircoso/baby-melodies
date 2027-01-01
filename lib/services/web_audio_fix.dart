/// Repairs just_audio on the web; does nothing on the other platforms.
library;

export 'web_audio_fix_stub.dart' if (dart.library.js_interop) 'web_audio_fix_web.dart';
