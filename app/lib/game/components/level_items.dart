import 'dart:ui';

import 'package:flame/components.dart';

import '../level_run.dart';

// Placeholder shapes until the drawings arrive in phase 4.

final _outline = Paint()
  ..color = const Color(0xFF17405C)
  ..style = PaintingStyle.stroke
  ..strokeWidth = 3;

abstract class _Item extends PositionComponent {
  _Item(Rect rect, this.run)
    : super(
        position: Vector2(rect.left, rect.top),
        size: Vector2(rect.width, rect.height),
      );

  final LevelRun run;
}

class ShellItem extends _Item {
  ShellItem(LevelRun run, this.index) : super(run.level.shells[index], run);

  final int index;
  static final _paint = Paint()..color = const Color(0xFFFFB3D1);

  @override
  void update(double dt) {
    if (run.collected.contains(index)) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final center = (size / 2).toOffset();
    canvas.drawCircle(center, size.x / 2 - 2, _paint);
    canvas.drawCircle(center, size.x / 2 - 2, _outline);
  }
}

class CheckpointItem extends _Item {
  CheckpointItem(LevelRun run, this.index)
    : super(run.level.checkpoints[index], run);

  final int index;
  static final _waiting = Paint()..color = const Color(0xFFFFFFFF);
  static final _reached = Paint()..color = const Color(0xFFFFC93C);

  @override
  void render(Canvas canvas) {
    final flag = Rect.fromLTWH(14, 4, 40, 26);
    final reached = index <= (run.checkpoint ?? -1);
    canvas.drawLine(const Offset(14, 4), Offset(14, size.y), _outline);
    canvas.drawRect(flag, reached ? _reached : _waiting);
    canvas.drawRect(flag, _outline);
  }
}

/// A small lighthouse, standing one tile taller than its map tile.
class FinishItem extends _Item {
  FinishItem(LevelRun run) : super(run.level.finish, run);

  static final _tower = Paint()..color = const Color(0xFFFFFFFF);
  static final _stripe = Paint()..color = const Color(0xFFE4572E);
  static final _light = Paint()..color = const Color(0xFFFFC93C);

  @override
  void render(Canvas canvas) {
    final tower = Rect.fromLTRB(12, -40, size.x - 12, size.y);
    canvas.drawRect(tower, _tower);
    canvas.drawRect(Rect.fromLTRB(12, -8, size.x - 12, 16), _stripe);
    canvas.drawRect(tower, _outline);
    canvas.drawCircle(Offset(size.x / 2, -52), 14, _light);
    canvas.drawCircle(Offset(size.x / 2, -52), 14, _outline);
  }
}

class HazardItem extends _Item {
  HazardItem(LevelRun run, int index) : super(run.level.hazards[index], run);

  static final _paint = Paint()..color = const Color(0xFF7A4FA3);

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), _paint);
    canvas.drawRect(size.toRect(), _outline);
  }
}
