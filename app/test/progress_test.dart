import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marti_koyu/data/progress.dart';
import 'package:marti_koyu/data/progress_store.dart';
import 'package:marti_koyu/data/worlds.dart';
import 'package:marti_koyu/game/difficulty.dart';
import 'package:marti_koyu/game/level_run.dart';
import 'package:marti_koyu/state/progress_provider.dart';

import 'memory_store.dart';

void main() {
  group('merging stars', () {
    const a = LevelRecord(stars: [true, true, false], bestTimeMs: 9000);
    const b = LevelRecord(
      stars: [true, false, true],
      bestTimeMs: 7000,
      hardDone: true,
    );

    test('keeps every star, the best time and hard, in both orders', () {
      for (final merged in [a.merge(b), b.merge(a)]) {
        expect(merged.stars, [true, true, true]);
        expect(merged.bestTimeMs, 7000);
        expect(merged.hardDone, isTrue);
      }
    });

    test('an empty record changes nothing', () {
      for (final merged in [
        a.merge(const LevelRecord()),
        const LevelRecord().merge(a),
      ]) {
        expect(merged.toJson(), a.toJson());
      }
    });
  });

  test('saving and loading keeps everything', () async {
    final progress = const Progress(
      playerName: 'Ada',
      difficulty: Difficulty.hard,
      music: false,
    ).withRecord('1-1', const LevelRecord(stars: [true, false, true]));
    final loaded = await loadProgress(MemoryStore(progress.encode()));
    expect(loaded.encode(), progress.encode());
  });

  group('broken saves', () {
    test('unreadable text starts fresh and is kept aside', () async {
      for (final text in ['', '{', '[]', 'null', '"x"']) {
        final store = MemoryStore(text);
        final progress = await loadProgress(store);
        expect(progress.encode(), const Progress().encode(), reason: text);
        expect(store.broken, text);
      }
    });

    test('usable parts survive missing or wrong parts', () async {
      for (final text in [
        '{}',
        '{"levels": 3, "settings": [], "player_name": 5}',
        '{"levels": {"x": {}, "1-1": 7}, "settings": {"difficulty": "?"}}',
      ]) {
        final progress = await loadProgress(MemoryStore(text));
        expect(progress.encode(), const Progress().encode(), reason: text);
      }
      final partial = await loadProgress(
        MemoryStore(
          '{"player_name": "Ada", "levels": '
          '{"1-1": {"stars": [true, "x"], "best_time_ms": -4}}}',
        ),
      );
      expect(partial.playerName, 'Ada');
      expect(partial.level('1-1').stars, [true, false, false]);
      expect(partial.level('1-1').bestTimeMs, isNull);
    });

    test('blocked storage does not stop the game', () async {
      final store = MemoryStore()..fails = true;
      expect((await loadProgress(store)).playerName, '');
    });
  });

  group('unlocking', () {
    Progress withStars(Map<String, int> counts) => Progress(
      levels: {
        for (final MapEntry(:key, :value) in counts.entries)
          key: LevelRecord(stars: [value > 0, value > 1, value > 2]),
      },
    );

    test('finishing a level opens only the next one', () {
      bool open(Progress p, String id) => p.isLevelOpen(worlds[0], id);
      expect(open(const Progress(), '1-1'), isTrue);
      expect(open(const Progress(), '1-2'), isFalse);
      expect(open(withStars({'1-1': 1}), '1-2'), isTrue);
      expect(open(withStars({'1-1': 1}), '1-3'), isFalse);
    });

    test('the next world needs 9 stars from the one before', () {
      final eight = withStars({'1-1': 3, '1-2': 3, '1-3': 2});
      final nine = withStars({'1-1': 3, '1-2': 3, '1-3': 3});
      expect(eight.isWorldOpen(worlds[1]), isFalse);
      expect(nine.isWorldOpen(worlds[1]), isTrue);
      expect(nine.isLevelOpen(worlds[1], '2-1'), isTrue);
      expect(nine.isWorldOpen(worlds[2]), isFalse);
    });

    test('the list of available levels matches the files', () {
      final files = Directory('assets/levels')
          .listSync()
          .map((f) => f.uri.pathSegments.last.replaceAll('.json', ''))
          .toSet();
      expect(availableLevels, files);
    });
  });

  group('notifier', () {
    late MemoryStore store;
    late ProviderContainer container;
    ProgressNotifier notifier() => container.read(progressProvider.notifier);
    Progress state() => container.read(progressProvider);

    setUp(() {
      store = MemoryStore();
      container = ProviderContainer(
        overrides: [
          progressStoreProvider.overrideWithValue(store),
          initialProgressProvider.overrideWithValue(const Progress()),
        ],
      );
      addTearDown(container.dispose);
    });

    test('attempts add up and reach the store', () async {
      notifier()
        ..setUp('  Ada ', Difficulty.hard)
        ..completeLevel(
          '1-1',
          Difficulty.hard,
          const LevelResult(allShells: true, noFalls: false, timeMs: 9000),
        )
        ..completeLevel(
          '1-1',
          Difficulty.easy,
          const LevelResult(allShells: false, noFalls: true, timeMs: 12000),
        );
      await pumpEventQueue();
      final saved = await loadProgress(store);
      expect(saved.playerName, 'Ada');
      expect(saved.level('1-1').stars, [true, true, true]);
      expect(saved.level('1-1').bestTimeMs, 9000);
      expect(saved.level('1-1').hardDone, isTrue);
    });

    test('a failed write does not lose later ones', () async {
      store.fails = true;
      notifier().setDifficulty(Difficulty.easy);
      await pumpEventQueue();
      store.fails = false;
      notifier().setDifficulty(Difficulty.hard);
      await pumpEventQueue();
      expect((await loadProgress(store)).difficulty, Difficulty.hard);
    });

    test('restoring adds stars and never removes them', () {
      notifier().completeLevel(
        '1-1',
        Difficulty.medium,
        const LevelResult(allShells: true, noFalls: false, timeMs: 5000),
      );
      final backup = const Progress(playerName: 'Ada')
          .withRecord('1-1', const LevelRecord(stars: [true, false, true]))
          .withRecord('1-2', const LevelRecord(stars: [true, false, false]));
      notifier().restore(backup.encode());
      expect(state().playerName, 'Ada');
      expect(state().level('1-1').stars, [true, true, true]);
      expect(state().level('1-1').bestTimeMs, 5000);
      expect(state().level('1-2').finished, isTrue);
    });

    test('other files are refused and change nothing', () {
      final before = state();
      for (final text in [
        'x',
        '[]',
        '{}',
        '{"schema_version": 2, "levels": {}}',
        jsonEncode({'schema_version': 1}),
      ]) {
        expect(() => notifier().restore(text), throwsFormatException);
      }
      expect(state(), same(before));
    });
  });
}
