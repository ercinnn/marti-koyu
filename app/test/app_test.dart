import 'dart:convert';
import 'dart:io';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marti_koyu/app.dart';
import 'package:marti_koyu/game/difficulty.dart';
import 'package:marti_koyu/game/level.dart';
import 'package:marti_koyu/game/tayfa_game.dart';
import 'package:marti_koyu/platform/browser.dart';
import 'package:marti_koyu/screens/touch_controls.dart';
import 'package:marti_koyu/state/browser_provider.dart';
import 'package:marti_koyu/state/level_provider.dart';

class FakeBrowser implements Browser {
  int calls = 0;

  @override
  Future<void> enterLandscapeFullscreen() async => calls++;
}

void main() {
  late FakeBrowser browser;
  final level = Level.fromJson(
    jsonDecode(File('assets/levels/1-1.json').readAsStringSync())
        as Map<String, dynamic>,
    Difficulty.medium,
  );

  Future<void> start(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    browser = FakeBrowser();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          browserProvider.overrideWithValue(browser),
          levelProvider.overrideWith((ref, id) => level),
        ],
        child: const MartiKoyuApp(),
      ),
    );
  }

  Future<void> tapPlay(WidgetTester tester) async {
    await tester.tap(find.text('Oyna'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  TayfaGame game(WidgetTester tester) => tester
      .widget<GameWidget<TayfaGame>>(find.byType(GameWidget<TayfaGame>))
      .game!;

  for (final size in const [
    Size(1280, 800),
    Size(1340, 800),
    Size(1920, 1200),
    Size(1280, 600),
  ]) {
    testWidgets('home and game fit $size', (tester) async {
      await start(tester, size);
      expect(find.text('Tableti yan çevir'), findsNothing);
      await tapPlay(tester);
      expect(browser.calls, 1);
      expect(game(tester).paused, isFalse);
    });
  }

  testWidgets('upright tablet pauses the same game, landscape resumes it', (
    tester,
  ) async {
    await start(tester, const Size(1280, 800));
    await tapPlay(tester);
    final before = game(tester);

    tester.view.physicalSize = const Size(800, 1280);
    await tester.pump();
    expect(find.text('Tableti yan çevir'), findsOneWidget);
    expect(before.paused, isTrue);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pump();
    expect(find.text('Tableti yan çevir'), findsNothing);
    expect(game(tester), same(before));
    expect(before.paused, isFalse);
  });

  testWidgets('upright tablet blocks the play button', (tester) async {
    await start(tester, const Size(800, 1280));
    await tester.tap(find.text('Oyna'), warnIfMissed: false);
    await tester.pump();
    expect(browser.calls, 0);
  });

  /// Flame loads over a few frames, then the player lands.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('one thumb walks while the other jumps', (tester) async {
    await start(tester, const Size(1280, 800));
    await tapPlay(tester);
    await settle(tester);
    final body = game(tester).body;
    final startX = body.x;
    final startY = body.y;
    expect(body.grounded, isTrue);

    final pad = tester.getRect(find.byType(MovePad));
    final walk = await tester.startGesture(pad.centerRight.translate(-30, 0));
    await settle(tester);
    final jump = await tester.startGesture(
      tester.getCenter(find.byType(JumpButton)),
    );
    await settle(tester);
    expect(body.x, greaterThan(startX + 60));
    expect(body.y, lessThan(startY - 60));
    await jump.up();

    // Sliding to the left arrow turns around without lifting.
    final turnX = body.x;
    await walk.moveTo(pad.centerLeft.translate(30, 0));
    await settle(tester);
    expect(body.x, lessThan(turnX));

    await walk.up();
    final stopX = body.x;
    await settle(tester);
    expect(body.x, stopX);
  });

  testWidgets('turning the tablet releases held buttons', (tester) async {
    await start(tester, const Size(1280, 800));
    await tapPlay(tester);
    final pad = tester.getRect(find.byType(MovePad));
    await tester.startGesture(pad.centerRight.translate(-30, 0));
    expect(game(tester).input.direction, 1);
    tester.view.physicalSize = const Size(800, 1280);
    await tester.pump();
    expect(game(tester).input.direction, 0);
  });

  testWidgets('start position is not hidden by the buttons', (tester) async {
    await start(tester, const Size(1280, 800));
    await tapPlay(tester);
    await settle(tester);
    final left = game(tester).camera
        .localToGlobal(Vector2(game(tester).body.x, 0));
    expect(left.x, greaterThan(tester.getRect(find.byType(MovePad)).right));
  });

  testWidgets('finishing shows the result and restarts cleanly', (
    tester,
  ) async {
    await start(tester, const Size(1280, 600));
    await tapPlay(tester);
    await settle(tester);
    expect(find.text('0 / 3'), findsOneWidget);
    final first = game(tester);
    // Put the player on the last shell, just before the finish.
    first.body
      ..x = level.shells.last.left
      ..y = level.shells.last.top;
    await settle(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('Bölüm bitti!'), findsNothing);

    first.body.x = level.finish.left;
    await settle(tester);
    expect(find.text('Bölüm bitti!'), findsOneWidget);
    expect(find.text('İskelede Sabah'), findsOneWidget);

    await tester.tap(find.text('Tekrar oyna'));
    await settle(tester);
    expect(find.text('Bölüm bitti!'), findsNothing);
    expect(find.text('0 / 3'), findsOneWidget);
    expect(game(tester), isNot(same(first)));
    expect(game(tester).body.x, level.start.dx);
  });
}
