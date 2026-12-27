import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/level_provider.dart';
import '../theme.dart';
import 'home_button.dart';
import 'play_view.dart';

/// Loads a level, then plays it.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({required this.levelId, super.key});

  final String levelId;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final level = ref.watch(levelProvider(widget.levelId));
    return Scaffold(
      backgroundColor: babyBlue,
      body: switch (level) {
        AsyncData(:final value) => PlayView(
          // A new key starts the level from the beginning.
          key: ValueKey(_attempt),
          level: value,
          onRestart: () => setState(() => _attempt++),
        ),
        AsyncError() => const Stack(
          children: [
            Center(
              child: Text(
                'Bölüm açılamadı.',
                style: TextStyle(fontSize: 36, color: deepBlue),
              ),
            ),
            HomeButton(),
          ],
        ),
        _ => const Center(child: CircularProgressIndicator(color: deepBlue)),
      },
    );
  }
}
