import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/difficulty.dart';
import '../state/level_provider.dart';
import '../state/progress_provider.dart';
import '../theme.dart';
import 'play_view.dart';
import 'ui.dart';

/// Loads a level in the chosen difficulty, plays it and saves the result.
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
    final id = widget.levelId;
    final difficulty = ref.watch(progressProvider.select((p) => p.difficulty));
    final stage = ref.watch(stageProvider((id: id, difficulty: difficulty)));
    final progress = ref.read(progressProvider.notifier);
    return Scaffold(
      backgroundColor: babyBlue,
      body: switch (stage) {
        AsyncData(:final value) => PlayView(
          // A new key starts the level from the beginning.
          key: ValueKey((difficulty, _attempt)),
          level: value.level,
          art: value.art,
          difficulty: difficulty,
          playerName: ref.read(progressProvider).playerName,
          onFinished: (result) =>
              progress.completeLevel(id, difficulty, result),
          onSwitchToEasy: () => progress.setDifficulty(Difficulty.easy),
          onRestart: () => setState(() => _attempt++),
        ),
        AsyncError() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Bölüm açılamadı.', style: titleStyle),
              const SizedBox(height: 24),
              BigButton('Harita', onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
        _ => const Center(child: CircularProgressIndicator(color: deepBlue)),
      },
    );
  }
}
