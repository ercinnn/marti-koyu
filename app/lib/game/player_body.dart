import 'dart:math';
import 'dart:ui';

import 'physics.dart';

/// Player movement and collision, independent of Flame so it can be tested.
class PlayerBody {
  PlayerBody({
    required this.solids,
    required this.levelWidth,
    required this.spawn,
  }) {
    respawn();
  }

  final List<Rect> solids;
  final double levelWidth;

  /// Top-left corner of the player after [respawn].
  Offset spawn;

  double x = 0;
  double y = 0;
  double velocityY = 0;
  bool grounded = false;
  bool facingRight = true;
  bool walking = false;

  double _coyote = 0;
  double _buffer = 0;

  void respawn() {
    x = spawn.dx;
    y = spawn.dy;
    velocityY = 0;
    grounded = false;
    _coyote = 0;
    _buffer = 0;
  }

  void pressJump() => _buffer = Physics.jumpBuffer;

  /// [direction] is -1 (left), 0 or 1 (right).
  void update(double dt, int direction) {
    if (dt <= 0) return;
    walking = direction != 0;
    final frame = min(dt, Physics.maxFrame);
    final steps = (frame / Physics.maxStep).ceil();
    for (var i = 0; i < steps; i++) {
      _step(frame / steps, direction);
    }
  }

  void _step(double dt, int direction) {
    if (_buffer > 0 && (grounded || _coyote > 0)) {
      velocityY = -Physics.jumpSpeed;
      grounded = false;
      _coyote = 0;
      _buffer = 0;
    }
    _buffer = max(0, _buffer - dt);

    if (direction != 0) facingRight = direction > 0;
    x += direction * Physics.walkSpeed * dt;
    for (final solid in solids) {
      if (!_overlaps(solid)) continue;
      x = direction > 0 ? solid.left - Physics.playerWidth : solid.right;
    }
    x = x.clamp(0, levelWidth - Physics.playerWidth);

    // Exact for constant gravity, so jump height does not depend on frame rate.
    final dy = velocityY * dt + 0.5 * Physics.gravity * dt * dt;
    y += dy;
    velocityY = min(velocityY + Physics.gravity * dt, Physics.maxFallSpeed);
    grounded = false;
    for (final solid in solids) {
      if (!_overlaps(solid)) continue;
      if (dy > 0) {
        y = solid.top - Physics.playerHeight;
        grounded = true;
      } else {
        y = solid.bottom;
      }
      velocityY = 0;
    }
    _coyote = grounded ? Physics.coyoteTime : max(0, _coyote - dt);
  }

  bool _overlaps(Rect r) {
    const epsilon = 1e-6;
    return x + Physics.playerWidth > r.left + epsilon &&
        x < r.right - epsilon &&
        y + Physics.playerHeight > r.top + epsilon &&
        y < r.bottom - epsilon;
  }
}
