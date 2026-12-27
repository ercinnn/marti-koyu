import 'browser_stub.dart' if (dart.library.js_interop) 'browser_web.dart';

/// Browser features the game needs. Tests replace this with a fake.
abstract interface class Browser {
  factory Browser() = PlatformBrowser;

  /// Opens fullscreen, then locks landscape. Must be called from a tap.
  /// Never throws: the game stays playable if the browser refuses.
  Future<void> enterLandscapeFullscreen();
}
