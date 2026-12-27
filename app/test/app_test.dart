import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marti_koyu/app.dart';
import 'package:marti_koyu/game/tayfa_game.dart';
import 'package:marti_koyu/platform/browser.dart';
import 'package:marti_koyu/state/browser_provider.dart';

class FakeBrowser implements Browser {
  int calls = 0;

  @override
  Future<void> enterLandscapeFullscreen() async => calls++;
}

void main() {
  late FakeBrowser browser;

  Future<void> start(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    browser = FakeBrowser();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [browserProvider.overrideWithValue(browser)],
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
}
