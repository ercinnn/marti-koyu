import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/progress.dart';
import '../data/worlds.dart';
import '../state/browser_provider.dart';
import '../state/progress_provider.dart';
import '../theme.dart';
import 'game_screen.dart';
import 'ui.dart';

/// The first world's levels and the gate to the next one.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final world = worlds.first;

    void play(String id) {
      // Again, in case fullscreen was left in the meantime.
      unawaited(ref.read(browserProvider).enterLandscapeFullscreen());
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => GameScreen(levelId: id)));
    }

    return Scaffold(
      backgroundColor: babyBlue,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                RoundIconButton(
                  icon: Icons.home_rounded,
                  label: 'Ana ekran',
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Merhaba, ${progress.playerName}!',
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle.copyWith(fontSize: 36),
                  ),
                ),
                const StarIcon(earned: true, size: 44),
                Text(
                  '${progress.starsIn(world)} / ${3 * World.levelCount}',
                  style: titleStyle.copyWith(fontSize: 32),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(world.name, style: titleStyle),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          for (final (i, id) in world.levelIds.indexed) ...[
                            if (i > 0) const _Path(),
                            _LevelNode(
                              key: ValueKey('level-$id'),
                              number: i + 1,
                              record: progress.level(id),
                              open: progress.isLevelOpen(world, id),
                              available: availableLevels.contains(id),
                              onPlay: () => play(id),
                            ),
                          ],
                          const _Path(),
                          _WorldGate(
                            world: worlds[1],
                            stars: progress.starsIn(world),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            DifficultyPicker(
              selected: progress.difficulty,
              onChanged: ref.read(progressProvider.notifier).setDifficulty,
            ),
          ],
        ),
      ),
    );
  }
}

class _Path extends StatelessWidget {
  const _Path();

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 10,
    margin: const EdgeInsets.only(bottom: 44),
    color: Colors.white,
  );
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.number,
    required this.record,
    required this.open,
    required this.available,
    required this.onPlay,
    super.key,
  });

  final int number;
  final LevelRecord record;
  final bool open;
  final bool available;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final playable = open && available;
    return Column(
      children: [
        Semantics(
          button: playable,
          label: 'Bölüm $number',
          child: Material(
            color: playable ? Colors.white : const Color(0xFFB9DDEE),
            shape: CircleBorder(
              side: record.hardDone
                  ? const BorderSide(color: gold, width: 10)
                  : const BorderSide(color: deepBlue, width: 4),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: playable ? onPlay : null,
              child: SizedBox.square(
                dimension: 124,
                child: Center(
                  child: open
                      ? Text('$number', style: titleStyle)
                      : const Icon(
                          Icons.lock_rounded,
                          size: 48,
                          color: deepBlue,
                          semanticLabel: 'Kilitli',
                        ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: open && !available
              ? const Center(child: Text('Yakında', style: bodyStyle))
              : Row(
                  children: [
                    for (final star in record.stars)
                      StarIcon(earned: star, size: 38),
                  ],
                ),
        ),
      ],
    );
  }
}

class _WorldGate extends StatelessWidget {
  const _WorldGate({required this.world, required this.stars});

  final World world;
  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 124,
      margin: const EdgeInsets.only(bottom: 44),
      decoration: BoxDecoration(
        color: const Color(0xFFB9DDEE),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: deepBlue, width: 4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(world.name, style: titleStyle.copyWith(fontSize: 30)),
          if (stars >= starsForNextWorld)
            const Text('Yakında', style: bodyStyle)
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const StarIcon(earned: true, size: 32),
                Text('$stars / $starsForNextWorld', style: bodyStyle),
              ],
            ),
        ],
      ),
    );
  }
}
