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
}
