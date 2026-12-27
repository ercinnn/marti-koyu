import 'dart:convert';
import 'dart:io';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marti_koyu/app.dart';
import 'package:marti_koyu/data/progress.dart';
import 'package:marti_koyu/game/character_art.dart';
import 'package:marti_koyu/game/difficulty.dart';
import 'package:marti_koyu/game/level.dart';
import 'package:marti_koyu/game/physics.dart';
import 'package:marti_koyu/game/tayfa_game.dart';
import 'package:marti_koyu/platform/browser.dart';
import 'package:marti_koyu/screens/touch_controls.dart';
import 'package:marti_koyu/state/browser_provider.dart';
import 'package:marti_koyu/state/level_provider.dart';
import 'package:marti_koyu/state/progress_provider.dart';

import 'memory_store.dart';

class FakeBrowser implements Browser {
  int fullscreenCalls = 0;
  String? downloaded;
  String? fileToPick;

  @override
  Future<void> enterLandscapeFullscreen() async => fullscreenCalls++;

  @override
  void downloadText(String fileName, String text) => downloaded = text;

  @override
  Future<String?> pickTextFile() async => fileToPick;
}

const known = Progress(playerName: 'Ada');
const tablet = Size(1280, 800);
const sizes = [tablet, Size(1340, 800), Size(1920, 1200), Size(1280, 600)];

