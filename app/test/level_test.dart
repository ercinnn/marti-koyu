import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:marti_koyu/game/character_art.dart';
import 'package:marti_koyu/game/difficulty.dart';
import 'package:marti_koyu/game/level.dart';
import 'package:marti_koyu/game/level_run.dart';
import 'package:marti_koyu/game/physics.dart';

const frame = 1 / 60;

/// A 12-row level with only the bottom rows given.
Level levelOf(
  List<String> bottom, [
  Difficulty difficulty = Difficulty.medium,
]) {
  final empty = '.' * bottom.first.length;
  return Level.fromJson({
    'id': 'test',
    'name': 'Test',
    'hint': 'Test',
    'character': 'test',
    'map': [for (var i = bottom.length; i < 12; i++) empty, ...bottom],
  }, difficulty);
}

/// Runs right and jumps at walls and edges, like a careful player.
void crossLevel(LevelRun run) {
  final body = run.body;
  bool solidAt(double x, double y) =>
      run.level.solids.any((r) => r.contains(Offset(x, y)));
  for (var t = 0.0; t < 60 && !run.finished; t += frame) {
    final front = body.x + Physics.playerWidth + 6;
    final feet = body.y + Physics.playerHeight;
    if (body.grounded &&
        (solidAt(front, feet - 2) ||
            !solidAt(front, feet + 2) ||
            run.level.hazards.any(
              (r) => r.contains(Offset(front + 30, feet - 20)),
            ))) {
      body.pressJump();
    }
    run.update(frame, 1);
    expect(run.falls, 0, reason: 'x=${body.x}');
  }
  expect(run.finished, isTrue);
}

void main() {
  group('parsing', () {
    test('turns the map into positions', () {
      final level = levelOf(['.S.o.C.x.F', '####..####']);
      expect(level.width, 640);
      expect(level.solids, const [
        Rect.fromLTRB(0, 704, 256, 768),
        Rect.fromLTRB(384, 704, 640, 768),
      ]);
      expect(level.start, const Offset(74, 644));
      expect(level.shells, [const Rect.fromLTRB(204, 652, 244, 692)]);
      expect(level.checkpoints, [const Rect.fromLTRB(320, 640, 384, 704)]);
      expect(level.hazards, hasLength(1));
      expect(level.finish, const Rect.fromLTRB(576, 640, 640, 704));
    });

    test('k is solid only on easy, z is a hazard only on hard', () {
      const rows = ['.S.o.C.z.F', '####kk####'];
      final [easy, medium, hard] = [
        for (final d in Difficulty.values) levelOf(rows, d),
      ];
      expect(easy.solids, hasLength(1));
      expect(medium.solids, hasLength(2));
      expect(hard.solids, hasLength(2));
      expect(easy.hazards, isEmpty);
      expect(medium.hazards, isEmpty);
      expect(hard.hazards, hasLength(1));
    });

    test('rejects a broken map', () {
      expect(() => levelOf(['.S..', '####']), throwsFormatException);
      expect(() => levelOf(['.S.F', '###']), throwsFormatException);
    });
  });

  group('run', () {
    test('a fall returns to the start, then to the checkpoint', () {
      final level = levelOf(['.S.o.C......F', '######....###']);
      final run = LevelRun(level);
      void fall() {
        while (run.body.x < 400) {
          run.update(frame, 1);
        }
        final x = run.body.x;
        while (run.body.x >= x) {
          run.update(frame, 0);
        }
      }

      fall();
      expect(run.checkpoint, 0);
      expect(run.collected, {0}, reason: 'shells are kept');
      expect(run.body.x, Level.standingIn(level.checkpoints.first).dx);
      expect(run.finished, isFalse);

      final noFlag = LevelRun(levelOf(['.S.........CoF', '###.......####']));
      for (var i = 0; i < 90; i++) {
        noFlag.update(frame, i < 40 ? 1 : 0);
      }
      expect(noFlag.body.x, noFlag.level.start.dx);
    });

    test('touching a hazard counts as a fall', () {
      final run = LevelRun(levelOf(['.S..x..oCF', '##########']));
      var furthest = 0.0;
      for (var i = 0; i < 60; i++) {
        run.update(frame, 1);
        if (run.body.x < furthest) break;
        furthest = run.body.x;
      }
      expect(run.body.x, run.level.start.dx);
    });

    test('the action follows the movement', () {
      final run = LevelRun(levelOf(['.S.oC...F', '#########']));
      final seen = <PlayerAction>[];
      void step(int direction) {
        run.update(frame, direction);
        if (seen.isEmpty || seen.last != run.action) seen.add(run.action);
      }

      step(0);
      step(1);
      run.body.pressJump();
      while (!run.finished) {
        step(1);
      }
      expect(seen, [
        PlayerAction.idle,
        PlayerAction.run,
        PlayerAction.jump,
        PlayerAction.fall,
        PlayerAction.run,
        PlayerAction.happy,
      ]);
    });

    test('she lands after jumping over the finish', () {
      final run = LevelRun(levelOf(['.S.oC.F...', '##########']));
      while (run.body.x < 320) {
        run.update(frame, 1);
      }
      run.body.pressJump();
      while (!run.finished) {
        run.update(frame, 1);
      }
      expect(run.body.grounded, isFalse);
      for (var i = 0; i < 90; i++) {
        run.update(frame, 1);
      }
      expect(run.body.grounded, isTrue);
      expect(run.action, PlayerAction.happy);
    });

    test('nothing moves after the finish', () {
      final run = LevelRun(levelOf(['.S.oCF....', '##########']));
      crossLevel(run);
      final x = run.body.x;
      run.update(1, 1);
      expect(run.body.x, x);
    });
  });

  test('gaps of 1 to 3 tiles and steps of 1 and 2 tiles can be crossed', () {
    crossLevel(
      LevelRun(
        levelOf([
          '...........................##....',
          '.S.o..C................#...##..F.',
          '######.#####..#####...###########',
        ]),
      ),
    );
  });

  final files = Directory('assets/levels').listSync().whereType<File>();
  for (final file in files) {
    test('${file.path} loads on every difficulty', () {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      for (final difficulty in Difficulty.values) {
        expect(Level.fromJson(json, difficulty).shells, isNotEmpty);
      }
    });
  }

  for (final difficulty in Difficulty.values) {
    test('1-1 can be finished on ${difficulty.name}', () {
      final file = File('assets/levels/1-1.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final run = LevelRun(Level.fromJson(json, difficulty));
      crossLevel(run);
      expect(run.checkpoint, 0);
      expect(run.result.stars, [true, false, true]);
      expect(run.result.timeMs, inInclusiveRange(4000, 9000));
    });
  }
}
