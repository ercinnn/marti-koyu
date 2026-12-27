import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../theme.dart';
import 'components/ground_block.dart';
import 'components/player.dart';
import 'physics.dart';
import 'player_body.dart';
import 'player_input.dart';
import 'test_course.dart';

class TayfaGame extends FlameGame {
  TayfaGame({this.showFps = false});

  final bool showFps;
  final input = PlayerInput();
  final body = PlayerBody(
    solids: TestCourse.solids,
    levelWidth: TestCourse.width,
    spawn: TestCourse.spawn,
  );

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
      for (final x in const [-wallSize, TestCourse.width])
        RectangleComponent(
          position: Vector2(x, 0),
          size: Vector2(wallSize, Physics.levelHeight),
          paint: wall,
        ),
      for (final solid in TestCourse.solids) GroundBlock(solid),
      Player(body: body, input: input),
    ]);
    if (showFps) {
      camera.viewport.add(FpsTextComponent(position: Vector2(120, 24)));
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
    super.update(dt);
    _moveCamera();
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
    final max = TestCourse.width + _margin - half;
    final target = body.x + Physics.playerWidth / 2;
    camera.viewfinder.position = Vector2(
      max < min ? TestCourse.width / 2 : target.clamp(min, max),
      Physics.levelHeight / 2,
    );
  }
}
