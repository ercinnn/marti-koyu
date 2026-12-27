import 'dart:ui';

import 'package:flame/components.dart';

import '../physics.dart';

/// Placeholder ground: a sand box with tile lines, and grass on every tile
/// that has nothing solid above it.
class GroundBlock extends PositionComponent {
  GroundBlock(Rect rect, List<Rect> solids)
    : super(
        position: Vector2(rect.left, rect.top),
        size: Vector2(rect.width, rect.height),
      ) {
    for (var x = 0.0; x < rect.width; x += Physics.tile) {
      final above = rect.topLeft + Offset(x + Physics.tile / 2, -1);
      if (!solids.any((solid) => solid.contains(above))) _grassAt.add(x);
    }
  }

  final _grassAt = <double>[];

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
    for (final x in _grassAt) {
      canvas.drawRect(Rect.fromLTWH(x, 0, Physics.tile, 12), _grass);
    }
  }
}