void main() {
  late FakeBrowser browser;
  late MemoryStore store;
  late CharacterArt art;
  final json = jsonDecode(
    File('assets/levels/1-1.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final level = Level.fromJson(json, Difficulty.medium);

  setUpAll(() async {
    final info = File('assets/images/gulce.json').readAsStringSync();
    art = CharacterArt.fromJson(
      await createTestImage(width: 2048, height: 1280),
      jsonDecode(info) as Map<String, dynamic>,
    );
  });

  Future<void> start(
    WidgetTester tester, {
    Size size = tablet,
    Progress progress = known,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    browser = FakeBrowser();
    store = MemoryStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          browserProvider.overrideWithValue(browser),
          progressStoreProvider.overrideWithValue(store),
          initialProgressProvider.overrideWithValue(progress),
          levelProvider.overrideWith(
            (ref, choice) => Level.fromJson(json, choice.difficulty),
          ),
          characterArtProvider.overrideWith((ref, name) => art),
        ],
        child: const MartiKoyuApp(),
      ),
    );
  }

  /// Enough frames for a page change, Flame's loading and the landing.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  Finder node(String id) => find.byKey(ValueKey('level-$id'));

  Future<void> openLevel(WidgetTester tester) async {
    await tap(tester, find.text('Oyna'));
    await tester.tapAt(tester.getTopLeft(node('1-1')) + const Offset(62, 62));
    await settle(tester);
  }

  TayfaGame game(WidgetTester tester) => tester
      .widget<GameWidget<TayfaGame>>(find.byType(GameWidget<TayfaGame>))
      .game!;

  Future<void> fall(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      game(tester).body.y = Physics.levelHeight + 3 * Physics.tile;
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump();
    }
  }

  Future<void> finish(WidgetTester tester) async {
    game(tester).body.x = level.finish.left;
    await settle(tester);
  }

  for (final size in sizes) {
    testWidgets('every screen fits $size', (tester) async {
      await start(tester, size: size);
      expect(find.text('Tableti yan çevir'), findsNothing);
      await tap(tester, find.byTooltip('Ayarlar'));
      expect(find.text('Yedeği indir'), findsOneWidget);
      await tap(tester, find.byTooltip('Ana ekran'));
      await openLevel(tester);
      expect(game(tester).paused, isFalse);
      expect(browser.fullscreenCalls, 2);
      await fall(tester, 5);
      expect(find.text("Kolay'ı dene").hitTestable(), findsOneWidget);
      await tap(tester, find.text('Böyle devam'));
      await finish(tester);
      expect(find.text('Tekrar oyna').hitTestable(), findsOneWidget);
    });
  }

  group('first start', () {
    testWidgets('asks for name and difficulty, then opens the map', (
      tester,
    ) async {
      await start(tester, progress: const Progress());
      await tap(tester, find.text('Oyna'));
      // Without a name nothing happens.
      await tap(tester, find.text('Başla'));
      expect(find.text('Merhaba! Adın ne?'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Ada');
      await tester.pump();
      await tap(tester, find.text('Zor'));
      await tap(tester, find.text('Başla'));
      expect(find.text('Merhaba, Ada!'), findsOneWidget);
      expect(store.text, contains('"difficulty":"hard"'));

      // The map goes back to the start, not to the name question.
      await tap(tester, find.byTooltip('Ana ekran'));
      expect(find.text('Oyna'), findsOneWidget);
    });

    testWidgets('fits while the keyboard is open', (tester) async {
      await start(tester, progress: const Progress());
      await tap(tester, find.text('Oyna'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 420);
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('finishing saves stars, updates the map and restarts', (
    tester,
  ) async {
    await start(tester);
    await openLevel(tester);
    final first = game(tester);
    first.body
      ..x = level.shells.last.left
      ..y = level.shells.last.top;
    await settle(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    await finish(tester);
    expect(find.text('Bölüm bitti!'), findsOneWidget);
    // Finished without falling, but shells are missing.
    expect(store.text, contains('"stars":[true,false,true]'));

    await tap(tester, find.text('Tekrar oyna'));
    expect(find.text('Bölüm bitti!'), findsNothing);
    expect(find.text('0 / 3'), findsOneWidget);
    expect(game(tester), isNot(same(first)));

    await tap(tester, find.byTooltip('Harita'));
    expect(find.text('2 / 15'), findsOneWidget);
    expect(find.text('2 / 9'), findsOneWidget);
    // 1-2 is open now but not made yet; 1-3 stays locked.
    expect(find.text('Yakında'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(3));
    await tester.tapAt(tester.getTopLeft(node('1-2')) + const Offset(62, 62));
    await settle(tester);
    expect(find.byType(GameWidget<TayfaGame>), findsNothing);
  });

  testWidgets('difficulty chosen on the map changes the level', (tester) async {
    await start(tester);
    await tap(tester, find.text('Oyna'));
    await tap(tester, find.text('Zor'));
    await tester.tapAt(tester.getTopLeft(node('1-1')) + const Offset(62, 62));
    await settle(tester);
    expect(game(tester).level.hazards, isNotEmpty);
    await finish(tester);
    expect(store.text, contains('"hard_done":true'));
  });

  group('Yumak', () {
    final hint = find.textContaining('Hadi, Ada!');

    testWidgets('gives a hint after 4 falls on medium, then it goes away', (
      tester,
    ) async {
      await start(tester);
      await openLevel(tester);
      await fall(tester, 3);
      expect(hint, findsNothing);
      await fall(tester, 1);
      expect(hint, findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
      expect(hint, findsNothing);
    });

    testWidgets('gives a hint after 2 falls on easy and never offers easy', (
      tester,
    ) async {
      await start(
        tester,
        progress: known.copyWith(difficulty: Difficulty.easy),
      );
      await openLevel(tester);
      await fall(tester, 2);
      expect(hint, findsOneWidget);
      await fall(tester, 4);
      expect(find.text("Kolay'ı dene"), findsNothing);
      await tester.pump(const Duration(seconds: 7));
    });

    testWidgets('on hard only answers when tapped', (tester) async {
      await start(
        tester,
        progress: known.copyWith(difficulty: Difficulty.hard),
      );
      await openLevel(tester);
      await fall(tester, 4);
      expect(hint, findsNothing);
      await tester.tap(find.byTooltip("Yumak'a sor"));
      await tester.pump();
      expect(hint, findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
    });

    testWidgets('offers easy once after 5 falls and only switches if asked', (
      tester,
    ) async {
      await start(tester);
      await openLevel(tester);
      await fall(tester, 5);
      expect(game(tester).paused, isTrue);
      await tap(tester, find.text('Böyle devam'));
      expect(game(tester).paused, isFalse);
      expect(store.text, isNull);
      await fall(tester, 5);
      expect(find.text("Kolay'ı dene"), findsNothing);
      await tester.pump(const Duration(seconds: 7));
    });

    testWidgets('switching to easy restarts the level', (tester) async {
      await start(tester);
      await openLevel(tester);
      final before = game(tester);
      await fall(tester, 5);
      await tap(tester, find.text("Kolay'ı dene"));
      expect(store.text, contains('"difficulty":"easy"'));
      expect(game(tester), isNot(same(before)));
      expect(game(tester).paused, isFalse);
      expect(game(tester).run.falls, 0);
    });
  });

  testWidgets('chosen and other buttons have equally large text', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    for (final label in ['Kolay', 'Orta', 'Zor', 'Geri yükle']) {
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      );
      expect(text.text.style!.fontSize, 28, reason: label);
    }
  });

  testWidgets('backup can be downloaded and restored', (tester) async {
    await start(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, find.text('Yedeği indir'));
    expect(browser.downloaded, known.encode());

    browser.fileToPick = 'not a backup';
    await tap(tester, find.text('Geri yükle'));
    expect(find.textContaining('oyunun yedeği değil'), findsOneWidget);
    expect(store.text, isNull);

    browser.fileToPick = known
        .withRecord('1-1', const LevelRecord(stars: [true, true, true]))
        .encode();
    await tap(tester, find.text('Geri yükle'));
    expect(find.text('İlerleme geri yüklendi.'), findsOneWidget);
    await tap(tester, find.byTooltip('Ana ekran'));
    await tap(tester, find.text('Oyna'));
    expect(find.text('3 / 15'), findsOneWidget);
  });

  group('tablet', () {
    testWidgets('upright pauses the same game, landscape resumes it', (
      tester,
    ) async {
      await start(tester);
      await openLevel(tester);
      final before = game(tester);
      final pad = tester.getRect(find.byType(MovePad));
      await tester.startGesture(pad.centerRight.translate(-30, 0));
      expect(before.input.direction, 1);

      tester.view.physicalSize = const Size(800, 1280);
      await tester.pump();
      expect(find.text('Tableti yan çevir'), findsOneWidget);
      expect(before.paused, isTrue);
      expect(before.input.direction, 0);

      tester.view.physicalSize = tablet;
      await tester.pump();
      expect(find.text('Tableti yan çevir'), findsNothing);
      expect(game(tester), same(before));
      expect(before.paused, isFalse);
    });

    testWidgets('upright blocks the play button', (tester) async {
      await start(tester, size: const Size(800, 1280));
      await tester.tap(find.text('Oyna'), warnIfMissed: false);
      await tester.pump();
      expect(browser.fullscreenCalls, 0);
    });
  });

  testWidgets('one thumb walks while the other jumps', (tester) async {
    await start(tester);
    await openLevel(tester);
    Future<void> frames(int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    final body = game(tester).body;
    final pad = tester.getRect(find.byType(MovePad));
    // The buttons do not hide the start position.
    final onScreen = game(tester).camera.localToGlobal(Vector2(body.x, 0));
    expect(onScreen.x, greaterThan(pad.right));

    final startX = body.x;
    final startY = body.y;
    expect(body.grounded, isTrue);
    final walk = await tester.startGesture(pad.centerRight.translate(-30, 0));
    await frames(10);
    final jump = await tester.startGesture(
      tester.getCenter(find.byType(JumpButton)),
    );
    await frames(10);
    expect(body.x, greaterThan(startX + 60));
    expect(body.y, lessThan(startY - 60));
    await jump.up();

    // Sliding to the left arrow turns around without lifting.
    final turnX = body.x;
    await walk.moveTo(pad.centerLeft.translate(30, 0));
    await frames(10);
    expect(body.x, lessThan(turnX));

    await walk.up();
    final stopX = body.x;
    await frames(10);
    expect(body.x, stopX);
  });
}
