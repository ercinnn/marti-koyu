import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/character_art.dart';
import '../game/difficulty.dart';
import '../game/level.dart';
import '../game/level_run.dart';
import '../game/tayfa_game.dart';
import '../theme.dart';
import 'level_end.dart';
import 'shell_counter.dart';
import 'touch_controls.dart';
import 'ui.dart';

/// One attempt at a level, with the buttons and Yumak's help on top.
class PlayView extends StatefulWidget {
  const PlayView({
    required this.level,
    required this.art,
    required this.difficulty,
    required this.playerName,
    required this.onFinished,
    required this.onSwitchToEasy,
    required this.onRestart,
    super.key,
  });

  final Level level;
  final CharacterArt art;
  final Difficulty difficulty;
  final String playerName;
  final ValueChanged<LevelResult> onFinished;
  final VoidCallback onSwitchToEasy;
  final VoidCallback onRestart;

  @override
  State<PlayView> createState() => _PlayViewState();
}

class _PlayViewState extends State<PlayView> {
  // Add ?fps=1 to the address to measure speed on the tablet.
  late final _game = TayfaGame(
    widget.level,
    widget.art,
    showFps: Uri.base.queryParameters.containsKey('fps'),
  );

  Timer? _hintTimer;
  bool _offerEasy = false;
  bool _offeredEasy = false;
  bool _portrait = false;

  @override
  void initState() {
    super.initState();
    _game.finished.addListener(_onFinished);
    _game.fallsHere.addListener(_onFall);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _portrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    _updatePause();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  void _updatePause() {
    final paused = _portrait || _offerEasy;
    if (paused) _game.input.clear();
    _game.paused = paused;
  }

  void _onFinished() {
    if (!_game.finished.value) return;
    widget.onFinished(_game.run.result);
    setState(() {});
  }

  void _onFall() {
    final falls = _game.fallsHere.value;
    if (falls == Difficulty.offerEasyAfterFalls &&
        widget.difficulty != Difficulty.easy &&
        !_offeredEasy) {
      setState(() => _offerEasy = _offeredEasy = true);
      _updatePause();
    } else if (falls == widget.difficulty.hintAfterFalls) {
      _showHint();
    }
  }

  void _showHint() {
    _hintTimer?.cancel();
    setState(() {
      _hintTimer = Timer(const Duration(seconds: 6), () {
        setState(() => _hintTimer = null);
      });
    });
  }

  void _keepDifficulty() {
    setState(() => _offerEasy = false);
    _updatePause();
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
          Positioned(
            left: 16,
            top: 16,
            child: Row(
              children: [
                RoundIconButton(
                  icon: Icons.map_rounded,
                  label: 'Harita',
                  onPressed: () => Navigator.of(context).pop(),
                ),
                RoundIconButton(
                  icon: Icons.pets_rounded,
                  label: "Yumak'a sor",
                  onPressed: _showHint,
                ),
              ],
            ),
          ),
          Positioned(
            right: 24,
            top: 24,
            child: ValueListenableBuilder(
              valueListenable: _game.shellCount,
              builder: (context, count, _) =>
                  ShellCounter(count: count, total: widget.level.shells.length),
            ),
          ),
          if (_hintTimer != null)
            Positioned(
              left: 0,
              right: 0,
              top: 100,
              child: IgnorePointer(
                child: Center(
                  child: _HintBubble(
                    'Hadi, ${widget.playerName}! ${widget.level.hint}',
                  ),
                ),
              ),
            ),
          if (_offerEasy)
            Positioned.fill(
              child: PanelOverlay(
                children: [
                  const Icon(Icons.pets_rounded, size: 72, color: deepBlue),
                  const SizedBox(height: 8),
                  const Text('Burası biraz zor, değil mi?', style: titleStyle),
                  const Text(
                    "Bölüme Kolay'da baştan başlayalım mı?",
                    style: bodyStyle,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BigButton(
                        "Kolay'ı dene",
                        primary: false,
                        onPressed: widget.onSwitchToEasy,
                      ),
                      const SizedBox(width: 24),
                      BigButton('Böyle devam', onPressed: _keepDifficulty),
                    ],
                  ),
                ],
              ),
            ),
          if (_game.finished.value)
            Positioned.fill(
              child: LevelEnd(
                levelName: widget.level.name,
                result: _game.run.result,
                onRestart: widget.onRestart,
              ),
            ),
        ],
      ),
    );
  }
}

class _HintBubble extends StatelessWidget {
  const _HintBubble(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: deepBlue, width: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.pets_rounded, size: 36, color: deepBlue),
          const SizedBox(width: 12),
          Flexible(child: Text(text, style: bodyStyle)),
        ],
      ),
    );
  }
}
