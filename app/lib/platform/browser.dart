import 'browser_stub.dart' if (dart.library.js_interop) 'browser_web.dart';

/// Browser features the game needs. Tests replace this with a fake.
abstract interface class Browser {
  factory Browser() = PlatformBrowser;

  /// Opens fullscreen, then locks landscape. Must be called from a tap.
  /// Never throws: the game stays playable if the browser refuses.
  Future<void> enterLandscapeFullscreen();

  /// Saves [text] as a file in the tablet's downloads.
  void downloadText(String fileName, String text);

  /// Lets the user choose a file; null if they cancel. Must be called from a
  /// tap. Throws [FormatException] for a file too large to be a backup.
  Future<String?> pickTextFile();
}
