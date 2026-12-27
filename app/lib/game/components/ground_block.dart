import 'dart:ui';

import 'package:flame/components.dart';

import '../physics.dart';

/// Placeholder ground: a sand box with a grass strip and tile lines.
class GroundBlock extends PositionComponent {
  GroundBlock(Rect rect)
    : super(
        position: Vector2(rect.left, rect.top),
        size: Vector2(rect.width, rect.height),
      );

  static final _sand = Paint()..color = const Color(0xFFE8C98F);
  static final _grass = Paint()..color = const Color(0xFF5FAE6E);
  static final _line = Paint()
    ..color = const Color(0x33805A20)
    ..strokeWidth = 2;

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), _sand);
    for (var x = Physics.tile; x < size.x; x += Physics.tile) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), _line);
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, 12), _grass);
  }
}
