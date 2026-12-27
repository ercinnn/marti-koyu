import 'dart:ui';

import 'level.dart';
import 'physics.dart';
import 'player_body.dart';

/// One attempt at a level: movement plus shells, checkpoints and finish.
class LevelRun {
  LevelRun(this.level)
    : body = PlayerBody(
        solids: level.solids,
        levelWidth: level.width,
        spawn: level.start,
      );

  final Level level;
  final PlayerBody body;

  /// Indexes into [Level.shells]. Kept after a fall.
  final collected = <int>{};

  /// Index of the last checkpoint reached.
  int? checkpoint;
  bool finished = false;

  void update(double dt, int direction) {
    if (finished) return;
    body.update(dt, direction);
    final player = Rect.fromLTWH(
      body.x,
      body.y,
      Physics.playerWidth,
      Physics.playerHeight,
    );
    if (player.top > Physics.levelHeight + 2 * Physics.tile ||
        level.hazards.any(player.overlaps)) {
      body.respawn();
      return;
    }
    for (final (i, shell) in level.shells.indexed) {
      if (player.overlaps(shell)) collected.add(i);
    }
    for (final (i, flag) in level.checkpoints.indexed) {
      if ((checkpoint == null || i > checkpoint!) && _passes(player, flag)) {
        checkpoint = i;
        body.spawn = Level.standingIn(flag);
      }
    }
    finished = _passes(player, level.finish);
  }

  /// Flags also count when jumped over.
  static bool _passes(Rect player, Rect flag) =>
      player.overlaps(Rect.fromLTRB(flag.left, -1e4, flag.right, flag.bottom));
}
