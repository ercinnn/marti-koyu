import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';

enum PlayerAction { idle, run, jump, fall, happy }

typedef ActionFrames = ({int row, int count, double fps, bool loop});

/// A character's sprite sheet, made by tools/build_sprites.py.
class CharacterArt {
  const CharacterArt({
    required this.image,
    required this.frame,
    required this.ground,
    required this.actions,
  });

  factory CharacterArt.fromJson(Image image, Map<String, dynamic> json) {
    final animations = json['animations'] as Map<String, dynamic>;
    return CharacterArt(
      image: image,
      frame: (json['frame'] as num).toDouble(),
      ground: (json['ground'] as num).toDouble(),
      actions: {
        for (final action in PlayerAction.values)
          action: _frames(animations[action.name] as Map<String, dynamic>),
      },
    );
  }

  static ActionFrames _frames(Map<String, dynamic> json) => (
    row: json['row'] as int,
    count: json['count'] as int,
    fps: (json['fps'] as num).toDouble(),
    loop: json['loop'] as bool,
  );

  final Image image;

  /// Side of one square frame in the sheet.
  final double frame;

  /// Where the soles are in a frame, from its top.
  final double ground;
  final Map<PlayerAction, ActionFrames> actions;

  /// The part of the sheet to show [seconds] after [action] began.
  Rect frameAt(PlayerAction action, double seconds) {
    final (:row, :count, :fps, :loop) = actions[action]!;
    final step = (seconds * fps).floor();
    final column = loop ? step % count : step.clamp(0, count - 1);
    return Rect.fromLTWH(column * frame, row * frame, frame, frame);
  }
}

Future<CharacterArt> loadCharacterArt(String name) async {
  final text = await rootBundle.loadString('assets/images/$name.json');
  final data = await rootBundle.load('assets/images/$name.webp');
  final codec = await instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return CharacterArt.fromJson(image, jsonDecode(text) as Map<String, dynamic>);
}
