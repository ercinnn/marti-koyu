import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../theme.dart';
import 'character_art.dart';
import 'components/ground_block.dart';
import 'components/level_items.dart';
import 'components/player.dart';
import 'level.dart';
import 'level_run.dart';
import 'physics.dart';
import 'player_body.dart';
import 'player_input.dart';

class TayfaGame extends FlameGame {
  TayfaGame(Level level, this.art, {this.showFps = false})
    : run = LevelRun(level);

  final LevelRun run;
  final CharacterArt art;
  final bool showFps;
  final input = PlayerInput();

  /// For the Flutter widgets on top of the game.
  final shellCount = ValueNotifier(0);
  final finished = ValueNotifier(false);
  final fallsHere = ValueNotifier(0);

  PlayerBody get body => run.body;
  Level get level => run.level;

  /// Extra view past both level ends, so the player is never drawn
  /// underneath the touch buttons.
  static const _margin = 4 * Physics.tile;

  @override
  Color backgroundColor() => babyBlue;

  @override
  Future<void> onLoad() async {
    final wall = Paint()..color = const Color(0xFF6FB3D6);
    // Wide enough to fill the view beyond the level on any screen.
    const wallSize = 40 * Physics.tile;
    world.addAll([
      for (final x in [-wallSize, level.width])
        RectangleComponent(
          position: Vector2(x, 0),
          size: Vector2(wallSize, Physics.levelHeight),
          paint: wall,
        ),
      for (final solid in level.solids) GroundBlock(solid, level.solids),
      for (var i = 0; i < level.hazards.length; i++) HazardItem(run, i),
      for (var i = 0; i < level.checkpoints.length; i++) CheckpointItem(run, i),
      FinishItem(run),
      for (var i = 0; i < level.shells.length; i++) ShellItem(run, i),
      Player(run, art),
    ]);
    if (showFps) {
      camera.viewport.add(FpsTextComponent(position: Vector2(240, 24)));
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    camera.viewfinder.zoom = size.y / Physics.levelHeight;
    _moveCamera();
  }

  @override
  void update(double dt) {
    if (input.takeJump()) body.pressJump();
    run.update(dt, input.direction);
    super.update(dt);
    _moveCamera();
    shellCount.value = run.collected.length;
    fallsHere.value = run.fallsHere;
    finished.value = run.finished;
  }

  @override
  void lifecycleStateChange(AppLifecycleState state) {
    super.lifecycleStateChange(state);
    // A finger lifted while the tab is hidden is never reported.
    if (state != AppLifecycleState.resumed) input.clear();
  }

  void _moveCamera() {
    final half = size.x / camera.viewfinder.zoom / 2;
    final min = half - _margin;
    final max = level.width + _margin - half;
    final target = body.x + Physics.playerWidth / 2;
    camera.viewfinder.position = Vector2(
      max < min ? level.width / 2 : target.clamp(min, max),
      Physics.levelHeight / 2,
    );
  }
}
