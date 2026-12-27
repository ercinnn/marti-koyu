import 'browser.dart';

class PlatformBrowser implements Browser {
  @override
  Future<void> enterLandscapeFullscreen() async {}

  @override
  void downloadText(String fileName, String text) {}

  @override
  Future<String?> pickTextFile() async => null;
}
