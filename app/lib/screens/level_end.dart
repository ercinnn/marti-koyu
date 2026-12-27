import 'package:flutter/material.dart';

import '../game/level_run.dart';
import 'ui.dart';

/// Shown over the game when the finish is reached.
class LevelEnd extends StatelessWidget {
  const LevelEnd({
    required this.levelName,
    required this.result,
    required this.onRestart,
    super.key,
  });

  final String levelName;
  final LevelResult result;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    const labels = ['Bitirdin', 'Tüm kabuklar', 'Hiç düşmedin'];
    return PanelOverlay(
      children: [
        const Text('Bölüm bitti!', style: titleStyle),
        Text(levelName, style: bodyStyle),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, label) in labels.indexed)
              SizedBox(
                width: 180,
                child: Column(
                  children: [
                    StarIcon(earned: result.stars[i], size: 88),
                    Text(label, style: bodyStyle),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BigButton(
              'Harita',
              primary: false,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 24),
            BigButton('Tekrar oyna', onPressed: onRestart),
          ],
        ),
      ],
    );
  }
}
