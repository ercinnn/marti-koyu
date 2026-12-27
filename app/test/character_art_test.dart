import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:marti_koyu/game/character_art.dart';

void main() {
  // The real files, so a changed sheet and the game cannot drift apart.
  testWidgets("Gülce's sheet loads and has every frame", (tester) async {
    final art = (await tester.runAsync(() => loadCharacterArt('gulce')))!;
    expect(art.actions.keys, PlayerAction.values);
    final sheet =
        Offset.zero &
        Size(art.image.width.toDouble(), art.image.height.toDouble());
    for (final MapEntry(key: action, value: frames) in art.actions.entries) {
      for (var i = 0; i < frames.count; i++) {
        final rect = art.frameAt(action, (i + 0.5) / frames.fps);
        expect(rect.left, i * art.frame);
        expect(sheet.contains(rect.bottomRight - const Offset(1, 1)), isTrue);
      }
    }
    // Running starts over, a jump holds its last frame.
    expect(art.frameAt(PlayerAction.run, 8.5 / 14).left, 0);
    expect(art.frameAt(PlayerAction.jump, 9).left, art.frame);
  });
}
