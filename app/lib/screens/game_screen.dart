import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/tayfa_game.dart';
import '../theme.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _game = TayfaGame();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game.paused = MediaQuery.orientationOf(context) == Orientation.portrait;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: babyBlue,
      body: Stack(
        children: [
          GameWidget(game: _game),
          const Center(
            child: Text(
              'Macera yakında burada!',
              style: TextStyle(fontSize: 36, color: deepBlue),
            ),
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
    );
  }
}
