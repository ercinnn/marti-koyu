import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/browser_provider.dart';
import '../state/progress_provider.dart';
import '../theme.dart';
import 'map_screen.dart';
import 'settings_screen.dart';
import 'setup_screen.dart';
import 'ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      backgroundColor: babyBlue,
      body: Stack(
        children: [
          Center(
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
                    unawaited(
                      ref.read(browserProvider).enterLandscapeFullscreen(),
                    );
                    final isNew = ref.read(progressProvider).playerName.isEmpty;
                    open(isNew ? const SetupScreen() : const MapScreen());
                  },
                  child: const Text('Oyna'),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: 16,
            child: RoundIconButton(
              icon: Icons.settings_rounded,
              label: 'Ayarlar',
              onPressed: () => open(const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
