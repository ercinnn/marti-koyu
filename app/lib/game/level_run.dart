import 'dart:math';
import 'dart:ui';

import 'character_art.dart';
import 'level.dart';
import 'physics.dart';
import 'player_body.dart';

/// What a finished attempt earned.
class LevelResult {
  const LevelResult({
    required this.allShells,
    required this.noFalls,
    required this.timeMs,
  });

  final bool allShells;
  final bool noFalls;
  final int timeMs;

  /// Finished, all shells, no falls.
  List<bool> get stars => [true, allShells, noFalls];
}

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

  int falls = 0;

  /// Falls since the last new checkpoint.
  int fallsHere = 0;
  double _seconds = 0;

  LevelResult get result => LevelResult(
    allShells: collected.length == level.shells.length,
    noFalls: falls == 0,
    timeMs: max(1, (_seconds * 1000).round()),
  );

  PlayerAction get action {
    if (finished) return PlayerAction.happy;
    if (!body.grounded) {
      return body.velocityY < 0 ? PlayerAction.jump : PlayerAction.fall;
    }
    return body.walking ? PlayerAction.run : PlayerAction.idle;
  }

  void update(double dt, int direction) {
    if (finished) {
      // She may have jumped over the finish and still has to land.
      if (!body.grounded) body.update(dt, 0);
      return;
    }
    _seconds += min(dt, Physics.maxFrame);
    body.update(dt, direction);
    final player = Rect.fromLTWH(
      body.x,
      body.y,
      Physics.playerWidth,
      Physics.playerHeight,
    );
    if (player.top > Physics.levelHeight + 2 * Physics.tile ||
        level.hazards.any(player.overlaps)) {
      falls++;
      fallsHere++;
      body.respawn();
      return;
    }
    for (final (i, shell) in level.shells.indexed) {
      if (player.overlaps(shell)) collected.add(i);
    }
    for (final (i, flag) in level.checkpoints.indexed) {
      if ((checkpoint == null || i > checkpoint!) && _passes(player, flag)) {
        checkpoint = i;
        fallsHere = 0;
        body.spawn = Level.standingIn(flag);
      }
    }
    finished = _passes(player, level.finish);
  }

  /// Flags also count when jumped over.
  static bool _passes(Rect player, Rect flag) =>
      player.overlaps(Rect.fromLTRB(flag.left, -1e4, flag.right, flag.bottom));
}
