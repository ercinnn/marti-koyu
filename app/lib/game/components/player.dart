import 'dart:ui';

import 'package:flame/components.dart';

import '../physics.dart';
import '../player_body.dart';
import '../player_input.dart';

/// Placeholder player: a coloured box with an eye on the side it faces.
class Player extends PositionComponent {
  Player({required this.body, required this.input})
    : super(
        size: Vector2(Physics.playerWidth, Physics.playerHeight),
        position: Vector2(body.x, body.y),
        priority: 1,
      );

  final PlayerBody body;
  final PlayerInput input;

  static final _box = Paint()..color = const Color(0xFFFF7F50);
  static final _eye = Paint()..color = const Color(0xFF17405C);

  @override
  void update(double dt) {
    if (input.takeJump()) body.pressJump();
    body.update(dt, input.direction);
    if (body.y > Physics.levelHeight + 2 * Physics.tile) body.respawn();
    position.setValues(body.x, body.y);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(10)),
      _box,
    );
    canvas.drawCircle(Offset(body.facingRight ? 32 : 12, 18), 5, _eye);
  }
}
