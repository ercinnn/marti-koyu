import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'browser.dart';

/// package:web omits `lock` because not every browser supports it.
extension type _LockableOrientation(JSObject _) implements JSObject {
  external JSPromise<JSAny?> lock(String orientation);
}

class PlatformBrowser implements Browser {
  @override
  Future<void> enterLandscapeFullscreen() async {
    try {
      if (web.document.fullscreenElement == null) {
        await web.document.documentElement!
            .requestFullscreen(web.FullscreenOptions(navigationUI: 'hide'))
            .toDart;
      }
      // Chrome only allows the lock while the page is fullscreen.
      await _LockableOrientation(web.window.screen.orientation)
          .lock('landscape')
          .toDart;
    } catch (error) {
      debugPrint('Fullscreen or landscape lock unavailable: $error');
    }
  }

  @override
  void downloadText(String fileName, String text) {
    final url = web.URL.createObjectURL(
      web.Blob([text.toJS].toJS, web.BlobPropertyBag(type: 'application/json')),
    );
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName;
    web.document.body!.append(link);
    link
      ..click()
      ..remove();
    // The browser may still be reading it right after the click.
    Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  }

  @override
  Future<String?> pickTextFile() async {
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = '.json,application/json';
    final closed = Completer<void>();
    void close(web.Event _) {
      if (!closed.isCompleted) closed.complete();
    }

    input
      ..addEventListener('change', close.toJS)
      ..addEventListener('cancel', close.toJS)
      ..click();
    await closed.future;
    final file = input.files?.item(0);
    if (file == null) return null;
    if (file.size > 1000000) throw const FormatException('File too large');
    return (await file.text().toDart).toDart;
  }
}
