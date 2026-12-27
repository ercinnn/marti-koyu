import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/browser_provider.dart';
import '../theme.dart';
import 'game_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: babyBlue,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Martı Koyu Tayfası',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: deepBlue,
              ),
            ),
            const SizedBox(height: 48),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: deepBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size(260, 96),
                textStyle: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                // Not awaited: the browser only accepts this during the tap.
                unawaited(ref.read(browserProvider).enterLandscapeFullscreen());
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GameScreen(levelId: '1-1'),
                  ),
                );
              },
              child: const Text('Oyna'),
            ),
          ],
        ),
      ),
    );
  }
}
