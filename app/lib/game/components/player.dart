import 'dart:ui';

import 'package:flame/components.dart';

import '../character_art.dart';
import '../level_run.dart';
import '../physics.dart';

/// Draws the character over the player's collision box.
class Player extends PositionComponent {
  Player(this.run, this.art)
    : super(
        size: Vector2(Physics.playerWidth, Physics.playerHeight),
        position: Vector2(run.body.x, run.body.y),
        priority: 1,
      );

  final LevelRun run;
  final CharacterArt art;

  /// Side of a drawn frame. She is a bit taller than her box, so her hair
  /// may overlap a low platform; her feet and width match it.
  static const drawnSize = 100.0;

  static final _paint = Paint()..filterQuality = FilterQuality.medium;

  PlayerAction _action = PlayerAction.idle;
  double _seconds = 0;

  @override
  void update(double dt) {
    position.setValues(run.body.x, run.body.y);
    final action = run.action;
    _seconds = action == _action ? _seconds + dt : 0;
    _action = action;
  }

  @override
  void render(Canvas canvas) {
    final top = size.y - art.ground / art.frame * drawnSize;
    canvas
      ..save()
      ..translate(size.x / 2, top);
    if (!run.body.facingRight) canvas.scale(-1, 1);
    canvas
      ..drawImageRect(
        art.image,
        art.frameAt(_action, _seconds),
        const Rect.fromLTWH(-drawnSize / 2, 0, drawnSize, drawnSize),
        _paint,
      )
      ..restore();
  }
}
