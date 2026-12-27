import 'dart:ui';

import 'package:flame/components.dart';

import '../physics.dart';
import '../player_body.dart';

/// Placeholder player: a coloured box with an eye on the side it faces.
class Player extends PositionComponent {
  Player(this.body)
    : super(
        size: Vector2(Physics.playerWidth, Physics.playerHeight),
        position: Vector2(body.x, body.y),
        priority: 1,
      );

  final PlayerBody body;

  static final _box = Paint()..color = const Color(0xFFFF7F50);
  static final _eye = Paint()..color = const Color(0xFF17405C);

  @override
  void update(double dt) => position.setValues(body.x, body.y);

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(10)),
      _box,
    );
    canvas.drawCircle(Offset(body.facingRight ? 32 : 12, 18), 5, _eye);
  }
}
