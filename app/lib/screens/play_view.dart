import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/level.dart';
import '../game/tayfa_game.dart';
import 'home_button.dart';
import 'level_end.dart';
import 'shell_counter.dart';
import 'touch_controls.dart';

/// One attempt at a level, with the buttons on top.
class PlayView extends StatefulWidget {
  const PlayView({required this.level, required this.onRestart, super.key});

  final Level level;
  final VoidCallback onRestart;

  @override
  State<PlayView> createState() => _PlayViewState();
}

class _PlayViewState extends State<PlayView> {
  // Add ?fps=1 to the address to measure speed on the tablet.
  late final _game = TayfaGame(
    widget.level,
    showFps: Uri.base.queryParameters.containsKey('fps'),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    if (portrait) _game.input.clear();
    _game.paused = portrait;
  }

  /// Keyboard is only for trying the game on a computer.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.space ||
            event.logicalKey == LogicalKeyboardKey.arrowUp)) {
      _game.input.pressJump();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.arrowRight) {
      final keys = HardwareKeyboard.instance;
      _game.input.keyDirection =
          (keys.isLogicalKeyPressed(LogicalKeyboardKey.arrowRight) ? 1 : 0) -
          (keys.isLogicalKeyPressed(LogicalKeyboardKey.arrowLeft) ? 1 : 0);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.level.shells.length;
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Stack(
        children: [
          GameWidget(game: _game, autofocus: false),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: TouchControls(input: _game.input),
          ),
          const HomeButton(),
          Positioned(
            right: 24,
            top: 24,
            child: ValueListenableBuilder(
              valueListenable: _game.shellCount,
              builder: (context, count, _) =>
                  ShellCounter(count: count, total: total),
            ),
          ),
          Positioned.fill(
            child: ValueListenableBuilder(
              valueListenable: _game.finished,
              builder: (context, finished, _) => finished
                  ? LevelEnd(
                      levelName: widget.level.name,
                      shells: _game.shellCount.value,
                      totalShells: total,
                      onRestart: widget.onRestart,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
