import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:marti_koyu/game/physics.dart';
import 'package:marti_koyu/game/player_body.dart';
import 'package:marti_koyu/game/test_course.dart';

const floorTop = 704.0;
const standingY = floorTop - Physics.playerHeight;
const frame = 1 / 60;

PlayerBody bodyOn(List<Rect> solids, {double x = 100}) {
  final body = PlayerBody(
    solids: solids,
    levelWidth: 5000,
    spawn: Offset(x, standingY),
  );
  body.update(frame, 0);
  expect(body.grounded, isTrue);
  return body;
}

void run(PlayerBody body, double seconds, int direction, {double dt = 0.01}) {
  for (var i = 0; i < (seconds / dt).round(); i++) {
    body.update(dt, direction);
  }
}

void main() {
  const floor = Rect.fromLTRB(0, floorTop, 5000, 768);

  for (final fps in [30, 60, 144]) {
    test('jump is 178 high and 231 long at $fps fps', () {
      final body = bodyOn([floor]);
      final startX = body.x;
      body.pressJump();
      var top = body.y;
      do {
        body.update(1 / fps, 1);
        top = min(top, body.y);
      } while (!body.grounded);
      // The highest frame can miss the exact peak at low frame rates.
      expect(standingY - top, inInclusiveRange(176, 178));
      expect(body.x - startX, closeTo(231, Physics.walkSpeed / fps + 1));
    });
  }

  test('walks at 260 units per second and stops at once', () {
    final body = bodyOn([floor]);
    run(body, 1, 1);
    expect(body.x, closeTo(360, 0.01));
    run(body, 0.5, 0);
    expect(body.x, closeTo(360, 0.01));
  });

  group('jump tolerance', () {
    const ledge = Rect.fromLTRB(0, floorTop, 300, 768);

    PlayerBody walkedOff(double seconds) {
      final body = bodyOn([ledge], x: 299);
      run(body, seconds, 1);
      expect(body.grounded, isFalse);
      body.pressJump();
      body.update(0.01, 1);
      return body;
    }

    test('works 0.08 s after leaving the edge', () {
      expect(walkedOff(0.08).velocityY, lessThan(0));
    });

    test('does not work 0.13 s after leaving the edge', () {
      expect(walkedOff(0.13).velocityY, greaterThan(0));
    });

    test('remembers a press shortly before landing, not an early one', () {
      for (final (wait, jumpsAgain) in [(0.82, true), (0.7, false)]) {
        // A full jump lasts 0.89 s.
        final body = bodyOn([floor])..pressJump();
        run(body, wait, 0);
        body.pressJump();
        run(body, 0.95 - wait, 0);
        expect(body.y < standingY - 1, jumpsAgain, reason: 'press at $wait');
      }
    });

    test('there is no double jump', () {
      final body = bodyOn([floor])..pressJump();
      run(body, 0.05, 0);
      final speed = body.velocityY;
      body.pressJump();
      run(body, 0.05, 0);
      expect(body.velocityY, greaterThan(speed));
    });
  });

  test('walls stop, ceilings push down, level ends hold', () {
    final wall = bodyOn([floor, const Rect.fromLTRB(300, 576, 364, floorTop)]);
    run(wall, 2, 1);
    expect(wall.x, 300 - Physics.playerWidth);

    final ceiling = bodyOn([floor, const Rect.fromLTRB(0, 512, 400, 576)]);
    ceiling.pressJump();
    run(ceiling, 0.3, 0);
    expect(ceiling.y, greaterThanOrEqualTo(576));
    expect(ceiling.velocityY, greaterThan(0));

    final end = bodyOn([floor]);
    run(end, 2, -1);
    expect(end.x, 0);
  });

  test('a long stall does not drop the player through the floor', () {
    final body = bodyOn([floor])..update(5, 0);
    expect(body.y, standingY);
  });

  test('the whole test course can be crossed without falling', () {
    final body = PlayerBody(
      solids: TestCourse.solids,
      levelWidth: TestCourse.width,
      spawn: TestCourse.spawn,
    );
    bool solidAt(double x, double y) =>
        TestCourse.solids.any((r) => r.contains(Offset(x, y)));

    for (var t = 0.0; t < 40 && body.x < 62 * Physics.tile; t += frame) {
      final front = body.x + Physics.playerWidth + 6;
      final feet = body.y + Physics.playerHeight;
      final blocked = solidAt(front, feet - 2);
      final edge = !solidAt(front, feet + 2);
      if (body.grounded && (blocked || edge)) body.pressJump();
      body.update(frame, 1);
      expect(body.y, lessThan(Physics.levelHeight), reason: 'x=${body.x}');
    }
    expect(body.x, greaterThanOrEqualTo(62 * Physics.tile));
  });
}
