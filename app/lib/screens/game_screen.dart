import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/tayfa_game.dart';
import '../theme.dart';
import 'touch_controls.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // Add ?fps=1 to the address to measure speed on the tablet.
  final _game = TayfaGame(showFps: Uri.base.queryParameters.containsKey('fps'));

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
    return Scaffold(
      backgroundColor: babyBlue,
      body: Focus(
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
            Positioned(
              left: 16,
              top: 16,
              child: IconButton(
                tooltip: 'Ana ekran',
                iconSize: 48,
                constraints: const BoxConstraints(minWidth: 72, minHeight: 72),
                color: deepBlue,
                icon: const Icon(Icons.home_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
