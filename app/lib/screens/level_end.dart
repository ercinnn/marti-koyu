import 'package:flutter/material.dart';

import '../theme.dart';
import 'shell_counter.dart';

/// Shown over the game when the finish is reached.
class LevelEnd extends StatelessWidget {
  const LevelEnd({
    required this.levelName,
    required this.shells,
    required this.totalShells,
    required this.onRestart,
    super.key,
  });

  final String levelName;
  final int shells;
  final int totalShells;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    const buttonSize = Size(240, 80);
    const buttonText = TextStyle(
      fontFamily: 'Roboto',
      fontSize: 30,
      fontWeight: FontWeight.bold,
    );
    return ColoredBox(
      color: deepBlue.withValues(alpha: 0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Bölüm bitti!',
                style: TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.bold,
                  color: deepBlue,
                ),
              ),
              Text(
                levelName,
                style: const TextStyle(fontSize: 30, color: deepBlue),
              ),
              const SizedBox(height: 24),
              ShellCounter(count: shells, total: totalShells),
              const SizedBox(height: 32),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: deepBlue,
                      side: const BorderSide(color: deepBlue, width: 3),
                      minimumSize: buttonSize,
                      textStyle: buttonText,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Ana ekran'),
                  ),
                  const SizedBox(width: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: deepBlue,
                      foregroundColor: Colors.white,
                      minimumSize: buttonSize,
                      textStyle: buttonText,
                    ),
                    onPressed: onRestart,
                    child: const Text('Tekrar oyna'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
